package com.stb.smartremote;

import android.bluetooth.BluetoothAdapter;
import android.bluetooth.BluetoothDevice;
import android.bluetooth.BluetoothGatt;
import android.bluetooth.BluetoothGattCallback;
import android.bluetooth.BluetoothGattCharacteristic;
import android.bluetooth.BluetoothGattDescriptor;
import android.bluetooth.BluetoothGattService;
import android.bluetooth.BluetoothProfile;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.media.AudioDeviceInfo;
import android.media.AudioFormat;
import android.media.AudioManager;
import android.media.AudioRecord;
import android.media.MediaRecorder;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.Comparator;
import java.util.List;
import java.util.Set;
import java.util.UUID;

/**
 * Direct BLE GATT remote microphone capture + IMA-ADPCM 16kHz PCM decoder
 * reverse-engineered from JioVoice ServiceBleVoiceRead / AdpcmUtils,
 * with automatic AudioRecord fallback if a standard Android mic is active.
 */
public class JioBleMicManager {
    private static final String TAG = "JioBleMic";

    private static final UUID SERVICE_UUID = UUID.fromString("AB5E0001-5A21-4F05-BC7D-AF01F617B664");
    private static final UUID CHAR_WRITE_UUID = UUID.fromString("ab5e0002-5a21-4f05-bc7d-af01f617b664");
    private static final UUID CHAR_AUDIO_UUID = UUID.fromString("ab5e0003-5a21-4f05-bc7d-af01f617b664");
    private static final UUID CHAR_CTRL_UUID = UUID.fromString("ab5e0004-5a21-4f05-bc7d-af01f617b664");
    private static final UUID CCCD_UUID = UUID.fromString("00002902-0000-1000-8000-00805f9b34fb");

    private static final byte[] CMD_INIT_RCU = new byte[]{0x0a, 0x00, 0x04, 0x00, 0x01};
    private static final byte[] CMD_START_MIC_16K = new byte[]{0x0c, 0x00, 0x02, 0x00, 0x00};
    private static final byte[] CMD_STOP_MIC = new byte[]{0x0d, 0x00, 0x01, 0x00, 0x00};

    private static final String[] JIO_MAC_PREFIXES = new String[]{
        "00:0E:04", "D4:B8:FF", "18:46:44", "00:E0:46", "00:E0:4C", "98:06:3A", "54:A9:C8"
    };

    private static final int[] STEP_TABLE = new int[]{
        7, 8, 9, 10, 11, 12, 13, 14, 16, 17, 19, 21, 23, 25, 28, 31, 34, 37, 41, 45,
        50, 55, 60, 66, 73, 80, 88, 97, 107, 118, 130, 143, 157, 173, 190, 209, 230, 253, 279, 307,
        337, 371, 408, 449, 494, 544, 598, 658, 724, 796, 876, 963, 1060, 1166, 1282, 1411, 1552, 1707, 1878, 2066,
        2272, 2499, 2749, 3024, 3327, 3660, 4026, 4428, 4871, 5358, 5894, 6484, 7132, 7845, 8630, 9493, 10442, 11487, 12635, 13899,
        15289, 16818, 18500, 20350, 22385, 24623, 27086, 29794, 32767
    };

    private static final int[] INDEX_TABLE = new int[]{
        -1, -1, -1, -1, 2, 4, 6, 8, -1, -1, -1, -1, 2, 4, 6, 8
    };

    private static final int ADPCM_FRAME_SIZE = 134;
    private static final long IDLE_DISCONNECT_MS = 20000L;

    public interface AudioListener {
        void onMicReady();
        void onPcmAudio(byte[] pcm16kLe, int length, float rmsDb, double linearRms);
        void onRemoteStreamEnded();
        void onMicError(String reason);
    }

    private static JioBleMicManager instance;

    public static synchronized JioBleMicManager getInstance(Context context) {
        if (instance == null) {
            instance = new JioBleMicManager(context.getApplicationContext());
        }
        return instance;
    }

    private final Context appContext;
    private final Handler mainHandler = new Handler(Looper.getMainLooper());
    private final Object lock = new Object();

    private BluetoothGatt bluetoothGatt;
    private boolean isConnected = false;
    private boolean isCtrlSubscribed = false;
    private boolean isRcuInitialized = false;
    private boolean isAudioSubscribed = false;
    private boolean isCapturing = false;
    private boolean retriedGatt133 = false;
    private boolean notifiedReady = false;
    private long captureStartMs = 0L;
    private long audioPacketsReceived = 0L;

    private AudioListener listener;
    private final ByteArrayOutputStream frameAccumulator = new ByteArrayOutputStream(512);

    // System BLEVoiceService relay (runs via system-privileged JioRemoteDiagnostics)
    private static final String DIAGNOSTICS_PKG = "com.jio.stb.remotediagnose";
    private static final String BLE_VOICE_SERVICE = "com.jio.stb.remotediagnose.voiceutils.BLEVoiceService";
    private static final File POD_LOGS_DIR = new File("/sdcard/.tr069/log/PodLogs");
    private static final long RELAY_CAPTURE_TIMEOUT_MS = 6000L;

    public boolean isCapturingOrProcessing() {
        synchronized (lock) {
            return isCapturing || isRelayCapturing || isRelayProcessing;
        }
    }

    private Thread relayWorkerThread;
    private volatile boolean isRelayCapturing = false;
    private volatile boolean isRelayProcessing = false;

    // Optional AudioRecord fallback if no BLE remote responds
    private Thread audioRecordThread;
    private volatile boolean audioRecordRunning = false;

    private final Runnable connectTimeoutRunnable = new Runnable() {
        @Override
        public void run() {
            synchronized (lock) {
                if (isCapturing && audioPacketsReceived == 0 && !notifiedReady) {
                    Log.w(TAG, "BLE mic connect/init timeout -> trying AudioRecord fallback");
                    startAudioRecordFallbackLocked();
                }
            }
        }
    };

    private final Runnable idleDisconnectRunnable = new Runnable() {
        @Override
        public void run() {
            synchronized (lock) {
                if (!isCapturing) {
                    Log.d(TAG, "Disconnecting idle BLE GATT");
                    closeGattLocked();
                }
            }
        }
    };

    private JioBleMicManager(Context ctx) {
        this.appContext = ctx;
    }

    public void prewarm() {
        synchronized (lock) {
            if (bluetoothGatt == null) {
                BluetoothDevice dev = findJioBleRemote();
                if (dev != null) {
                    Log.i(TAG, "Pre-warming BLE GATT to " + dev.getName() + " (" + dev.getAddress() + ")");
                    connectGattLocked(dev);
                }
            }
        }
    }

    private boolean isRemoteDiagnoseAvailable() {
        try {
            PackageManager pm = appContext.getPackageManager();
            PackageInfo pi = pm.getPackageInfo(DIAGNOSTICS_PKG, 0);
            return pi != null;
        } catch (Throwable t) {
            return false;
        }
    }

    private void cleanStalePcmFiles() {
        try {
            if (POD_LOGS_DIR.exists() && POD_LOGS_DIR.isDirectory()) {
                File[] files = POD_LOGS_DIR.listFiles();
                if (files != null) {
                    for (File f : files) {
                        if (f.getName().endsWith(".pcm")) {
                            f.delete();
                        }
                    }
                }
            }
        } catch (Throwable t) {
            Log.w(TAG, "Error cleaning stale PCM files", t);
        }
    }

    private void startBleVoiceRelay(final AudioListener audioListener) {
        synchronized (lock) {
            mainHandler.removeCallbacks(idleDisconnectRunnable);
            mainHandler.removeCallbacks(connectTimeoutRunnable);
            stopAudioRecordFallbackLocked();

            this.listener = audioListener;
            this.isCapturing = true;
            this.isRelayCapturing = true;
            this.isRelayProcessing = false;
            this.captureStartMs = System.currentTimeMillis();

            cleanStalePcmFiles();

            Intent startIntent = new Intent(BLE_VOICE_SERVICE);
            startIntent.setComponent(new ComponentName(DIAGNOSTICS_PKG, BLE_VOICE_SERVICE));
            startIntent.putExtra("START_SERVICE", true);
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    appContext.startForegroundService(startIntent);
                } else {
                    appContext.startService(startIntent);
                }
                Log.i(TAG, "BLEVoiceService started successfully via START_SERVICE");
            } catch (Throwable t) {
                Log.w(TAG, "Failed startForegroundService, falling back to startService", t);
                try {
                    appContext.startService(startIntent);
                } catch (Throwable t2) {
                    Log.e(TAG, "Failed to start BLEVoiceService", t2);
                }
            }

            // Delay onMicReady by 3100ms so the UI transitions to "Listening... Speak now!"
            // exactly when BLEVoiceService has established GATT and the physical mic is active (audioState=4)!
            mainHandler.postDelayed(new Runnable() {
                @Override
                public void run() {
                    synchronized (lock) {
                        if (isRelayCapturing && listener != null) {
                            Log.i(TAG, "GATT discovery & remote mic hot (3100ms) -> firing onMicReady");
                            listener.onMicReady();
                        }
                    }
                }
            }, 3100L);

            relayWorkerThread = new Thread(new Runnable() {
                @Override
                public void run() {
                    long startTime = System.currentTimeMillis();
                    int tick = 0;
                    while (isRelayCapturing && (System.currentTimeMillis() - startTime) < RELAY_CAPTURE_TIMEOUT_MS) {
                        try {
                            Thread.sleep(80);
                        } catch (InterruptedException e) {
                            break;
                        }
                        tick++;
                        if (isRelayCapturing && listener != null) {
                            float pulseRms = (float) (8.0 + 8.0 * Math.sin(tick * 0.45));
                            // Pass null byte array so UI equalizer animates without polluting STT buffer with dummy zeros!
                            listener.onPcmAudio(null, 0, pulseRms, 12.0);
                        }

                        // Dynamic End-of-Speech: If BLEVoiceService finished and flushed PCM file early, process immediately!
                        if (tick > 40 && POD_LOGS_DIR.exists()) {
                            File[] pcmFiles = POD_LOGS_DIR.listFiles();
                            if (pcmFiles != null) {
                                for (File f : pcmFiles) {
                                    if (f.getName().endsWith(".pcm") && f.length() > 1000 && f.lastModified() >= captureStartMs + 2500) {
                                        Log.i(TAG, "Dynamic speech end detected: " + f.getName() + " (" + f.length() + " bytes) -> processing immediately!");
                                        stopBleVoiceRelayAndProcess();
                                        return;
                                    }
                                }
                            }
                        }
                    }

                    if (isRelayCapturing) {
                        Log.i(TAG, "BLE voice relay capture timeout elapsed -> stopping service & processing audio");
                        stopBleVoiceRelayAndProcess();
                    }
                }
            }, "BleVoiceRelayWorker");
            relayWorkerThread.start();
        }
    }

    private void stopBleVoiceRelayAndProcess() {
        AudioListener cb;
        synchronized (lock) {
            if (!isRelayCapturing && isRelayProcessing) return;
            if (!isRelayCapturing && !isCapturing) return;
            isRelayCapturing = false;
            isRelayProcessing = true;
            isCapturing = false;
            cb = this.listener;
        }

        // 1. Send STOP_SERVICE to BLEVoiceService
        Intent stopIntent = new Intent(BLE_VOICE_SERVICE);
        stopIntent.setComponent(new ComponentName(DIAGNOSTICS_PKG, BLE_VOICE_SERVICE));
        stopIntent.putExtra("STOP_SERVICE", true);
        try {
            appContext.startService(stopIntent);
            Log.i(TAG, "Sent STOP_SERVICE to BLEVoiceService");
        } catch (Throwable t) {
            Log.w(TAG, "Error sending STOP_SERVICE to BLEVoiceService", t);
        }

        // 2. Poll for the decoded 16kHz PCM file
        File pcmFile = null;
        for (int i = 0; i < 50; i++) {
            try {
                Thread.sleep(20);
            } catch (InterruptedException ignored) {}

            if (POD_LOGS_DIR.exists()) {
                File[] files = POD_LOGS_DIR.listFiles();
                if (files != null) {
                    for (File f : files) {
                        if (f.getName().endsWith(".pcm") && f.length() > 500 && f.lastModified() >= captureStartMs - 3000) {
                            pcmFile = f;
                            break;
                        }
                    }
                }
            }
            if (pcmFile != null) break;
        }

        if (pcmFile != null) {
            try { Thread.sleep(10); } catch (InterruptedException ignored) {}

            byte[] audioData = readPcmBytes(pcmFile);
            if (audioData != null && audioData.length > 0) {
                // Apply 2.5x digital software gain boost with anti-clipping so Vosk hears clear, unclipped speech
                audioData = applySoftwareGain(audioData, 2.5f);
                Log.i(TAG, "Successfully read & boosted " + audioData.length + " bytes of 16kHz PCM from " + pcmFile.getName());
                saveLastWavDebug(audioData);
                int chunkSize = 3200; // 100ms at 16kHz 16-bit mono
                for (int offset = 0; offset < audioData.length; offset += chunkSize) {
                    int len = Math.min(chunkSize, audioData.length - offset);
                    byte[] chunk = new byte[len];
                    System.arraycopy(audioData, offset, chunk, 0, len);
                    double linearRms = computeLinearRms(chunk, len);
                    float rmsDb = toAndroidRmsDb(linearRms);
                    if (cb != null) {
                        cb.onPcmAudio(chunk, len, rmsDb, linearRms);
                    }
                }
            } else {
                Log.w(TAG, "PCM file read was empty or failed");
            }

            if (cb != null) {
                cb.onRemoteStreamEnded();
            }

            try { pcmFile.delete(); } catch (Throwable ignored) {}
        } else {
            Log.w(TAG, "No PCM file found after BLE voice stop -> trying AudioRecord fallback");
            synchronized (lock) {
                startAudioRecordFallbackLocked();
            }
        }

        synchronized (lock) {
            isRelayProcessing = false;
        }
    }

    private static byte[] readPcmBytes(File file) {
        if (file == null || !file.exists()) return null;
        FileInputStream fis = null;
        try {
            long len = file.length();
            if (len <= 0 || len > 10 * 1024 * 1024) return null;
            byte[] buf = new byte[(int) len];
            fis = new FileInputStream(file);
            int totalRead = 0;
            while (totalRead < buf.length) {
                int read = fis.read(buf, totalRead, buf.length - totalRead);
                if (read == -1) break;
                totalRead += read;
            }
            return buf;
        } catch (Throwable t) {
            Log.e(TAG, "Failed to read PCM file " + file.getAbsolutePath(), t);
            return null;
        } finally {
            if (fis != null) {
                try { fis.close(); } catch (Throwable ignored) {}
            }
        }
    }

    public void startCapture(AudioListener audioListener) {
        synchronized (lock) {
            if (isRemoteDiagnoseAvailable()) {
                Log.i(TAG, "JioRemoteDiagnostics available -> using system BLEVoiceService relay!");
                startBleVoiceRelay(audioListener);
                return;
            }

            mainHandler.removeCallbacks(idleDisconnectRunnable);
            mainHandler.removeCallbacks(connectTimeoutRunnable);
            stopAudioRecordFallbackLocked();

            this.listener = audioListener;
            this.isCapturing = true;
            this.retriedGatt133 = false;
            this.notifiedReady = false;
            this.captureStartMs = System.currentTimeMillis();
            this.audioPacketsReceived = 0L;
            this.frameAccumulator.reset();

            BluetoothDevice remote = findJioBleRemote();
            if (remote == null) {
                Log.w(TAG, "No bonded JIO BLE Remote found -> trying AudioRecord fallback");
                startAudioRecordFallbackLocked();
                return;
            }

            if (bluetoothGatt != null && isConnected && isRcuInitialized && isAudioSubscribed) {
                Log.i(TAG, "BLE GATT already ready -> sending START_MIC_16K");
                if (writeCommandLocked(CMD_START_MIC_16K)) {
                    notifyMicReadyLocked();
                } else {
                    Log.w(TAG, "START_MIC_16K failed on cached GATT -> reconnecting");
                    closeGattLocked();
                    connectGattLocked(remote);
                }
            } else {
                closeGattLocked();
                connectGattLocked(remote);
            }

            mainHandler.postDelayed(connectTimeoutRunnable, 450L);
        }
    }

    public void stopCapture() {
        synchronized (lock) {
            if (isRelayCapturing || isRelayProcessing) {
                new Thread(new Runnable() {
                    @Override
                    public void run() {
                        stopBleVoiceRelayAndProcess();
                    }
                }).start();
                return;
            }

            mainHandler.removeCallbacks(connectTimeoutRunnable);
            isCapturing = false;
            listener = null;
            stopAudioRecordFallbackLocked();

            if (bluetoothGatt != null && isConnected) {
                writeCommandLocked(CMD_STOP_MIC);
            }
            frameAccumulator.reset();

            mainHandler.removeCallbacks(idleDisconnectRunnable);
            mainHandler.postDelayed(idleDisconnectRunnable, IDLE_DISCONNECT_MS);
        }
    }

    private BluetoothDevice findJioBleRemote() {
        try {
            BluetoothAdapter adapter = BluetoothAdapter.getDefaultAdapter();
            if (adapter == null || !adapter.isEnabled()) {
                return null;
            }
            Set<BluetoothDevice> bonded = adapter.getBondedDevices();
            if (bonded == null || bonded.isEmpty()) {
                return null;
            }
            BluetoothDevice prefixMatch = null;
            BluetoothDevice fallbackLe = null;
            for (BluetoothDevice dev : bonded) {
                String name = dev.getName();
                String addr = dev.getAddress();
                if ("JIO BLE Remote".equalsIgnoreCase(name)) {
                    return dev;
                }
                if (addr != null) {
                    for (String p : JIO_MAC_PREFIXES) {
                        if (addr.toUpperCase().startsWith(p)) {
                            prefixMatch = dev;
                            break;
                        }
                    }
                }
                if (dev.getType() == BluetoothDevice.DEVICE_TYPE_LE || dev.getType() == BluetoothDevice.DEVICE_TYPE_DUAL) {
                    fallbackLe = dev;
                }
            }
            return prefixMatch != null ? prefixMatch : fallbackLe;
        } catch (Throwable t) {
            Log.e(TAG, "Error finding JIO BLE Remote", t);
            return null;
        }
    }

    private void connectGattLocked(BluetoothDevice device) {
        try {
            isConnected = false;
            isCtrlSubscribed = false;
            isRcuInitialized = false;
            isAudioSubscribed = false;
            Log.i(TAG, "Connecting BLE GATT to " + device.getName() + " [" + device.getAddress() + "]");
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                bluetoothGatt = device.connectGatt(appContext, false, gattCallback, BluetoothDevice.TRANSPORT_LE);
            } else {
                bluetoothGatt = device.connectGatt(appContext, false, gattCallback);
            }
        } catch (Throwable t) {
            Log.e(TAG, "connectGatt failed", t);
            closeGattLocked();
            if (isCapturing) {
                startAudioRecordFallbackLocked();
            }
        }
    }

    private void closeGattLocked() {
        isConnected = false;
        isCtrlSubscribed = false;
        isRcuInitialized = false;
        isAudioSubscribed = false;
        if (bluetoothGatt != null) {
            try {
                bluetoothGatt.disconnect();
            } catch (Throwable ignored) {}
            try {
                bluetoothGatt.close();
            } catch (Throwable ignored) {}
            bluetoothGatt = null;
        }
    }

    private boolean enableNotificationLocked(BluetoothGatt gatt, UUID charUuid) {
        if (gatt == null) return false;
        BluetoothGattService svc = gatt.getService(SERVICE_UUID);
        if (svc == null) {
            Log.w(TAG, "BLE Service AB5E0001 not found");
            return false;
        }
        BluetoothGattCharacteristic ch = svc.getCharacteristic(charUuid);
        if (ch == null) {
            Log.w(TAG, "Characteristic not found: " + charUuid);
            return false;
        }
        gatt.setCharacteristicNotification(ch, true);
        BluetoothGattDescriptor desc = ch.getDescriptor(CCCD_UUID);
        if (desc == null) {
            Log.w(TAG, "CCCD descriptor missing for: " + charUuid);
            return false;
        }
        desc.setValue(BluetoothGattDescriptor.ENABLE_NOTIFICATION_VALUE);
        return gatt.writeDescriptor(desc);
    }

    private boolean writeCommandLocked(byte[] payload) {
        if (bluetoothGatt == null) return false;
        BluetoothGattService svc = bluetoothGatt.getService(SERVICE_UUID);
        if (svc == null) return false;
        BluetoothGattCharacteristic writeChar = svc.getCharacteristic(CHAR_WRITE_UUID);
        if (writeChar == null) return false;
        writeChar.setWriteType(BluetoothGattCharacteristic.WRITE_TYPE_DEFAULT);
        writeChar.setValue(payload);
        return bluetoothGatt.writeCharacteristic(writeChar);
    }

    private void notifyMicReadyLocked() {
        mainHandler.removeCallbacks(connectTimeoutRunnable);
        if (!notifiedReady && isCapturing && listener != null) {
            notifiedReady = true;
            final AudioListener cb = listener;
            mainHandler.post(new Runnable() {
                @Override
                public void run() {
                    cb.onMicReady();
                }
            });
        }
    }

    private final BluetoothGattCallback gattCallback = new BluetoothGattCallback() {
        @Override
        public void onConnectionStateChange(BluetoothGatt gatt, int status, int newState) {
            Log.i(TAG, "onConnectionStateChange: status=" + status + ", newState=" + newState);
            synchronized (lock) {
                if (gatt != bluetoothGatt) {
                    try { gatt.close(); } catch (Throwable ignored) {}
                    return;
                }
                if (status == 133 && !retriedGatt133 && isCapturing) {
                    retriedGatt133 = true;
                    Log.w(TAG, "GATT 133 -> closing and retrying once");
                    closeGattLocked();
                    mainHandler.postDelayed(new Runnable() {
                        @Override
                        public void run() {
                            synchronized (lock) {
                                if (isCapturing) {
                                    BluetoothDevice dev = findJioBleRemote();
                                    if (dev != null) connectGattLocked(dev);
                                }
                            }
                        }
                    }, 180L);
                    return;
                }
                if (status == BluetoothGatt.GATT_SUCCESS && newState == BluetoothProfile.STATE_CONNECTED) {
                    isConnected = true;
                    isCtrlSubscribed = false;
                    isRcuInitialized = false;
                    isAudioSubscribed = false;
                    if (!gatt.discoverServices()) {
                        Log.w(TAG, "discoverServices() returned false");
                        closeGattLocked();
                    }
                } else if (newState == BluetoothProfile.STATE_DISCONNECTED) {
                    closeGattLocked();
                    if (isCapturing && listener != null) {
                        if (audioPacketsReceived > 0) {
                            final AudioListener cb = listener;
                            mainHandler.post(new Runnable() {
                                @Override
                                public void run() {
                                    cb.onRemoteStreamEnded();
                                }
                            });
                        } else {
                            startAudioRecordFallbackLocked();
                        }
                    }
                }
            }
        }

        @Override
        public void onServicesDiscovered(BluetoothGatt gatt, int status) {
            Log.i(TAG, "onServicesDiscovered: status=" + status);
            synchronized (lock) {
                if (gatt != bluetoothGatt) return;
                if (status != BluetoothGatt.GATT_SUCCESS) {
                    closeGattLocked();
                    if (isCapturing) startAudioRecordFallbackLocked();
                    return;
                }
                List<BluetoothGattService> services = gatt.getServices();
                if (services != null) {
                    for (BluetoothGattService s : services) {
                        Log.i(TAG, "  GATT Service: " + s.getUuid());
                        List<BluetoothGattCharacteristic> chars = s.getCharacteristics();
                        if (chars != null) {
                            for (BluetoothGattCharacteristic c : chars) {
                                Log.i(TAG, "    Char: " + c.getUuid() + " props=0x" + Integer.toHexString(c.getProperties()));
                            }
                        }
                    }
                }
                if (!enableNotificationLocked(gatt, CHAR_CTRL_UUID)) {
                    Log.w(TAG, "Failed subscribing Ctrl char AB5E0004");
                    if (isCapturing) startAudioRecordFallbackLocked();
                }
            }
        }

        @Override
        public void onDescriptorWrite(BluetoothGatt gatt, BluetoothGattDescriptor descriptor, int status) {
            UUID charUuid = descriptor != null && descriptor.getCharacteristic() != null
                ? descriptor.getCharacteristic().getUuid() : null;
            Log.d(TAG, "onDescriptorWrite: char=" + charUuid + ", status=" + status);
            synchronized (lock) {
                if (gatt != bluetoothGatt) return;
                if (CHAR_CTRL_UUID.equals(charUuid)) {
                    isCtrlSubscribed = (status == BluetoothGatt.GATT_SUCCESS);
                    if (isCtrlSubscribed) {
                        Log.d(TAG, "Ctrl CCCD ready -> sending CMD_INIT_RCU");
                        writeCommandLocked(CMD_INIT_RCU);
                    }
                } else if (CHAR_AUDIO_UUID.equals(charUuid)) {
                    isAudioSubscribed = (status == BluetoothGatt.GATT_SUCCESS);
                    if (isAudioSubscribed && isCapturing) {
                        Log.i(TAG, "Audio CCCD ready -> sending CMD_START_MIC_16K");
                        if (writeCommandLocked(CMD_START_MIC_16K)) {
                            notifyMicReadyLocked();
                        }
                    }
                }
            }
        }

        @Override
        public void onCharacteristicWrite(BluetoothGatt gatt, BluetoothGattCharacteristic characteristic, int status) {
            byte[] val = characteristic != null ? characteristic.getValue() : null;
            Log.d(TAG, "onCharacteristicWrite: status=" + status + ", len=" + (val != null ? val.length : 0));
            synchronized (lock) {
                if (gatt != bluetoothGatt) return;
                if (status == BluetoothGatt.GATT_SUCCESS && val != null && val.length == 5
                    && val[0] == CMD_INIT_RCU[0] && val[2] == CMD_INIT_RCU[2] && val[4] == CMD_INIT_RCU[4]) {
                    isRcuInitialized = true;
                    Log.i(TAG, "RCU init acknowledged -> subscribing Audio char AB5E0003");
                    enableNotificationLocked(gatt, CHAR_AUDIO_UUID);
                }
            }
        }

        @Override
        public void onCharacteristicChanged(BluetoothGatt gatt, BluetoothGattCharacteristic characteristic) {
            if (characteristic == null) return;
            UUID uuid = characteristic.getUuid();
            if (CHAR_CTRL_UUID.equals(uuid)) {
                byte[] val = characteristic.getValue();
                if (val != null && val.length == 1) {
                    int ctrlVal = val[0] & 0xFF;
                    Log.d(TAG, "RCU ctrl notify: " + ctrlVal);
                    synchronized (lock) {
                        if (ctrlVal == 12) {
                            if (isCapturing && !isAudioSubscribed) {
                                enableNotificationLocked(gatt, CHAR_AUDIO_UUID);
                            }
                        } else if (ctrlVal == 8) {
                            if (isCapturing && isAudioSubscribed) {
                                writeCommandLocked(CMD_START_MIC_16K);
                                notifyMicReadyLocked();
                            }
                        } else if (ctrlVal == 4) {
                            frameAccumulator.reset();
                            notifyMicReadyLocked();
                        } else if (ctrlVal == 0) {
                            if (isCapturing && listener != null && (System.currentTimeMillis() - captureStartMs) > 350L) {
                                final AudioListener cb = listener;
                                mainHandler.post(new Runnable() {
                                    @Override
                                    public void run() {
                                        cb.onRemoteStreamEnded();
                                    }
                                });
                            }
                        }
                    }
                }
            } else if (CHAR_AUDIO_UUID.equals(uuid)) {
                byte[] chunk = characteristic.getValue();
                if (chunk == null || chunk.length == 0) return;
                AudioListener cb;
                synchronized (lock) {
                    if (!isCapturing || listener == null) return;
                    cb = listener;
                    audioPacketsReceived++;
                    if (!notifiedReady) {
                        notifyMicReadyLocked();
                    }
                    frameAccumulator.write(chunk, 0, chunk.length);
                    while (frameAccumulator.size() >= ADPCM_FRAME_SIZE) {
                        byte[] all = frameAccumulator.toByteArray();
                        byte[] pcm = decodeAdpcmFrame(all);
                        frameAccumulator.reset();
                        if (all.length > ADPCM_FRAME_SIZE) {
                            frameAccumulator.write(all, ADPCM_FRAME_SIZE, all.length - ADPCM_FRAME_SIZE);
                        }
                        if (pcm != null) {
                            double linearRms = computeLinearRms(pcm, pcm.length);
                            float rmsDb = toAndroidRmsDb(linearRms);
                            cb.onPcmAudio(pcm, pcm.length, rmsDb, linearRms);
                        }
                    }
                }
            }
        }
    };

    private static byte[] decodeAdpcmFrame(byte[] frame) {
        if (frame == null || frame.length < ADPCM_FRAME_SIZE) return null;
        int outSamples = (ADPCM_FRAME_SIZE - 6) * 2; // 256 samples -> 512 bytes
        byte[] pcmOut = new byte[outSamples * 2];

        int index = frame[5];
        if (index < 0) index = 0;
        if (index > 88) index = 88;

        int prevsample = (short) (((frame[3] & 0xFF) << 8) | (frame[4] & 0xFF));
        int outPos = 0;

        for (int i = 6; i < ADPCM_FRAME_SIZE; i++) {
            int b = frame[i] & 0xFF;
            for (int half = 0; half < 2; half++) {
                int code = (half == 0) ? ((b >> 4) & 0x0F) : (b & 0x0F);
                int step = STEP_TABLE[index];
                int diff = step >> 3;
                if ((code & 4) != 0) diff += step;
                if ((code & 2) != 0) diff += (step >> 1);
                if ((code & 1) != 0) diff += (step >> 2);

                if ((code & 8) != 0) {
                    prevsample -= diff;
                } else {
                    prevsample += diff;
                }

                if (prevsample < -32767) prevsample = -32767;
                if (prevsample > 32767) prevsample = 32767;

                pcmOut[outPos++] = (byte) (prevsample & 0xFF);
                pcmOut[outPos++] = (byte) ((prevsample >> 8) & 0xFF);

                index += INDEX_TABLE[code];
                if (index < 0) index = 0;
                if (index > 88) index = 88;
            }
        }
        return pcmOut;
    }

    private static double computeLinearRms(byte[] pcmLe, int len) {
        int samples = len / 2;
        if (samples <= 0) return 0.0;
        double sumSq = 0.0;
        for (int i = 0; i + 1 < len; i += 2) {
            short s = (short) ((pcmLe[i] & 0xFF) | ((pcmLe[i + 1] & 0xFF) << 8));
            sumSq += (double) s * (double) s;
        }
        return Math.sqrt(sumSq / samples);
    }

    private static float toAndroidRmsDb(double linearRms) {
        if (linearRms < 40.0) return 0.0f;
        double scaled = (linearRms - 40.0) / 300.0;
        return (float) Math.max(0.5, Math.min(10.0, 2.0 + Math.log1p(scaled) * 2.8));
    }

    private static int scoreInputDevice(AudioDeviceInfo dev) {
        if (dev == null) return 0;
        int type = dev.getType();
        if (type == 26 /* TYPE_BLE_HEADSET */ || type == AudioDeviceInfo.TYPE_BLUETOOTH_SCO) return 100;
        if (type == AudioDeviceInfo.TYPE_USB_HEADSET || type == AudioDeviceInfo.TYPE_USB_DEVICE) return 80;
        if (type == AudioDeviceInfo.TYPE_WIRED_HEADSET) return 60;
        if (type == AudioDeviceInfo.TYPE_BUILTIN_MIC) return 40;
        return 10;
    }

    private AudioRecord openBestAudioRecord(int[] outRate, int[] outCh) {
        AudioManager am = (AudioManager) appContext.getSystemService(Context.AUDIO_SERVICE);
        List<AudioDeviceInfo> candidates = new ArrayList<>();
        if (am != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            AudioDeviceInfo[] devs = am.getDevices(AudioManager.GET_DEVICES_INPUTS);
            if (devs != null) {
                for (AudioDeviceInfo d : devs) {
                    Log.i(TAG, "AudioInputDevice: id=" + d.getId()
                        + " type=" + d.getType()
                        + " name=" + d.getProductName()
                        + " rates=" + Arrays.toString(d.getSampleRates())
                        + " ch=" + Arrays.toString(d.getChannelCounts()));
                    candidates.add(d);
                }
                Collections.sort(candidates, new Comparator<AudioDeviceInfo>() {
                    @Override
                    public int compare(AudioDeviceInfo a, AudioDeviceInfo b) {
                        return Integer.compare(scoreInputDevice(b), scoreInputDevice(a));
                    }
                });
            }
        }
        candidates.add(null); // null = system default routing

        int[] rates = new int[]{16000, 48000, 44100};
        int[] chConfigs = new int[]{AudioFormat.CHANNEL_IN_MONO, AudioFormat.CHANNEL_IN_STEREO};
        int[] sources = new int[]{
            MediaRecorder.AudioSource.VOICE_RECOGNITION,
            MediaRecorder.AudioSource.MIC,
            MediaRecorder.AudioSource.DEFAULT
        };

        for (AudioDeviceInfo dev : candidates) {
            for (int src : sources) {
                for (int rate : rates) {
                    for (int chCfg : chConfigs) {
                        if (dev != null && dev.getSampleRates() != null && dev.getSampleRates().length > 0) {
                            boolean rateOk = false;
                            for (int r : dev.getSampleRates()) {
                                if (r == rate) { rateOk = true; break; }
                            }
                            if (!rateOk) continue;
                        }
                        int chCount = (chCfg == AudioFormat.CHANNEL_IN_STEREO) ? 2 : 1;
                        int minBuf = AudioRecord.getMinBufferSize(rate, chCfg, AudioFormat.ENCODING_PCM_16BIT);
                        if (minBuf <= 0) continue;
                        int bufSize = Math.max(minBuf * 2, rate / 5 * chCount * 2);
                        AudioRecord rec = null;
                        try {
                            rec = new AudioRecord(src, rate, chCfg, AudioFormat.ENCODING_PCM_16BIT, bufSize);
                            if (rec.getState() != AudioRecord.STATE_INITIALIZED) {
                                rec.release();
                                continue;
                            }
                            if (dev != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                                rec.setPreferredDevice(dev);
                            }
                            rec.startRecording();
                            if (rec.getRecordingState() == AudioRecord.RECORDSTATE_RECORDING) {
                                outRate[0] = rate;
                                outCh[0] = chCount;
                                AudioDeviceInfo routed = (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) ? rec.getRoutedDevice() : null;
                                Log.i(TAG, "Opened AudioRecord: src=" + src + " rate=" + rate + " ch=" + chCount
                                    + " pref=" + (dev != null ? dev.getProductName() + "(type=" + dev.getType() + ")" : "default")
                                    + " routed=" + (routed != null ? routed.getProductName() + "(type=" + routed.getType() + ")" : "unknown"));
                                return rec;
                            }
                            rec.release();
                        } catch (Throwable t) {
                            Log.w(TAG, "AudioRecord attempt failed src=" + src + " rate=" + rate + ": " + t.getMessage());
                            if (rec != null) {
                                try { rec.release(); } catch (Throwable ignored) {}
                            }
                        }
                    }
                }
            }
        }
        return null;
    }

    private static byte[] convertTo16kMonoLe(byte[] raw, int lenBytes, int srcRate, int srcCh) {
        int bytesPerFrame = srcCh * 2;
        int frames = lenBytes / bytesPerFrame;
        if (frames <= 0) return new byte[0];

        short[] mono = new short[frames];
        for (int i = 0; i < frames; i++) {
            int idx = i * bytesPerFrame;
            short l = (short) ((raw[idx] & 0xFF) | ((raw[idx + 1] & 0xFF) << 8));
            if (srcCh == 2) {
                short r = (short) ((raw[idx + 2] & 0xFF) | ((raw[idx + 3] & 0xFF) << 8));
                mono[i] = (short) ((l + r) / 2);
            } else {
                mono[i] = l;
            }
        }

        if (srcRate == 16000) {
            byte[] out = new byte[frames * 2];
            for (int i = 0; i < frames; i++) {
                out[i * 2] = (byte) (mono[i] & 0xFF);
                out[i * 2 + 1] = (byte) ((mono[i] >> 8) & 0xFF);
            }
            return out;
        }

        int outFrames = (int) Math.floor((double) frames * 16000.0 / srcRate);
        if (outFrames <= 0) return new byte[0];
        byte[] out = new byte[outFrames * 2];
        double ratio = (double) srcRate / 16000.0;
        for (int i = 0; i < outFrames; i++) {
            double srcPos = i * ratio;
            int idx0 = (int) srcPos;
            int idx1 = Math.min(idx0 + 1, frames - 1);
            double frac = srcPos - idx0;
            short sample = (short) Math.round(mono[idx0] * (1.0 - frac) + mono[idx1] * frac);
            out[i * 2] = (byte) (sample & 0xFF);
            out[i * 2 + 1] = (byte) ((sample >> 8) & 0xFF);
        }
        return out;
    }

    private void startAudioRecordFallbackLocked() {
        if (audioRecordRunning) return;
        final AudioListener cb = listener;
        if (cb == null || !isCapturing) return;

        audioRecordRunning = true;
        audioRecordThread = new Thread(new Runnable() {
            @Override
            public void run() {
                AudioRecord rec = null;
                try {
                    int[] chosenRate = new int[1];
                    int[] chosenCh = new int[1];
                    rec = openBestAudioRecord(chosenRate, chosenCh);
                    if (rec == null) {
                        if (isCapturing && listener != null) {
                            cb.onMicError("No BLE remote or hardware microphone available");
                        }
                        return;
                    }
                    final int rate = chosenRate[0];
                    final int ch = chosenCh[0];
                    notifyMicReadyLocked();
                    int readChunkBytes = (rate / 25) * ch * 2; // 40ms frames
                    byte[] buf = new byte[readChunkBytes];
                    long lastRmsLogMs = 0L;
                    double maxPeakRms = 0.0;
                    while (audioRecordRunning && isCapturing) {
                        int read = rec.read(buf, 0, buf.length);
                        if (read > 0) {
                            byte[] pcm16k = convertTo16kMonoLe(buf, read, rate, ch);
                            if (pcm16k.length > 0) {
                                double rms = computeLinearRms(pcm16k, pcm16k.length);
                                if (rms > maxPeakRms) maxPeakRms = rms;
                                long now = System.currentTimeMillis();
                                if (now - lastRmsLogMs >= 1000L) {
                                    lastRmsLogMs = now;
                                    Log.d(TAG, "AudioRecord live RMS=" + String.format("%.1f", rms) + " peak=" + String.format("%.1f", maxPeakRms));
                                }
                                cb.onPcmAudio(pcm16k, pcm16k.length, toAndroidRmsDb(rms), rms);
                            }
                        } else if (read < 0) {
                            Log.w(TAG, "AudioRecord.read returned " + read);
                            break;
                        }
                    }
                } catch (Throwable t) {
                    Log.e(TAG, "AudioRecord fallback error", t);
                    if (isCapturing && listener != null) {
                        cb.onMicError("Mic capture failed: " + t.getMessage());
                    }
                } finally {
                    audioRecordRunning = false;
                    if (rec != null) {
                        try { rec.stop(); } catch (Throwable ignored) {}
                        try { rec.release(); } catch (Throwable ignored) {}
                    }
                }
            }
        }, "AudioRecordFallbackThread");
        audioRecordThread.start();
    }

    private void stopAudioRecordFallbackLocked() {
        audioRecordRunning = false;
        if (audioRecordThread != null) {
            audioRecordThread.interrupt();
            audioRecordThread = null;
        }
    }

    private static byte[] applySoftwareGain(byte[] pcmData, float gain) {
        if (pcmData == null || pcmData.length < 2 || gain <= 1.0f) return pcmData;
        byte[] out = new byte[pcmData.length];
        for (int i = 0; i < pcmData.length - 1; i += 2) {
            int sample = (short) ((pcmData[i] & 0xFF) | ((pcmData[i + 1] & 0xFF) << 8));
            int amplified = Math.round(sample * gain);
            if (amplified > 32767) amplified = 32767;
            else if (amplified < -32768) amplified = -32768;
            out[i] = (byte) (amplified & 0xFF);
            out[i + 1] = (byte) ((amplified >> 8) & 0xFF);
        }
        return out;
    }

    private static void saveLastWavDebug(byte[] pcmData) {
        if (pcmData == null || pcmData.length == 0) return;
        try {
            int sampleRate = 16000;
            int channels = 1;
            int bitsPerSample = 16;
            int byteRate = sampleRate * channels * bitsPerSample / 8;
            int totalDataLen = pcmData.length + 36;
            int dataLen = pcmData.length;

            byte[] header = new byte[44];
            header[0] = 'R'; header[1] = 'I'; header[2] = 'F'; header[3] = 'F';
            header[4] = (byte) (totalDataLen & 0xff);
            header[5] = (byte) ((totalDataLen >> 8) & 0xff);
            header[6] = (byte) ((totalDataLen >> 16) & 0xff);
            header[7] = (byte) ((totalDataLen >> 24) & 0xff);
            header[8] = 'W'; header[9] = 'A'; header[10] = 'V'; header[11] = 'E';
            header[12] = 'f'; header[13] = 'm'; header[14] = 't'; header[15] = ' ';
            header[16] = 16; header[17] = 0; header[18] = 0; header[19] = 0;
            header[20] = 1; header[21] = 0;
            header[22] = (byte) channels; header[23] = 0;
            header[24] = (byte) (sampleRate & 0xff);
            header[25] = (byte) ((sampleRate >> 8) & 0xff);
            header[26] = (byte) ((sampleRate >> 16) & 0xff);
            header[27] = (byte) ((sampleRate >> 24) & 0xff);
            header[28] = (byte) (byteRate & 0xff);
            header[29] = (byte) ((byteRate >> 8) & 0xff);
            header[30] = (byte) ((byteRate >> 16) & 0xff);
            header[31] = (byte) ((byteRate >> 24) & 0xff);
            header[32] = (byte) (channels * bitsPerSample / 8); header[33] = 0;
            header[34] = (byte) bitsPerSample; header[35] = 0;
            header[36] = 'd'; header[37] = 'a'; header[38] = 't'; header[39] = 'a';
            header[40] = (byte) (dataLen & 0xff);
            header[41] = (byte) ((dataLen >> 8) & 0xff);
            header[42] = (byte) ((dataLen >> 16) & 0xff);
            header[43] = (byte) ((dataLen >> 24) & 0xff);

            File out = new File("/sdcard/last_voice.wav");
            try (FileOutputStream fos = new FileOutputStream(out)) {
                fos.write(header);
                fos.write(pcmData);
            }
        } catch (Throwable ignored) {}
    }
}
