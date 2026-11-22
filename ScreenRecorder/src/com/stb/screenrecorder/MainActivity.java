package com.stb.screenrecorder;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.content.SharedPreferences;
import android.graphics.Color;
import android.media.AudioDeviceInfo;
import android.media.AudioManager;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.os.StrictMode;
import android.util.Log;
import android.view.KeyEvent;
import android.view.LayoutInflater;
import android.view.View;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.widget.Toast;
import java.io.File;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Date;
import java.util.List;
import java.util.Locale;

public class MainActivity extends Activity {
    private static final String TAG = "ScreenRecorderMain";

    // UI Elements
    private TextView mTxtStorageSummary;
    private TextView mTxtStatusPill;
    private Button mBtnRecord;
    private TextView mTxtRecordingTimer;
    private Button mBtnRefreshStorage;

    // Settings Cards
    private LinearLayout mCardResolution;
    private TextView mTxtValResolution;
    private LinearLayout mCardFrameRate;
    private TextView mTxtValFrameRate;
    private LinearLayout mCardBitrate;
    private TextView mTxtValBitrate;
    private LinearLayout mCardStereoAudio;
    private TextView mTxtValStereoAudio;
    private LinearLayout mCardMicSource;
    private TextView mTxtValMicSource;
    private LinearLayout mCardStorage;
    private TextView mTxtValStorage;
    private LinearLayout mCardOverlay;
    private TextView mTxtValOverlay;

    // Gallery
    private TextView mTxtGalleryTitle;
    private Button mBtnRefreshGallery;
    private LinearLayout mLayoutRecordingsList;
    private TextView mTxtEmptyGallery;

    // Settings state
    private int mResolutionIndex = 0;
    private final int[][] RESOLUTIONS = {
        {1920, 1080},
        {1280, 720},
        {960, 540}
    };
    private final String[] RESOLUTION_NAMES = {
        "1080p Full HD (1920x1080)",
        "720p HD (1280x720)",
        "540p SD (960x540)"
    };

    private int mFpsIndex = 0;
    private final int[] FRAME_RATES = {60, 50, 30, 24};
    private final String[] FRAME_RATE_NAMES = {
        "60 FPS (Ultra Smooth)",
        "50 FPS (PAL / TV Standard)",
        "30 FPS (Standard Video)",
        "24 FPS (Cinema / Film)"
    };

    private int mBitrateIndex = 1;
    private final int[] BITRATES = {24000000, 12000000, 8000000, 4000000};
    private final String[] BITRATE_NAMES = {
        "24 Mbps (Ultra Crystal Clear)",
        "12 Mbps (High Quality - Recommended)",
        "8 Mbps (Standard)",
        "4 Mbps (Compact)"
    };

    private boolean mStereoAudioEnabled = true;

    // Mic source: 0 = Mute (Internal Only), 1 = Bluetooth Mic, 2 = Wired/USB Mic
    private int mMicSourceIndex = 0;

    private int mStorageIndex = 0;
    private List<StorageHelper.StorageTarget> mStorageTargets = new ArrayList<>();
    private static final String[] OVERLAY_MODES = { "RED DOT + TIMER", "RED DOT ONLY", "DISABLED" };
    private static final String[] OVERLAY_COLORS = { "#00E676", "#FFA000", "#90A4AE" };
    private int mOverlayMode = 0; // 0=Red Dot + Timer (Default), 1=Red Dot Only, 2=Disabled
    private boolean mUseOverlay = true;

    private Handler mHandler = new Handler(Looper.getMainLooper());
    private BluetoothMicHelper mBtHelper;

    private boolean mIsCountingDown = false;
    private int mCountdownSeconds = 3;
    private Runnable mCountdownRunnable = new Runnable() {
        @Override
        public void run() {
            if (!mIsCountingDown) return;
            if (mCountdownSeconds > 0) {
                mBtnRecord.setText("● STARTING IN " + mCountdownSeconds + "s... (CANCEL)");
                mBtnRecord.setBackgroundResource(R.drawable.btn_record_active);
                mCountdownSeconds--;
                mHandler.postDelayed(this, 1000);
            } else {
                mIsCountingDown = false;
                mBtnRecord.setText("● START RECORDING");
                mBtnRecord.setBackgroundResource(R.drawable.btn_record_idle);

                // 1. Dispatch startForegroundService FIRST while MainActivity is active and TOP!
                // This guarantees Android 11 grants while-in-use microphone access!
                startRecordingService();

                // 2. Immediately minimize to Home so no app UI is captured in the recording
                try {
                    Intent homeIntent = new Intent(Intent.ACTION_MAIN);
                    homeIntent.addCategory(Intent.CATEGORY_HOME);
                    homeIntent.setFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                    startActivity(homeIntent);
                } catch (Exception ignored) {}
            }
        }
    };

    private void startCountdown() {
        mIsCountingDown = true;
        mCountdownSeconds = 3;
        mCountdownRunnable.run();
    }

    private void cancelCountdown() {
        if (!mIsCountingDown) return;
        mIsCountingDown = false;
        mHandler.removeCallbacks(mCountdownRunnable);
        mBtnRecord.setText("● START RECORDING");
        mBtnRecord.setBackgroundResource(R.drawable.btn_record_idle);
        Toast.makeText(this, "Countdown cancelled", Toast.LENGTH_SHORT).show();
    }

    private boolean isWiredHeadsetConnected() {
        try {
            AudioManager am = (AudioManager) getSystemService(Context.AUDIO_SERVICE);
            if (am != null) {
                AudioDeviceInfo[] devices = am.getDevices(AudioManager.GET_DEVICES_INPUTS);
                for (AudioDeviceInfo dev : devices) {
                    int type = dev.getType();
                    if (type == AudioDeviceInfo.TYPE_WIRED_HEADSET || type == AudioDeviceInfo.TYPE_USB_HEADSET) {
                        return true;
                    }
                }
            }
        } catch (Exception ignored) {}
        return false;
    }

    private void updateStereoCardUI() {
        if (mTxtValStereoAudio == null) return;
        if (mStereoAudioEnabled) {
            mTxtValStereoAudio.setText("ENABLED (2-Ch)");
            mTxtValStereoAudio.setTextColor(Color.parseColor("#00E676"));
        } else {
            mTxtValStereoAudio.setText("DISABLED (Mono)");
            mTxtValStereoAudio.setTextColor(Color.parseColor("#90A4AE"));
        }
    }

    private void updateMicCardUI() {
        if (mTxtValMicSource == null) return;

        BluetoothMicHelper.BtDeviceMicInfo btInfo = (mBtHelper != null) ? mBtHelper.getDeviceMicInfo() : null;

        if (mMicSourceIndex == 0) {
            mTxtValMicSource.setText("Mute (Internal Sound Only)");
            mTxtValMicSource.setTextColor(Color.parseColor("#00E676"));
        } else if (mMicSourceIndex == 1) {
            if (btInfo != null) {
                if (btInfo.state == BluetoothMicHelper.MicSupportState.MIC_SUPPORTED) {
                    mTxtValMicSource.setText("Bluetooth: " + btInfo.deviceName);
                    mTxtValMicSource.setTextColor(Color.parseColor("#00E676"));
                } else if (btInfo.state == BluetoothMicHelper.MicSupportState.NO_MIC_SUPPORTED) {
                    mTxtValMicSource.setText("Bluetooth: " + btInfo.deviceName + " (No Mic)");
                    mTxtValMicSource.setTextColor(Color.parseColor("#FF9800"));
                } else {
                    mTxtValMicSource.setText("No Bluetooth mic connected");
                    mTxtValMicSource.setTextColor(Color.parseColor("#90A4AE"));
                }
            } else {
                mTxtValMicSource.setText("No Bluetooth mic connected");
                mTxtValMicSource.setTextColor(Color.parseColor("#90A4AE"));
            }
        } else if (mMicSourceIndex == 2) {
            mTxtValMicSource.setText("Earphone / Wired Mic");
            mTxtValMicSource.setTextColor(Color.parseColor("#00E676"));
        }
    }

    private BroadcastReceiver mStatusReceiver = new BroadcastReceiver() {
        @Override
        public void onReceive(Context context, Intent intent) {
            if (intent == null) return;
            boolean isRecording = intent.getBooleanExtra("isRecording", false);
            boolean isPaused = intent.getBooleanExtra("isPaused", false);
            if (isRecording) {
                String timeStr = intent.getStringExtra("timeStr");
                updateRecordingUI(true, isPaused, timeStr);
            } else {
                updateRecordingUI(false, false, null);
                mHandler.postDelayed(() -> {
                    refreshStorageTargets();
                    loadRecordingsGallery();
                }, 400);
            }
        }
    };

    @Override
    protected void onNewIntent(Intent intent) {
        super.onNewIntent(intent);
        setIntent(intent);
        handleIncomingIntent(intent);
    }

    private void handleIncomingIntent(Intent intent) {
        if (intent == null) return;
        if ("com.stb.screenrecorder.START_COUNTDOWN".equals(intent.getAction()) || intent.getBooleanExtra("auto_record", false)) {
            if (!RecorderService.sIsRecording && !mIsCountingDown) {
                startCountdown();
            }
        }
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        StrictMode.setThreadPolicy(new StrictMode.ThreadPolicy.Builder().permitAll().build());
        StrictMode.setVmPolicy(new StrictMode.VmPolicy.Builder().build());

        setContentView(R.layout.activity_main);

        mBtHelper = new BluetoothMicHelper(this, info -> updateMicCardUI());

        initViews();
        loadSavedPreferences();
        savePreferences();
        setupClickListeners();

        LocalAdb.ensurePermissions(this);
        RecorderService.checkOrAcquireProjection(this);

        handleIncomingIntent(getIntent());

        new Thread(() -> {
            List<StorageHelper.StorageTarget> targets = StorageHelper.getAvailableTargets(this);
            mHandler.post(() -> {
                mStorageTargets = targets;
                updateStorageCardUI();
                loadRecordingsGallery();
            });
        }).start();

        if (RecorderService.sIsRecording) {
            updateRecordingUI(true, RecorderService.sIsPaused, null);
        } else {
            updateRecordingUI(false, false, null);
        }
    }

    private void initViews() {
        mTxtStorageSummary = findViewById(R.id.txtStorageSummary);
        mTxtStatusPill = findViewById(R.id.txtStatusPill);
        mBtnRecord = findViewById(R.id.btnRecord);
        mTxtRecordingTimer = findViewById(R.id.txtRecordingTimer);
        mBtnRefreshStorage = findViewById(R.id.btnRefreshStorage);

        mCardResolution = findViewById(R.id.cardResolution);
        mTxtValResolution = findViewById(R.id.txtValResolution);
        mCardFrameRate = findViewById(R.id.cardFrameRate);
        mTxtValFrameRate = findViewById(R.id.txtValFrameRate);
        mCardBitrate = findViewById(R.id.cardBitrate);
        mTxtValBitrate = findViewById(R.id.txtValBitrate);
        mCardStereoAudio = findViewById(R.id.cardStereoAudio);
        mTxtValStereoAudio = findViewById(R.id.txtValStereoAudio);
        mCardMicSource = findViewById(R.id.cardMicSource);
        mTxtValMicSource = findViewById(R.id.txtValMicSource);
        mCardStorage = findViewById(R.id.cardStorage);
        mTxtValStorage = findViewById(R.id.txtValStorage);
        mCardOverlay = findViewById(R.id.cardOverlay);
        mTxtValOverlay = findViewById(R.id.txtValOverlay);

        mTxtGalleryTitle = findViewById(R.id.txtGalleryTitle);
        mBtnRefreshGallery = findViewById(R.id.btnRefreshGallery);
        mLayoutRecordingsList = findViewById(R.id.layoutRecordingsList);
        mTxtEmptyGallery = findViewById(R.id.txtEmptyGallery);

        mBtnRecord.requestFocus();
    }

    private void loadSavedPreferences() {
        SharedPreferences prefs = getSharedPreferences("recorder_prefs", MODE_PRIVATE);
        mResolutionIndex = prefs.getInt("res_idx", 0);
        mFpsIndex = prefs.getInt("fps_idx", 0);
        if (mFpsIndex < 0 || mFpsIndex >= FRAME_RATES.length) {
            mFpsIndex = 0;
        }
        mBitrateIndex = prefs.getInt("bitrate_idx", 1);
        mStereoAudioEnabled = prefs.getBoolean("stereoAudio", true);
        // Default to Mode 0 (Internal Sound Only) so Bluetooth speakers/earbuds stay 100% native A2DP without SCO
        boolean migratedV6 = prefs.getBoolean("migrated_mic_v6", false);
        if (!migratedV6) {
            mMicSourceIndex = 0;
            prefs.edit().putBoolean("migrated_mic_v6", true).putInt("micSourceIndex", 0).apply();
        } else {
            mMicSourceIndex = prefs.getInt("micSourceIndex", 0);
        }

        int maxModes = isWiredHeadsetConnected() ? 3 : 2;
        if (mMicSourceIndex >= maxModes) {
            mMicSourceIndex = 0;
        }

        mOverlayMode = prefs.getInt("overlay_mode", 0);
        mUseOverlay = (mOverlayMode != 2);

        mTxtValResolution.setText(RESOLUTION_NAMES[mResolutionIndex]);
        mTxtValFrameRate.setText(FRAME_RATE_NAMES[mFpsIndex]);
        mTxtValBitrate.setText(BITRATE_NAMES[mBitrateIndex]);
        updateStereoCardUI();
        updateMicCardUI();
        updateOverlayCardUI();
    }

    private void updateOverlayCardUI() {
        if (mOverlayMode < 0 || mOverlayMode >= OVERLAY_MODES.length) {
            mOverlayMode = 0;
        }
        mUseOverlay = (mOverlayMode != 2);
        mTxtValOverlay.setText(OVERLAY_MODES[mOverlayMode]);
        mTxtValOverlay.setTextColor(Color.parseColor(OVERLAY_COLORS[mOverlayMode]));
    }

    private void savePreferences() {
        SharedPreferences.Editor edit = getSharedPreferences("recorder_prefs", MODE_PRIVATE).edit();
        edit.putInt("res_idx", mResolutionIndex);
        edit.putInt("width", RESOLUTIONS[mResolutionIndex][0]);
        edit.putInt("height", RESOLUTIONS[mResolutionIndex][1]);
        edit.putInt("fps_idx", mFpsIndex);
        edit.putInt("frameRate", FRAME_RATES[mFpsIndex]);
        edit.putInt("bitrate_idx", mBitrateIndex);
        edit.putInt("bitRate", BITRATES[mBitrateIndex]);
        edit.putBoolean("stereoAudio", mStereoAudioEnabled);
        edit.putInt("micSourceIndex", mMicSourceIndex);
        edit.putBoolean("recordAudio", mMicSourceIndex != 0);
        edit.putInt("overlay_mode", mOverlayMode);
        edit.putBoolean("useOverlay", mUseOverlay);
        if (mStorageIndex < mStorageTargets.size()) {
            edit.putString("targetDirPath", mStorageTargets.get(mStorageIndex).recordingsDir.getAbsolutePath());
        }
        edit.apply();
    }

    private void setupClickListeners() {
        mBtnRecord.setOnClickListener(v -> {
            if (RecorderService.sIsRecording) {
                if (RecorderService.sIsPaused) {
                    resumeRecordingService();
                } else {
                    stopRecordingService();
                }
            } else {
                if (mIsCountingDown) {
                    cancelCountdown();
                } else {
                    startCountdown();
                }
            }
        });

        mBtnRefreshStorage.setOnClickListener(v -> {
            refreshStorageTargets();
            Toast.makeText(this, "Storage drives scanned", Toast.LENGTH_SHORT).show();
        });

        mCardResolution.setOnClickListener(v -> {
            if (RecorderService.sIsRecording || RecorderService.sIsStarting) {
                Toast.makeText(this, "⚠️ Cannot change resolution while recording is active", Toast.LENGTH_SHORT).show();
                return;
            }
            mResolutionIndex = (mResolutionIndex + 1) % RESOLUTIONS.length;
            mTxtValResolution.setText(RESOLUTION_NAMES[mResolutionIndex]);
            savePreferences();
        });

        mCardFrameRate.setOnClickListener(v -> {
            if (RecorderService.sIsRecording || RecorderService.sIsStarting) {
                Toast.makeText(this, "⚠️ Cannot change frame rate while recording is active", Toast.LENGTH_SHORT).show();
                return;
            }
            mFpsIndex = (mFpsIndex + 1) % FRAME_RATES.length;
            mTxtValFrameRate.setText(FRAME_RATE_NAMES[mFpsIndex]);
            savePreferences();
            Toast.makeText(this, "Frame Rate: " + FRAME_RATE_NAMES[mFpsIndex], Toast.LENGTH_SHORT).show();
        });

        mCardBitrate.setOnClickListener(v -> {
            if (RecorderService.sIsRecording || RecorderService.sIsStarting) {
                Toast.makeText(this, "⚠️ Cannot change bitrate while recording is active", Toast.LENGTH_SHORT).show();
                return;
            }
            mBitrateIndex = (mBitrateIndex + 1) % BITRATES.length;
            mTxtValBitrate.setText(BITRATE_NAMES[mBitrateIndex]);
            savePreferences();
        });

        mCardStereoAudio.setOnClickListener(v -> {
            mStereoAudioEnabled = !mStereoAudioEnabled;
            updateStereoCardUI();
            savePreferences();
            String msg = mStereoAudioEnabled ? "Stereo Audio ENABLED (2-Channel, Speakers Active)" : "Stereo Audio DISABLED (Mono)";
            Toast.makeText(this, msg, Toast.LENGTH_SHORT).show();
        });

        mCardMicSource.setOnClickListener(v -> {
            boolean hasWired = isWiredHeadsetConnected();
            int maxModes = hasWired ? 3 : 2;
            int next = (mMicSourceIndex + 1) % maxModes;

            if (next == 0) {
                Toast.makeText(this, "Internal Audio Only (Mic Muted) • Full TV Sound", Toast.LENGTH_SHORT).show();
            } else if (next == 1) {
                if (mBtHelper != null) {
                    BluetoothMicHelper.BtDeviceMicInfo btInfo = mBtHelper.getDeviceMicInfo();
                    if (btInfo.state == BluetoothMicHelper.MicSupportState.NO_MIC_SUPPORTED) {
                        Toast.makeText(this, btInfo.deviceName + " has no mic (Speaker only)", Toast.LENGTH_LONG).show();
                    } else if (btInfo.state == BluetoothMicHelper.MicSupportState.NO_DEVICE_CONNECTED) {
                        Toast.makeText(this, "No Bluetooth mic connected", Toast.LENGTH_SHORT).show();
                    } else {
                        Toast.makeText(this, "Internal Audio + Bluetooth: " + btInfo.deviceName, Toast.LENGTH_SHORT).show();
                    }
                }
            } else if (next == 2) {
                Toast.makeText(this, "Internal Audio + Wired Headset Mic", Toast.LENGTH_SHORT).show();
            }

            mMicSourceIndex = next;
            updateMicCardUI();
            savePreferences();
        });

        mCardStorage.setOnClickListener(v -> {
            if (mStorageTargets.size() > 1) {
                mStorageIndex = (mStorageIndex + 1) % mStorageTargets.size();
                updateStorageCardUI();
                savePreferences();
                loadRecordingsGallery();
            } else {
                Toast.makeText(this, "Only internal storage detected", Toast.LENGTH_SHORT).show();
            }
        });

        mCardOverlay.setOnClickListener(v -> {
            mOverlayMode = (mOverlayMode + 1) % OVERLAY_MODES.length;
            updateOverlayCardUI();
            savePreferences();
            if (mOverlayMode == 0) {
                Toast.makeText(this, "Floating Indicator: RED DOT + TIMER (Blinking red dot with elapsed timer)", Toast.LENGTH_SHORT).show();
            } else if (mOverlayMode == 1) {
                Toast.makeText(this, "Floating Indicator: RED DOT ONLY (Minimalist blinking red dot)", Toast.LENGTH_SHORT).show();
            } else {
                Toast.makeText(this, "Floating Indicator: DISABLED", Toast.LENGTH_SHORT).show();
            }
        });

        mBtnRefreshGallery.setOnClickListener(v -> {
            loadRecordingsGallery();
            Toast.makeText(this, "Recordings refreshed", Toast.LENGTH_SHORT).show();
        });
    }

    private void startRecordingService() {
        savePreferences();
        Intent intent = new Intent(this, RecorderService.class);
        intent.setAction(RecorderService.ACTION_START);
        intent.putExtra("width", RESOLUTIONS[mResolutionIndex][0]);
        intent.putExtra("height", RESOLUTIONS[mResolutionIndex][1]);
        intent.putExtra("fps_idx", mFpsIndex);
        intent.putExtra("frameRate", FRAME_RATES[mFpsIndex]);
        intent.putExtra("bitRate", BITRATES[mBitrateIndex]);
        intent.putExtra("stereoAudio", mStereoAudioEnabled);
        intent.putExtra("micSourceIndex", mMicSourceIndex);
        intent.putExtra("recordAudio", mMicSourceIndex != 0);
        intent.putExtra("overlayMode", mOverlayMode);
        intent.putExtra("useOverlay", mOverlayMode != 2);

        if (mStorageIndex < mStorageTargets.size()) {
            intent.putExtra("targetDirPath", mStorageTargets.get(mStorageIndex).recordingsDir.getAbsolutePath());
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundService(intent);
        } else {
            startService(intent);
        }
        updateRecordingUI(true, false, "00:00:00");
    }

    private void stopRecordingService() {
        Intent intent = new Intent(this, RecorderService.class);
        intent.setAction(RecorderService.ACTION_STOP);
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundService(intent);
        } else {
            startService(intent);
        }
        updateRecordingUI(false, false, null);
    }

    private void pauseRecordingService() {
        Intent intent = new Intent(this, RecorderService.class);
        intent.setAction(RecorderService.ACTION_PAUSE);
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundService(intent);
        } else {
            startService(intent);
        }
    }

    private void resumeRecordingService() {
        Intent intent = new Intent(this, RecorderService.class);
        intent.setAction(RecorderService.ACTION_RESUME);
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundService(intent);
        } else {
            startService(intent);
        }
    }

    @Override
    public boolean dispatchKeyEvent(KeyEvent event) {
        if (event.getKeyCode() == KeyEvent.KEYCODE_BACK) {
            if (event.getAction() == KeyEvent.ACTION_DOWN) {
                if (mIsCountingDown) {
                    cancelCountdown();
                    return true;
                }
                finish();
            }
            return true;
        }
        return super.dispatchKeyEvent(event);
    }

    @Override
    public void onBackPressed() {
        if (mIsCountingDown) {
            cancelCountdown();
            return;
        }
        finish();
    }

    @Override
    public boolean onKeyDown(int keyCode, KeyEvent event) {
        if (event.getAction() == KeyEvent.ACTION_DOWN) {
            if (keyCode == KeyEvent.KEYCODE_BACK) {
                if (mIsCountingDown) {
                    cancelCountdown();
                    return true;
                }
                finish();
                return true;
            } else if (keyCode == KeyEvent.KEYCODE_MEDIA_RECORD || keyCode == KeyEvent.KEYCODE_R) {
                if (mIsCountingDown) {
                    cancelCountdown();
                    return true;
                }
                if (RecorderService.sIsRecording) {
                    stopRecordingService();
                } else {
                    startCountdown();
                }
                return true;
            } else if (keyCode == KeyEvent.KEYCODE_MEDIA_PLAY_PAUSE || keyCode == KeyEvent.KEYCODE_MEDIA_PAUSE) {
                if (RecorderService.sIsRecording) {
                    if (RecorderService.sIsPaused) {
                        resumeRecordingService();
                    } else {
                        pauseRecordingService();
                    }
                    return true;
                }
            } else if (keyCode == KeyEvent.KEYCODE_M || keyCode == KeyEvent.KEYCODE_MUTE || keyCode == KeyEvent.KEYCODE_F5 || keyCode == 135 || keyCode == 248) {
                if (RecorderService.sIsRecording) {
                    Intent intent = new Intent(RecorderService.ACTION_SWITCH_AUDIO_MODE);
                    intent.setClass(this, RecorderService.class);
                    startService(intent);
                    return true;
                }
            }
        }
        return super.onKeyDown(keyCode, event);
    }

    private void updateRecordingUI(boolean isRecording, boolean isPaused, String timeStr) {
        if (isRecording) {
            if (isPaused) {
                mBtnRecord.setText("❚❚ RESUME RECORDING");
                mBtnRecord.setBackgroundResource(R.drawable.btn_record_active);
                mTxtStatusPill.setText("❚❚ PAUSED");
                mTxtStatusPill.setTextColor(Color.parseColor("#FFA000"));
                mTxtStatusPill.setBackgroundResource(R.drawable.pill_status_rec);
            } else {
                mBtnRecord.setText("■ STOP RECORDING");
                mBtnRecord.setBackgroundResource(R.drawable.btn_record_active);
                mTxtStatusPill.setText("● RECORDING");
                mTxtStatusPill.setTextColor(Color.parseColor("#FF1744"));
                mTxtStatusPill.setBackgroundResource(R.drawable.pill_status_rec);
            }
            mTxtRecordingTimer.setVisibility(View.VISIBLE);
            if (timeStr != null) {
                mTxtRecordingTimer.setText(timeStr);
            }
            if (mCardFrameRate != null) mCardFrameRate.setAlpha(0.5f);
            if (mCardResolution != null) mCardResolution.setAlpha(0.5f);
            if (mCardBitrate != null) mCardBitrate.setAlpha(0.5f);
        } else {
            mBtnRecord.setText("● START RECORDING");
            mBtnRecord.setBackgroundResource(R.drawable.btn_record_idle);
            mTxtStatusPill.setText("READY");
            mTxtStatusPill.setTextColor(Color.parseColor("#90A4AE"));
            mTxtStatusPill.setBackgroundResource(R.drawable.pill_status_idle);
            mTxtRecordingTimer.setVisibility(View.GONE);
            if (mCardFrameRate != null) mCardFrameRate.setAlpha(1.0f);
            if (mCardResolution != null) mCardResolution.setAlpha(1.0f);
            if (mCardBitrate != null) mCardBitrate.setAlpha(1.0f);
        }
    }

    private void refreshStorageTargets() {
        new Thread(() -> {
            List<StorageHelper.StorageTarget> targets = StorageHelper.getAvailableTargets(this);
            mHandler.post(() -> {
                mStorageTargets = targets;
                if (mStorageIndex >= mStorageTargets.size()) {
                    mStorageIndex = 0;
                }
                updateStorageCardUI();
                savePreferences();
                loadRecordingsGallery();
            });
        }).start();
    }

    private void updateStorageCardUI() {
        if (mStorageTargets.isEmpty()) {
            mTxtValStorage.setText("No Storage Found");
            mTxtStorageSummary.setText("Storage: Unavailable");
            return;
        }
        StorageHelper.StorageTarget cur = mStorageTargets.get(mStorageIndex);
        long free = cur.getFreeBytes();
        long total = cur.getTotalBytes();
        String freeStr = StorageHelper.formatBytes(free);
        String totalStr = StorageHelper.formatBytes(total);

        mTxtValStorage.setText(cur.label + " (" + freeStr + " free)");
        mTxtStorageSummary.setText("Active: " + cur.label + " • " + freeStr + " free of " + totalStr);
    }

    private void loadRecordingsGallery() {
        mLayoutRecordingsList.removeAllViews();
        if (mStorageTargets.isEmpty()) {
            mTxtEmptyGallery.setVisibility(View.VISIBLE);
            mTxtGalleryTitle.setText("SAVED RECORDINGS (0)");
            return;
        }

        StorageHelper.StorageTarget cur = mStorageTargets.get(mStorageIndex);
        File recDir = cur.recordingsDir;
        if (!recDir.exists()) {
            recDir.mkdirs();
        }

        File[] files = recDir.listFiles((dir, name) -> name.toLowerCase(Locale.US).endsWith(".mp4") && !name.startsWith(".temp_"));
        if (files == null || files.length == 0) {
            mTxtEmptyGallery.setVisibility(View.VISIBLE);
            mTxtGalleryTitle.setText("SAVED RECORDINGS (0)");
            return;
        }

        mTxtEmptyGallery.setVisibility(View.GONE);
        mTxtGalleryTitle.setText("SAVED RECORDINGS (" + files.length + ")");

        List<RecordingItem> items = new ArrayList<>();
        for (File f : files) {
            items.add(new RecordingItem(f));
        }
        Collections.sort(items, (a, b) -> Long.compare(b.lastModified, a.lastModified));

        LayoutInflater inflater = LayoutInflater.from(this);
        SimpleDateFormat sdf = new SimpleDateFormat("MMM dd, hh:mm a", Locale.US);

        for (final RecordingItem item : items) {
            View itemView = inflater.inflate(R.layout.item_recording, mLayoutRecordingsList, false);
            TextView txtName = itemView.findViewById(R.id.itemFileName);
            TextView txtDetails = itemView.findViewById(R.id.itemFileDetails);
            Button btnPlay = itemView.findViewById(R.id.btnItemPlay);
            Button btnDelete = itemView.findViewById(R.id.btnItemDelete);

            txtName.setText(item.name);
            String sizeStr = StorageHelper.formatBytes(item.sizeBytes);
            String dateStr = sdf.format(new Date(item.lastModified));
            txtDetails.setText(sizeStr + " • " + dateStr + " • " + item.file.getParent());

            btnPlay.setOnClickListener(v -> playVideo(item.file));
            btnDelete.setOnClickListener(v -> confirmDelete(item.file));

            mLayoutRecordingsList.addView(itemView);
        }
    }

    private void playVideo(File file) {
        try {
            Intent intent = new Intent(Intent.ACTION_VIEW);
            Uri uri = Uri.fromFile(file);
            intent.setDataAndType(uri, "video/mp4");
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_GRANT_READ_URI_PERMISSION);
            startActivity(intent);
        } catch (Exception e) {
            Toast.makeText(this, "Could not open video player: " + e.getMessage(), Toast.LENGTH_LONG).show();
        }
    }

    private void confirmDelete(File file) {
        new AlertDialog.Builder(this)
            .setTitle("Delete Recording?")
            .setMessage("Are you sure you want to delete " + file.getName() + "?")
            .setPositiveButton("Delete", (dialog, which) -> {
                if (file.delete()) {
                    Toast.makeText(this, "File deleted", Toast.LENGTH_SHORT).show();
                    loadRecordingsGallery();
                    updateStorageCardUI();
                } else {
                    Toast.makeText(this, "Failed to delete file", Toast.LENGTH_SHORT).show();
                }
            })
            .setNegativeButton("Cancel", null)
            .show();
    }

    @Override
    protected void onResume() {
        super.onResume();
        IntentFilter filter = new IntentFilter();
        filter.addAction(RecorderService.ACTION_STATUS_UPDATE);
        registerReceiver(mStatusReceiver, filter);

        updateStereoCardUI();
        updateMicCardUI();
        refreshStorageTargets();

        if (RecorderService.sIsRecording) {
            updateRecordingUI(true, RecorderService.sIsPaused, null);
        } else {
            updateRecordingUI(false, false, null);
        }
    }

    @Override
    protected void onPause() {
        super.onPause();
        if (mIsCountingDown) {
            cancelCountdown();
        }
        try {
            unregisterReceiver(mStatusReceiver);
        } catch (Exception ignored) {}
    }

    @Override
    protected void onDestroy() {
        super.onDestroy();
        if (mBtHelper != null) {
            mBtHelper.close();
            mBtHelper = null;
        }
    }
}
