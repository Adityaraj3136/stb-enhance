package com.stb.screenrecorder;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.app.Service;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.content.SharedPreferences;
import android.content.pm.ServiceInfo;
import android.media.AudioDeviceInfo;
import android.media.AudioManager;
import android.media.MediaRecorder;
import android.media.MediaScannerConnection;
import android.media.projection.MediaProjection;
import android.os.Build;
import android.os.Handler;
import android.os.IBinder;
import android.os.Looper;
import android.os.StrictMode;
import android.provider.Settings;
import android.util.Log;
import android.widget.Toast;
import java.io.File;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.Locale;

public class RecorderService extends Service {
    private static final String TAG = "RecorderService";
    private static final String CHANNEL_ID = "stb_screen_recorder_channel";
    private static final int NOTIF_ID = 1001;

    public static final String ACTION_START = "com.stb.screenrecorder.START";
    public static final String ACTION_STOP = "com.stb.screenrecorder.STOP";
    public static final String ACTION_TOGGLE = "com.stb.screenrecorder.TOGGLE";
    public static final String ACTION_PAUSE_TOGGLE = "com.stb.screenrecorder.PAUSE_TOGGLE";
    public static final String ACTION_PAUSE = "com.stb.screenrecorder.PAUSE";
    public static final String ACTION_RESUME = "com.stb.screenrecorder.RESUME";
    public static final String ACTION_STATUS_UPDATE = "com.stb.screenrecorder.STATUS_UPDATE";
    public static final String ACTION_SWITCH_AUDIO_MODE = "com.stb.screenrecorder.SWITCH_AUDIO_MODE";
    public static final String ACTION_TOGGLE_MIC = "com.stb.screenrecorder.TOGGLE_MIC";

    public static volatile boolean sIsRecording = false;
    public static volatile boolean sIsPaused = false;
    public static volatile boolean sIsFinalizing = false;
    public static volatile boolean sIsStarting = false;
    public static volatile long sLastActionTime = 0;
    public static volatile long sRecordingStartTime = 0;
    public static volatile long sPausedTotalMs = 0;
    public static volatile long sPauseStartMs = 0;
    public static volatile int sScreenrecordPid = -1;
    public static volatile String sCurrentOutputFile = null;
    public static volatile MediaProjection sMediaProjection = null;
    public static volatile int sProjectionResultCode = 0;
    public static volatile Intent sProjectionData = null;

    public static void setProjectionData(int resultCode, Intent data) {
        sProjectionResultCode = resultCode;
        sProjectionData = data;
        Log.i(TAG, "Cached Projection data in RecorderService (code=" + resultCode + ")");
    }

    public static boolean hasProjectionData() {
        return sProjectionResultCode != 0 && sProjectionData != null;
    }

    public static void setMediaProjection(MediaProjection mp) {
        sMediaProjection = mp;
        Log.i(TAG, "MediaProjection assigned to RecorderService: " + mp);
    }

    public static MediaProjection getMediaProjection() {
        return sMediaProjection;
    }

    public static void checkOrAcquireProjection(Context ctx) {
        if (!hasProjectionData() && sMediaProjection == null) {
            try {
                Intent tIntent = new Intent(ctx, ProjectionTrampolineActivity.class);
                tIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                ctx.startActivity(tIntent);
                Log.i(TAG, "Dispatched ProjectionTrampolineActivity to acquire MediaProjection");
            } catch (Exception e) {
                Log.w(TAG, "Could not start ProjectionTrampolineActivity", e);
            }
        }
    }

    private FloatingOverlayView mOverlay;
    private Handler mHandler = new Handler(Looper.getMainLooper());
    private boolean mUseOverlay = true;
    private int mOverlayMode = 0; // 0=Red Dot + Timer (Default), 1=Red Dot Only, 2=Disabled
    private boolean mRecordAudio = true;
    private boolean mStereoAudio = true;
    private int mMicSourceIndex = 0; // 0=Mute (Internal Only), 1=Bluetooth, 2=Wired
    private int mFrameRate = 60;

    private File mTempVideoFile;
    private File mTempAudioFile;
    private File mFinalOutputFile;
    private AudioRecorderEngine mAudioEngine;
    private boolean mIsScoStarted = false;

    private Runnable mTimerRunnable = new Runnable() {
        @Override
        public void run() {
            if (!sIsRecording) return;

            long elapsedSec;
            if (sIsPaused) {
                elapsedSec = (sPauseStartMs - sRecordingStartTime - sPausedTotalMs) / 1000;
            } else {
                elapsedSec = (System.currentTimeMillis() - sRecordingStartTime - sPausedTotalMs) / 1000;
            }
            if (elapsedSec < 0) elapsedSec = 0;
            String timeStr = formatSeconds(elapsedSec);

            if (mOverlay != null && mOverlayMode != 2) {
                mOverlay.updateTimer(timeStr);
            }

            Intent updateIntent = new Intent(ACTION_STATUS_UPDATE);
            updateIntent.putExtra("isRecording", true);
            updateIntent.putExtra("isPaused", sIsPaused);
            updateIntent.putExtra("elapsedSeconds", elapsedSec);
            updateIntent.putExtra("timeStr", timeStr);
            sendBroadcast(updateIntent);

            updateNotification(sIsPaused ? "PAUSED (" + timeStr + ")" : "Recording: " + timeStr);
            mHandler.postDelayed(this, 1000);
        }
    };

    private BroadcastReceiver mReceiver = new BroadcastReceiver() {
        @Override
        public void onReceive(Context context, Intent intent) {
            if (intent == null || intent.getAction() == null) return;
            String action = intent.getAction();
            Log.d(TAG, "Broadcast received: " + action);
            handleAction(action, intent);
        }
    };

    @Override
    public void onCreate() {
        super.onCreate();
        StrictMode.setThreadPolicy(new StrictMode.ThreadPolicy.Builder().permitAll().build());
        StrictMode.setVmPolicy(new StrictMode.VmPolicy.Builder().build());
        createNotificationChannel();
        mOverlay = new FloatingOverlayView(this);

        if (!sIsRecording) {
            try {
                Settings.Global.putInt(getContentResolver(), "stb_screen_recorder_active", 0);
                Settings.Global.putInt(getContentResolver(), "stb_screen_recorder_paused", 0);
            } catch (Exception ignored) {}
        }

        IntentFilter filter = new IntentFilter();
        filter.addAction(ACTION_START);
        filter.addAction(ACTION_STOP);
        filter.addAction(ACTION_TOGGLE);
        filter.addAction(ACTION_PAUSE_TOGGLE);
        filter.addAction(ACTION_PAUSE);
        filter.addAction(ACTION_RESUME);
        filter.addAction(ACTION_SWITCH_AUDIO_MODE);
        filter.addAction(ACTION_TOGGLE_MIC);
        registerReceiver(mReceiver, filter);
    }

    @Override
    public int onStartCommand(Intent intent, int flags, int startId) {
        // Guarantee startForeground is ALWAYS called immediately to satisfy Android 8+ foreground service contract
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                startForeground(NOTIF_ID, buildNotification(sIsRecording ? "Recording active" : "Screen Recorder Ready"),
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_MICROPHONE | ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PROJECTION);
            } else {
                startForeground(NOTIF_ID, buildNotification(sIsRecording ? "Recording active" : "Screen Recorder Ready"));
            }
        } catch (Exception e) {
            Log.w(TAG, "startForeground in onStartCommand error", e);
        }

        if (intent != null && intent.getAction() != null) {
            String action = intent.getAction();
            Log.d(TAG, "onStartCommand: " + action);
            handleAction(action, intent);
        }
        return START_NOT_STICKY;
    }

    private synchronized void handleAction(String action, Intent intent) {
        long now = System.currentTimeMillis();
        if (now - sLastActionTime < 800) {
            Log.d(TAG, "Debounce skip in RecorderService (" + (now - sLastActionTime) + "ms) for " + action);
            return;
        }

        if (ACTION_START.equals(action)) {
            sLastActionTime = now;
            startRecordingFromIntent(intent);
        } else if (ACTION_STOP.equals(action)) {
            sLastActionTime = now;
            stopRecording();
        } else if (ACTION_TOGGLE.equals(action)) {
            sLastActionTime = now;
            if (sIsRecording) {
                stopRecording();
            } else {
                startRecordingFromIntent(intent);
            }
        } else if (ACTION_PAUSE_TOGGLE.equals(action)) {
            sLastActionTime = now;
            if (sIsRecording) {
                if (sIsPaused) {
                    resumeRecording();
                } else {
                    pauseRecording();
                }
            }
        } else if (ACTION_PAUSE.equals(action)) {
            if (sIsRecording && !sIsPaused) {
                sLastActionTime = now;
                pauseRecording();
            }
        } else if (ACTION_RESUME.equals(action)) {
            if (sIsRecording && sIsPaused) {
                sLastActionTime = now;
                resumeRecording();
            }
        } else if (ACTION_SWITCH_AUDIO_MODE.equals(action) || ACTION_TOGGLE_MIC.equals(action)) {
            sLastActionTime = now;
            toggleAudioMode();
        }
    }

    private synchronized void toggleAudioMode() {
        if (!sIsRecording) return;
        int newMode = (mMicSourceIndex == 0) ? 1 : 0;
        switchAudioModeTo(newMode);
    }

    private synchronized void switchAudioModeTo(int targetMode) {
        if (!sIsRecording) return;
        mMicSourceIndex = targetMode;
        Log.i(TAG, "switchAudioModeTo: " + (targetMode == 1 ? "BLUETOOTH_MIC (+INTERNAL in recording)" : "MUTE (INTERNAL ONLY)"));

        AudioManager am = (AudioManager) getSystemService(Context.AUDIO_SERVICE);
        if (targetMode == 1) {
            // Mode 1: Bluetooth Mic + Internal in recording (no speaker playback loopback)
            new Thread(() -> {
                if (am != null) {
                    try {
                        am.startBluetoothSco();
                        am.setBluetoothScoOn(true);
                        am.setMode(AudioManager.MODE_IN_COMMUNICATION);
                        mIsScoStarted = true;
                        Log.i(TAG, "Activated Bluetooth SCO link for headset mic");
                    } catch (Exception e) {
                        Log.w(TAG, "Could not start Bluetooth SCO", e);
                    }
                }
                if (mAudioEngine != null) {
                    mAudioEngine.setAudioMode(AudioRecorderEngine.MODE_BLUETOOTH_MIC_AND_INTERNAL);
                }
            }).start();

            if (mOverlay != null) {
                mOverlay.setAudioMode("MIC");
            }
        } else {
            // Mode 0: Mute (Internal audio only, native A2DP playback to earbuds)
            if (mAudioEngine != null) {
                mAudioEngine.setAudioMode(AudioRecorderEngine.MODE_INTERNAL_ONLY);
            }
            new Thread(() -> {
                if (am != null) {
                    try {
                        am.stopBluetoothSco();
                        am.setBluetoothScoOn(false);
                        am.setMode(AudioManager.MODE_NORMAL);
                        mIsScoStarted = false;
                        Log.i(TAG, "Stopped Bluetooth SCO; restored native A2DP audio playback");
                    } catch (Exception e) {
                        Log.w(TAG, "Could not stop Bluetooth SCO", e);
                    }
                }
            }).start();

            if (mOverlay != null) {
                mOverlay.setAudioMode("INT");
            }
        }
    }

    private void startRecordingFromIntent(Intent intent) {
        if (sIsRecording || sIsStarting) {
            Log.w(TAG, "startRecordingFromIntent: already recording or starting, ignoring");
            return;
        }
        if (sIsFinalizing) {
            Log.w(TAG, "startRecordingFromIntent: previous recording is still finalizing, ignoring");
            return;
        }

        sIsStarting = true;
        // Publish global active state immediately to eliminate remote key race condition
        try {
            Settings.Global.putInt(getContentResolver(), "stb_screen_recorder_active", 1);
            Settings.Global.putInt(getContentResolver(), "stb_screen_recorder_paused", 0);
        } catch (Exception ignored) {}

        SharedPreferences prefs = getSharedPreferences("recorder_prefs", MODE_PRIVATE);
        int width = intent != null && intent.hasExtra("width") ? intent.getIntExtra("width", 1920) : prefs.getInt("width", 1920);
        int height = intent != null && intent.hasExtra("height") ? intent.getIntExtra("height", 1080) : prefs.getInt("height", 1080);
        int bitRate = intent != null && intent.hasExtra("bitRate") ? intent.getIntExtra("bitRate", 12000000) : prefs.getInt("bitRate", 12000000);
        int frameRate = intent != null && intent.hasExtra("frameRate") ? intent.getIntExtra("frameRate", 60) : prefs.getInt("frameRate", 60);
        mFrameRate = frameRate;
        mStereoAudio = intent != null && intent.hasExtra("stereoAudio") ? intent.getBooleanExtra("stereoAudio", true) : prefs.getBoolean("stereoAudio", true);
        mMicSourceIndex = intent != null && intent.hasExtra("micSourceIndex") ? intent.getIntExtra("micSourceIndex", 0) : prefs.getInt("micSourceIndex", 0);
        mRecordAudio = true; // Always record audio (internal system/app audio + mic if enabled)
        mOverlayMode = intent != null && intent.hasExtra("overlayMode") ? intent.getIntExtra("overlayMode", 0) : prefs.getInt("overlay_mode", 0);
        mUseOverlay = (mOverlayMode != 2);
        if (mOverlay != null) {
            mOverlay.setOverlayMode(mOverlayMode);
        }
        String targetDirPath = intent != null ? intent.getStringExtra("targetDirPath") : null;
        if (targetDirPath == null) {
            targetDirPath = prefs.getString("targetDirPath", "/sdcard/Recordings");
        }

        File targetDir = new File(targetDirPath);
        if (!targetDir.exists()) {
            targetDir.mkdirs();
        }

        if (sMediaProjection == null) {
            checkOrAcquireProjection(this);
            try { Thread.sleep(150); } catch (InterruptedException ignored) {}
        }

        String timeStamp = new SimpleDateFormat("yyyyMMdd_HHmmss", Locale.US).format(new Date());
        mFinalOutputFile = new File(targetDir, "REC_" + timeStamp + ".mp4");
        sCurrentOutputFile = mFinalOutputFile.getAbsolutePath();

        Log.i(TAG, "Starting Hardware Screen Recording: " + width + "x" + height + " @ " + bitRate + "bps, " + mFrameRate + "fps to " + sCurrentOutputFile + " (Mic: " + mMicSourceIndex + ", Stereo: " + mStereoAudio + ")");

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(NOTIF_ID, buildNotification("Recording active"), 
                ServiceInfo.FOREGROUND_SERVICE_TYPE_MICROPHONE | ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PROJECTION);
        } else {
            startForeground(NOTIF_ID, buildNotification("Recording active"));
        }

        // Create a fresh MediaProjection for each recording session from the cached intent data
        if (hasProjectionData()) {
            try {
                android.media.projection.MediaProjectionManager mpm = (android.media.projection.MediaProjectionManager) getSystemService(Context.MEDIA_PROJECTION_SERVICE);
                if (mpm != null) {
                    sMediaProjection = mpm.getMediaProjection(sProjectionResultCode, (Intent) sProjectionData.clone());
                    Log.i(TAG, "Fresh MediaProjection instantiated for recording session: " + sMediaProjection);
                }
            } catch (Exception e) {
                Log.w(TAG, "Could not create MediaProjection from cached data", e);
            }
        }

        mTempVideoFile = new File(targetDir, ".temp_vid_" + timeStamp + ".mp4");
        mTempAudioFile = new File(targetDir, ".temp_aud_" + timeStamp + ".m4a");

        final String videoPath = mTempVideoFile.getAbsolutePath();
        final int w = width;
        final int h = height;
        final int br = bitRate;

        new Thread(() -> {
            // Settle delay (350ms) to ensure transition to desktop/Home finishes cleanly before video capture starts
            try { Thread.sleep(350); } catch (InterruptedException ignored) {}

            if (!sIsStarting && !sIsRecording) {
                Log.i(TAG, "Recording was cancelled before screenrecord launched");
                try {
                    Settings.Global.putInt(getContentResolver(), "stb_screen_recorder_active", 0);
                } catch (Exception ignored) {}
                stopForeground(true);
                stopSelf();
                return;
            }

            int pid = LocalAdb.startShellScreenrecord(videoPath, w, h, br);

            mHandler.post(() -> {
                if (!sIsStarting && pid > 0) {
                    Log.i(TAG, "Stop was requested while screenrecord was launching, stopping PID: " + pid);
                    new Thread(() -> LocalAdb.stopShellScreenrecord(pid)).start();
                    sIsStarting = false;
                    sIsRecording = false;
                    try {
                        Settings.Global.putInt(getContentResolver(), "stb_screen_recorder_active", 0);
                    } catch (Exception ignored) {}
                    stopForeground(true);
                    stopSelf();
                    return;
                }

                sIsStarting = false;
                if (pid > 0) {
                    sScreenrecordPid = pid;
                    sIsRecording = true;
                    sIsPaused = false;
                    sRecordingStartTime = System.currentTimeMillis();
                    sPausedTotalMs = 0;
                    sPauseStartMs = 0;

                    // Publish global active state for remote key interceptor
                    try {
                        Settings.Global.putInt(getContentResolver(), "stb_screen_recorder_active", 1);
                        Settings.Global.putInt(getContentResolver(), "stb_screen_recorder_paused", 0);
                    } catch (Exception ignored) {}

                    if (mOverlay != null) {
                        mOverlay.setPaused(false);
                        if (mOverlayMode != 2) {
                            mOverlay.show(); // Always show during active recording (Red Dot + Timer or Red Dot Only)
                        } else {
                            mOverlay.hide();
                        }
                    }

                    // Start audio engine concurrently with verified screenrecord PID
                    startAudioRecording(mTempAudioFile);

                    mHandler.post(mTimerRunnable);
                    Log.i(TAG, "Hardware Screen Recording and Audio Engine started concurrently with PID: " + pid);
                } else {
                    sIsStarting = false;
                    try {
                        Settings.Global.putInt(getContentResolver(), "stb_screen_recorder_active", 0);
                    } catch (Exception ignored) {}
                    Log.e(TAG, "Hardware Screen Recording failed to start");
                    Toast.makeText(RecorderService.this, "Failed to start screen recording", Toast.LENGTH_SHORT).show();
                    if (!sIsFinalizing) {
                        stopForeground(true);
                        stopSelf();
                    }
                }
            });
        }).start();
    }

    private void startAudioRecording(File audioFile) {
        try {
            AudioManager am = (AudioManager) getSystemService(Context.AUDIO_SERVICE);
            AudioDeviceInfo targetInputDev = null;
            int audioSource = MediaRecorder.AudioSource.MIC;
            boolean captureMic = (mMicSourceIndex != 0);

            // Route audio according to mMicSourceIndex:
            // 0 = Mute (Mic Off) -> internal app audio only (speakers/earbuds play normally with zero interruption)
            // 1 = Bluetooth Mic -> internal app audio + bluetooth headset mic
            // 2 = Wired / USB Mic -> internal app audio + wired headset mic

            if (mMicSourceIndex == 1 && am != null) {
                // Bluetooth headset mic: only TYPE_BLUETOOTH_SCO has a microphone (A2DP has NO mic!)
                AudioDeviceInfo[] devices = am.getDevices(AudioManager.GET_DEVICES_INPUTS);
                for (AudioDeviceInfo dev : devices) {
                    int type = dev.getType();
                    if (type == AudioDeviceInfo.TYPE_BLUETOOTH_SCO) {
                        targetInputDev = dev;
                        Log.i(TAG, "Found Bluetooth SCO mic input device: " + dev.getProductName());
                        break;
                    }
                }
                if (targetInputDev != null) {
                    try {
                        am.startBluetoothSco();
                        am.setBluetoothScoOn(true);
                        am.setMode(AudioManager.MODE_IN_COMMUNICATION);
                        mIsScoStarted = true;
                        try {
                            am.adjustStreamVolume(AudioManager.STREAM_VOICE_CALL, AudioManager.ADJUST_UNMUTE, 0);
                        } catch (Exception ignored) {}
                        Log.i(TAG, "Activated Bluetooth SCO link & MODE_IN_COMMUNICATION for headset capture/playback");
                    } catch (Exception e) {
                        Log.w(TAG, "Could not start Bluetooth SCO", e);
                    }
                    audioSource = MediaRecorder.AudioSource.VOICE_COMMUNICATION;
                } else {
                    Log.w(TAG, "No Bluetooth mic device; capturing internal audio only");
                    captureMic = false;
                    am.setMode(AudioManager.MODE_NORMAL);
                }
            } else if (mMicSourceIndex == 2 && am != null) {
                // Wired or USB headset mic
                AudioDeviceInfo[] devices = am.getDevices(AudioManager.GET_DEVICES_INPUTS);
                for (AudioDeviceInfo dev : devices) {
                    int type = dev.getType();
                    if (type == AudioDeviceInfo.TYPE_WIRED_HEADSET || type == AudioDeviceInfo.TYPE_USB_HEADSET) {
                        targetInputDev = dev;
                        Log.i(TAG, "Wired/USB headset selected: " + dev.getProductName());
                        break;
                    }
                }
                audioSource = MediaRecorder.AudioSource.MIC;
                am.setMode(AudioManager.MODE_NORMAL);
            } else {
                captureMic = false;
                if (am != null) {
                    am.setMode(AudioManager.MODE_NORMAL);
                }
            }

            if (sMediaProjection == null && hasProjectionData()) {
                try {
                    android.media.projection.MediaProjectionManager mpm = (android.media.projection.MediaProjectionManager) getSystemService(Context.MEDIA_PROJECTION_SERVICE);
                    if (mpm != null) {
                        sMediaProjection = mpm.getMediaProjection(sProjectionResultCode, (Intent) sProjectionData.clone());
                        Log.i(TAG, "Fresh MediaProjection instantiated for audio recording: " + sMediaProjection);
                    }
                } catch (Exception e) {
                    Log.w(TAG, "Could not create MediaProjection in startAudioRecording", e);
                }
            }

            mAudioEngine = new AudioRecorderEngine(
                audioFile, 
                sMediaProjection, 
                true /* captureInternal */, 
                captureMic, 
                audioSource, 
                targetInputDev, 
                mStereoAudio,
                mIsScoStarted,
                captureMic ? AudioRecorderEngine.MODE_BLUETOOTH_MIC_AND_INTERNAL : AudioRecorderEngine.MODE_INTERNAL_ONLY
            );
            boolean success = mAudioEngine.start();
            if (success) {
                if (mOverlay != null) {
                    mOverlay.setAudioMode(captureMic ? "MIC" : "INT");
                }
                Log.i(TAG, "Audio recording active: " + (mStereoAudio ? "STEREO" : "MONO") + " -> " + audioFile.getName());

                // Ensure background media player (SmartTube / Hotstar) stays playing and volume is active
                new Thread(() -> {
                    try { Thread.sleep(300); } catch (InterruptedException ignored) {}
                    try {
                        AudioManager audioMgr = (AudioManager) getSystemService(Context.AUDIO_SERVICE);
                        if (audioMgr != null) {
                            try {
                                audioMgr.adjustStreamVolume(AudioManager.STREAM_MUSIC, AudioManager.ADJUST_UNMUTE, 0);
                            } catch (Exception ignored) {}
                            if (mIsScoStarted) {
                                try {
                                    audioMgr.adjustStreamVolume(AudioManager.STREAM_VOICE_CALL, AudioManager.ADJUST_UNMUTE, 0);
                                } catch (Exception ignored) {}
                            }
                        }
                    } catch (Exception ignored) {}

                    // Send MEDIA_PLAY key event to keep SmartTube / foreground player active
                    try {
                        Runtime.getRuntime().exec("input keyevent 126").waitFor();
                    } catch (Exception ignored) {}
                    try { Thread.sleep(250); } catch (InterruptedException ignored) {}
                    try {
                        Runtime.getRuntime().exec("input keyevent 126").waitFor();
                    } catch (Exception ignored) {}
                }).start();
            } else {
                Log.e(TAG, "Audio recording failed to initialize");
                mAudioEngine = null;
            }
        } catch (Exception e) {
            Log.e(TAG, "Error starting audio recording", e);
            mAudioEngine = null;
        }
    }

    private void pauseRecording() {
        if (!sIsRecording || sIsPaused) return;
        Log.i(TAG, "Pausing screen recording...");
        sIsPaused = true;
        sPauseStartMs = System.currentTimeMillis();

        try {
            Settings.Global.putInt(getContentResolver(), "stb_screen_recorder_paused", 1);
        } catch (Exception ignored) {}

        // Pause audio recorder
        if (mAudioEngine != null) {
            mAudioEngine.pause();
        }

        // Pause video screenrecord via SIGSTOP FIRST before showing pause UI so zero overlay frames are captured!
        final int pid = sScreenrecordPid;
        new Thread(() -> LocalAdb.pauseShellScreenrecord(pid)).start();

        if (mOverlay != null && mOverlayMode != 2) {
            mOverlay.setPaused(true);
            mOverlay.show(); // Always show while paused so user knows
        }

        updateNotification("Recording PAUSED");
    }

    private void resumeRecording() {
        if (!sIsRecording || !sIsPaused) return;
        Log.i(TAG, "Resuming screen recording...");
        sIsPaused = false;
        long pausedDuration = System.currentTimeMillis() - sPauseStartMs;
        if (pausedDuration > 0) {
            sPausedTotalMs += pausedDuration;
        }

        try {
            Settings.Global.putInt(getContentResolver(), "stb_screen_recorder_paused", 0);
        } catch (Exception ignored) {}

        if (mOverlay != null) {
            mOverlay.setPaused(false);
            if (mOverlayMode != 2) {
                mOverlay.show(); // Always show during active recording (Red Dot + Timer or Red Dot Only)
            } else {
                mOverlay.hide();
            }
        }

        // Resume audio recorder
        if (mAudioEngine != null) {
            mAudioEngine.resume();
        }

        // Resume video screenrecord via SIGCONT
        final int pid = sScreenrecordPid;
        new Thread(() -> LocalAdb.resumeShellScreenrecord(pid)).start();

        updateNotification("Recording active");
    }

    private void stopRecording() {
        if (!sIsRecording && !sIsStarting) {
            Log.w(TAG, "stopRecording: not currently recording or starting, ignoring");
            try {
                Settings.Global.putInt(getContentResolver(), "stb_screen_recorder_active", 0);
                Settings.Global.putInt(getContentResolver(), "stb_screen_recorder_paused", 0);
            } catch (Exception ignored) {}
            return;
        }
        Log.i(TAG, "Stopping screen recording...");
        sIsStarting = false;
        sIsRecording = false;
        sIsPaused = false;
        sIsFinalizing = true;
        mHandler.removeCallbacks(mTimerRunnable);

        try {
            Settings.Global.putInt(getContentResolver(), "stb_screen_recorder_active", 0);
            Settings.Global.putInt(getContentResolver(), "stb_screen_recorder_paused", 0);
        } catch (Exception ignored) {}

        if (mOverlay != null) {
            mOverlay.hide();
        }

        final int pid = sScreenrecordPid;
        sScreenrecordPid = -1;

        final File vidFile = mTempVideoFile;
        final File audFile = mTempAudioFile;
        final File finalFile = mFinalOutputFile;
        final boolean hadAudio = mRecordAudio && audFile != null;

        new Thread(() -> {
            try {
                // 1. Stop shell screenrecord first and wait for process to flush video buffers
                LocalAdb.stopShellScreenrecord(pid);

                // 2. Stop audio engine after video process has exited to ensure audio spans the full video duration
                if (mAudioEngine != null) {
                    mAudioEngine.stop();
                    mAudioEngine = null;
                }

                if (sMediaProjection != null) {
                    try { sMediaProjection.stop(); } catch (Exception ignored) {}
                    sMediaProjection = null;
                }

                try {
                    AudioManager am = (AudioManager) getSystemService(Context.AUDIO_SERVICE);
                    if (am != null) {
                        if (mIsScoStarted) {
                            try {
                                am.setBluetoothScoOn(false);
                                am.stopBluetoothSco();
                            } catch (Exception ignored) {}
                            mIsScoStarted = false;
                        }
                        am.setMode(AudioManager.MODE_NORMAL);
                        // Always ensure STREAM_MUSIC is unmuted when recording stops
                        try {
                            am.adjustStreamVolume(AudioManager.STREAM_MUSIC, AudioManager.ADJUST_UNMUTE, 0);
                        } catch (Exception ignored) {}
                    }
                } catch (Exception ignored) {}

                // Always restore default high-fidelity Dolby Surround audio settings
                try {
                    Settings.Global.putInt(getContentResolver(), "encoded_surround_output", 1);
                    Settings.Global.putInt(getContentResolver(), "digital_audio_format", 0);
                } catch (Exception ignored) {}

                // 3. Mux video & audio
                if (hadAudio && audFile != null && audFile.exists() && audFile.length() > 0 && vidFile != null && vidFile.exists()) {
                    Log.i(TAG, "Muxing audio (" + audFile.length() + "B) & video (" + vidFile.length() + "B) @ " + mFrameRate + "fps into " + finalFile.getAbsolutePath());
                    boolean success = AudioMuxerHelper.mux(vidFile, audFile, finalFile, mFrameRate);
                    if (success) {
                        try { vidFile.delete(); } catch (Exception ignored) {}
                        try { audFile.delete(); } catch (Exception ignored) {}
                        Log.i(TAG, "Muxing completed successfully: " + finalFile.length() + " bytes");
                    } else {
                        Log.w(TAG, "Muxing failed, falling back to video-only file");
                        vidFile.renameTo(finalFile);
                    }
                } else if (vidFile != null && vidFile.exists() && !vidFile.equals(finalFile)) {
                    vidFile.renameTo(finalFile);
                }

                // Notify media scanner so the file is immediately recognized system-wide
                if (finalFile != null && finalFile.exists()) {
                    MediaScannerConnection.scanFile(
                        RecorderService.this,
                        new String[]{ finalFile.getAbsolutePath() },
                        new String[]{ "video/mp4" },
                        null
                    );
                }

                mHandler.post(() -> {
                    Toast.makeText(RecorderService.this, "Recording saved: " + finalFile.getName(), Toast.LENGTH_LONG).show();

                    Intent doneIntent = new Intent(ACTION_STATUS_UPDATE);
                    doneIntent.putExtra("isRecording", false);
                    doneIntent.putExtra("isPaused", false);
                    doneIntent.putExtra("filePath", finalFile.getAbsolutePath());
                    sendBroadcast(doneIntent);

                    sIsFinalizing = false;
                    stopForeground(true);
                    stopSelf();
                });
            } catch (Exception e) {
                Log.e(TAG, "Error finalizing recording", e);
                mHandler.post(() -> {
                    sIsFinalizing = false;
                    stopForeground(true);
                    stopSelf();
                });
            }
        }).start();
    }

    private Notification buildNotification(String content) {
        Intent openIntent = new Intent(this, MainActivity.class);
        PendingIntent pOpen = PendingIntent.getActivity(this, 0, openIntent, PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);

        Intent stopIntent = new Intent(ACTION_STOP);
        PendingIntent pStop = PendingIntent.getBroadcast(this, 1, stopIntent, PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);

        Notification.Builder b = new Notification.Builder(this)
            .setContentTitle("Screen Recorder")
            .setContentText(content)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentIntent(pOpen)
            .addAction(new Notification.Action.Builder(null, "Stop Recording", pStop).build())
            .setOngoing(true);

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            b.setChannelId(CHANNEL_ID);
        }
        return b.build();
    }

    private void updateNotification(String content) {
        NotificationManager nm = (NotificationManager) getSystemService(Context.NOTIFICATION_SERVICE);
        if (nm != null) {
            nm.notify(NOTIF_ID, buildNotification(content));
        }
    }

    private void createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            NotificationChannel chan = new NotificationChannel(
                CHANNEL_ID,
                "Screen Recording Service",
                NotificationManager.IMPORTANCE_LOW
            );
            chan.setDescription("Active screen recording indicator");
            NotificationManager nm = (NotificationManager) getSystemService(Context.NOTIFICATION_SERVICE);
            if (nm != null) {
                nm.createNotificationChannel(chan);
            }
        }
    }

    private String formatSeconds(long sec) {
        long h = sec / 3600;
        long m = (sec % 3600) / 60;
        long s = sec % 60;
        return String.format(Locale.US, "%02d:%02d:%02d", h, m, s);
    }

    @Override
    public void onDestroy() {
        super.onDestroy();
        try {
            unregisterReceiver(mReceiver);
        } catch (Exception ignored) {}
        if (sIsRecording) {
            stopRecording();
        }
        if (mIsScoStarted) {
            try {
                AudioManager am = (AudioManager) getSystemService(Context.AUDIO_SERVICE);
                if (am != null) {
                    am.setBluetoothScoOn(false);
                    am.stopBluetoothSco();
                    am.setMode(AudioManager.MODE_NORMAL);
                }
            } catch (Exception ignored) {}
            mIsScoStarted = false;
        }
    }

    @Override
    public IBinder onBind(Intent intent) {
        return null;
    }
}
