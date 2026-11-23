package com.stb.smartremote;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.app.Service;
import android.content.BroadcastReceiver;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.content.pm.PackageManager;
import android.content.pm.ServiceInfo;
import android.database.ContentObserver;
import android.media.AudioAttributes;
import android.media.AudioFocusRequest;
import android.media.AudioManager;
import android.os.Build;
import android.os.Handler;
import android.os.IBinder;
import android.os.Looper;
import android.os.SystemClock;
import android.provider.Settings;
import android.util.Log;
import java.io.BufferedReader;
import java.io.InputStreamReader;

public class RemoteKeyService extends Service {
    private static final String TAG = "SmartRemote";
    private boolean isRunning = false;
    private Thread workerThread;
    private long lastLaunchTime = 0;
    private long lastHomeLaunchTime = 0;
    private long lastCastInterceptTime = 0;
    private long lastVoiceSearchTime = 0;
    private long lastRecordKeyTime = 0;
    private long lastPauseKeyTime = 0;
    private AudioManager audioManager;
    private ContentObserver keyBlockObserver;
    private boolean wasCastEnabledBeforeSleep = false;
    private BroadcastReceiver screenStateReceiver;

    public static volatile String currentForegroundPackage = "";
    public static volatile String currentForegroundComponent = "";
    private Handler mainHandler;
    private volatile boolean isOkHolding = false;
    private final Runnable okLongPressRunnable = new Runnable() {
        @Override
        public void run() {
            isOkHolding = true;
            new Thread(new Runnable() {
                @Override
                public void run() {
                    try {
                        String focusStr = LocalAdb.execute("dumpsys window | grep mCurrentFocus");
                        if (focusStr == null || !focusStr.contains("in.startv.hotstar")) {
                            Log.d(TAG, "OK held outside Hotstar -> preserving normal interaction.");
                            return;
                        }
                        if (isInputFieldActive()) {
                            Log.i(TAG, "Input/Search field is in focus in Hotstar -> Triggering voice search!");
                            handleHotstarVoiceSearch();
                        } else {
                            Log.i(TAG, "OK Key held outside of search in Hotstar -> Preserving normal interaction.");
                        }
                    } catch (Throwable t) {
                        Log.w(TAG, "Error executing hold-to-talk", t);
                    }
                }
            }).start();
        }
    };

    private boolean isInputFieldActive() {
        try {
            String res = LocalAdb.execute("dumpsys input_method | grep -E 'mServedInputConnectionWrapper|mServedView|mInputShown'");
            if (res != null) {
                // 1. If an actual InputConnection is active (any focused EditText / TextInput / SearchView):
                if (res.contains("mServedInputConnectionWrapper=ControlledInputConnectionWrapper") && !res.contains("mServedInputConnectionWrapper=null")) {
                    return true;
                }
                // 2. If the on-screen keyboard is visible:
                if (res.contains("mInputShown=true")) {
                    return true;
                }
                // 3. If a search view / mic view / search orb is focused:
                if (res.contains("SearchEditText") ||
                    res.contains("SearchView") ||
                    res.contains("search_bar") ||
                    res.contains("EditText") ||
                    res.contains("SpeechOrbView") ||
                    res.contains("SearchOrbView") ||
                    res.contains("search_voice") ||
                    res.contains("cl_search") ||
                    res.contains("et_search") ||
                    res.contains("search_button") ||
                    res.contains("btn_search") ||
                    res.contains("action_search")) {
                    return true;
                }
            }
        } catch (Throwable t) {
            Log.w(TAG, "isInputFieldActive error", t);
        }
        return false;
    }

    @Override
    public void onCreate() {
        super.onCreate();
        Log.d(TAG, "RemoteKeyService onCreate v2.26");
        audioManager = (AudioManager) getSystemService(Context.AUDIO_SERVICE);
        mainHandler = new Handler(Looper.getMainLooper());

        // 1. Immediately clear carrier key blocking locks & anchor device name
        unblockJioKeys();

        // 2. Query initial foreground package
        queryInitialForegroundPackage();

        // 3. Register real-time watchdog ContentObserver on jio_key_block
        registerKeyBlockObserver();

        // 4. Register Cast Auto-Privacy Guard on screen off / sleep
        registerScreenStateReceiver();

        // 5. Ensure SmartTube background playback and PiP permissions
        ensureSmartTubePermissions();

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                NotificationChannel channel = new NotificationChannel(
                    "smart_remote",
                    "Smart Remote Service",
                    NotificationManager.IMPORTANCE_LOW
                );
                channel.setDescription("Handles remote button routing, persistent home & audio management");
                NotificationManager nm = getSystemService(NotificationManager.class);
                if (nm != null) {
                    nm.createNotificationChannel(channel);
                }
                Notification notification = new Notification.Builder(this, "smart_remote")
                    .setContentTitle("Smart Remote Service")
                    .setContentText("Active - Remote routing, Home persistence & audio control")
                    .setSmallIcon(android.R.drawable.sym_def_app_icon)
                    .build();

                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    startForeground(1005, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_MICROPHONE);
                } else {
                    startForeground(1005, notification);
                }
            }
        } catch (Throwable t) {
            Log.e(TAG, "Error setting up notification", t);
        }
    }

    private void queryInitialForegroundPackage() {
        new Thread(new Runnable() {
            @Override
            public void run() {
                try {
                    String res = LocalAdb.execute("dumpsys window | grep mCurrentFocus");
                    if (res != null) {
                        int slash = res.indexOf('/');
                        if (slash > 0) {
                            int spaceBefore = res.lastIndexOf(' ', slash);
                            int closeBrace = res.indexOf('}', slash);
                            if (spaceBefore > 0 && closeBrace > slash) {
                                currentForegroundComponent = res.substring(spaceBefore + 1, closeBrace).trim();
                            }
                        }
                        if (res.contains("in.startv.hotstar")) {
                            currentForegroundPackage = "in.startv.hotstar";
                        } else if (res.contains("org.smarttube.stable")) {
                            currentForegroundPackage = "org.smarttube.stable";
                        } else if (res.contains("com.gxnet.castle.indiatv")) {
                            currentForegroundPackage = "com.gxnet.castle.indiatv";
                        } else if (res.contains("com.klevico.monet")) {
                            currentForegroundPackage = "com.klevico.monet";
                        }
                        Log.i(TAG, "Initial foreground package detected: " + currentForegroundPackage + " (" + currentForegroundComponent + ")");
                    }
                } catch (Throwable ignored) {}
            }
        }).start();
    }

    private void ensureSmartTubePermissions() {
        new Thread(new Runnable() {
            @Override
            public void run() {
                try {
                    LocalAdb.execute(
                        "cmd appops set org.smarttube.stable PICTURE_IN_PICTURE allow; " +
                        "cmd appops set org.smarttube.stable SYSTEM_ALERT_WINDOW allow; " +
                        "cmd appops set org.smarttube.stable RUN_IN_BACKGROUND allow; " +
                        "cmd appops set org.smarttube.stable RUN_ANY_IN_BACKGROUND allow; " +
                        "cmd appops set org.smarttube.stable START_FOREGROUND allow; " +
                        "cmd appops set org.smarttube.stable WAKE_LOCK allow; " +
                        "cmd appops set org.smarttube.stable TAKE_AUDIO_FOCUS allow; " +
                        "pm grant org.smarttube.stable android.permission.READ_EXTERNAL_STORAGE; " +
                        "pm grant org.smarttube.stable android.permission.WRITE_EXTERNAL_STORAGE; " +
                        "pm grant org.smarttube.stable android.permission.RECORD_AUDIO; " +
                        "dumpsys deviceidle whitelist +org.smarttube.stable"
                    );
                    Log.i(TAG, "SmartTube background playback and PiP permissions confirmed.");
                } catch (Throwable t) {
                    Log.w(TAG, "Failed ensuring SmartTube permissions", t);
                }
            }
        }).start();
    }

    private void unblockJioKeys() {
        try {
            Settings.Secure.putString(getContentResolver(), "jio_key_block", "");
            Settings.Secure.putString(getContentResolver(), "jio_block_activity", "");
            Settings.Secure.putInt(getContentResolver(), "screensaver_enabled", 0);
            Settings.Secure.putInt(getContentResolver(), "screensaver_activate_on_dock", 0);
            Settings.Secure.putInt(getContentResolver(), "screensaver_activate_on_sleep", 0);
            Settings.Global.putInt(getContentResolver(), "stb_dream_service", 0);
            Settings.System.putInt(getContentResolver(), "screen_off_timeout", 2147483647);
            Settings.Global.putString(getContentResolver(), "device_name", "Jio 4K TV");
            Settings.Secure.putString(getContentResolver(), "voice_recognition_service", "com.stb.smartremote/.VoiceProxyService");
            Settings.Global.putInt(getContentResolver(), "stb_screen_recorder_active", 0);
            Settings.Global.putInt(getContentResolver(), "stb_screen_recorder_paused", 0);
            Log.i(TAG, "unblockJioKeys(): cleared locks, anchored device_name & voice_recognition_service (VoiceProxyService), reset recorder active flags");
        } catch (Throwable t) {
            Log.w(TAG, "unblockJioKeys() failed (requires WRITE_SECURE_SETTINGS)", t);
        }
    }

    private void registerScreenStateReceiver() {
        try {
            IntentFilter filter = new IntentFilter();
            filter.addAction(Intent.ACTION_SCREEN_OFF);
            filter.addAction(Intent.ACTION_SCREEN_ON);
            filter.addAction("android.intent.action.DREAMING_STARTED");
            filter.addAction("android.intent.action.DREAMING_STOPPED");

            screenStateReceiver = new BroadcastReceiver() {
                @Override
                public void onReceive(Context context, Intent intent) {
                    if (intent == null || intent.getAction() == null) return;
                    String action = intent.getAction();

                    if (Intent.ACTION_SCREEN_OFF.equals(action) || "android.intent.action.DREAMING_STARTED".equals(action)) {
                        Log.i(TAG, "Screen OFF / Sleep detected -> Auto-Privacy Guard activating");
                        new Thread(new Runnable() {
                            @Override
                            public void run() {
                                try {
                                    String res = LocalAdb.execute("pm list packages -d | grep com.google.android.apps.mediashell");
                                    boolean isCurrentlyDisabled = res.contains("com.google.android.apps.mediashell");
                                    wasCastEnabledBeforeSleep = !isCurrentlyDisabled;

                                    if (wasCastEnabledBeforeSleep) {
                                        Log.i(TAG, "Cast was ON before sleep. Disabling Cast for sleep privacy...");
                                        LocalAdb.execute("am force-stop com.google.android.apps.mediashell && pm disable-user --user 0 com.google.android.apps.mediashell");
                                        Log.i(TAG, "Cast successfully hidden for sleep.");
                                    }
                                } catch (Throwable t) {
                                    Log.w(TAG, "Failed Auto-Privacy Guard on sleep", t);
                                }
                            }
                        }).start();
                    } else if (Intent.ACTION_SCREEN_ON.equals(action) || "android.intent.action.DREAMING_STOPPED".equals(action)) {
                        Log.i(TAG, "Screen ON / Wake detected");
                        new Thread(new Runnable() {
                            @Override
                            public void run() {
                                try {
                                    unblockJioKeys();
                                    if (wasCastEnabledBeforeSleep) {
                                        Log.i(TAG, "Restoring Cast discovery on wake (user had it ON before sleep)...");
                                        LocalAdb.execute("pm enable com.google.android.apps.mediashell && am startservice com.google.android.apps.mediashell/com.google.android.apps.cast.CastReceiverProxyService");
                                        Log.i(TAG, "Cast discovery successfully restored on wake.");
                                        wasCastEnabledBeforeSleep = false;
                                    }
                                } catch (Throwable t) {
                                    Log.w(TAG, "Failed restoring Cast on wake", t);
                                }
                            }
                        }).start();
                    }
                }
            };
            registerReceiver(screenStateReceiver, filter);
            Log.i(TAG, "ScreenStateReceiver (Auto-Privacy Sleep Guard) registered successfully!");
        } catch (Throwable t) {
            Log.w(TAG, "Failed registering ScreenStateReceiver", t);
        }
    }

    private void registerKeyBlockObserver() {
        try {
            keyBlockObserver = new ContentObserver(new Handler(Looper.getMainLooper())) {
                @Override
                public void onChange(boolean selfChange) {
                    try {
                        String blocked = Settings.Secure.getString(getContentResolver(), "jio_key_block");
                        if (blocked != null && !blocked.isEmpty()) {
                            Log.i(TAG, "Carrier set jio_key_block: [" + blocked + "] -> auto-clearing immediately!");
                            Settings.Secure.putString(getContentResolver(), "jio_key_block", "");
                            Settings.Secure.putString(getContentResolver(), "jio_block_activity", "");
                        }
                    } catch (Throwable t) {
                        Log.w(TAG, "Error in keyBlockObserver.onChange", t);
                    }
                }
            };
            getContentResolver().registerContentObserver(
                Settings.Secure.getUriFor("jio_key_block"),
                false,
                keyBlockObserver
            );
            Log.i(TAG, "KeyBlockObserver registered successfully!");
        } catch (Throwable t) {
            Log.w(TAG, "Failed registering KeyBlockObserver", t);
        }
    }

    @Override
    public int onStartCommand(Intent intent, int flags, int startId) {
        Log.d(TAG, "RemoteKeyService onStartCommand v2.26");
        unblockJioKeys();
        if (intent != null && intent.getBooleanExtra("is_boot", false)) {
            scheduleBootHomeEnforcement();
        }
        if (!isRunning) {
            isRunning = true;
            startMonitoring();
        }
        return START_STICKY;
    }

    private void scheduleBootHomeEnforcement() {
        new Thread(new Runnable() {
            @Override
            public void run() {
                Log.i(TAG, "Starting post-boot Monet stabilization sequence...");
                int[] delays = {2000, 3000, 4000};
                for (int delay : delays) {
                    try {
                        Thread.sleep(delay);
                    } catch (InterruptedException ignored) {}
                    unblockJioKeys();
                    launchMonetHome();
                }
                Log.i(TAG, "Post-boot Monet stabilization completed.");
            }
        }).start();
    }

    public synchronized void launchMonetHome() {
        long now = SystemClock.uptimeMillis();
        if (now - lastHomeLaunchTime < 800) {
            Log.d(TAG, "Debounce skip for Home key (" + (now - lastHomeLaunchTime) + "ms)");
            return;
        }
        lastHomeLaunchTime = now;
        currentForegroundPackage = "com.klevico.monet";
        Log.i(TAG, ">>> Enforcing Monet Home Launcher (com.klevico.monet)... <<<");
        try {
            Intent homeIntent = new Intent(Intent.ACTION_MAIN);
            homeIntent.setComponent(new ComponentName("com.klevico.monet", "com.klevico.monet.HomeActivity"));
            homeIntent.addCategory(Intent.CATEGORY_HOME);
            homeIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);

            int piFlags = PendingIntent.FLAG_UPDATE_CURRENT;
            if (Build.VERSION.SDK_INT >= 23) {
                piFlags |= PendingIntent.FLAG_IMMUTABLE;
            }
            PendingIntent pi = PendingIntent.getActivity(this, 0, homeIntent, piFlags);
            try {
                pi.send();
                Log.i(TAG, "Monet Home PendingIntent.send() successful!");
            } catch (Throwable pe) {
                Log.w(TAG, "PendingIntent failed, falling back to startActivity", pe);
                startActivity(homeIntent);
            }
        } catch (Throwable t) {
            Log.e(TAG, "Error launching Monet Home", t);
        }
    }

    private void requestExclusiveAudioFocus() {
        try {
            if (audioManager != null) {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    AudioAttributes attrs = new AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_MEDIA)
                        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                        .build();
                    AudioFocusRequest afr = new AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN)
                        .setAudioAttributes(attrs)
                        .setOnAudioFocusChangeListener(new AudioManager.OnAudioFocusChangeListener() {
                            @Override
                            public void onAudioFocusChange(int focusChange) {
                                Log.d(TAG, "Audio focus changed: " + focusChange);
                            }
                        })
                        .build();
                    int res = audioManager.requestAudioFocus(afr);
                    Log.i(TAG, "requestAudioFocus(AUDIOFOCUS_GAIN) result: " + res);
                } else {
                    audioManager.requestAudioFocus(null, AudioManager.STREAM_MUSIC, AudioManager.AUDIOFOCUS_GAIN);
                }
            }
        } catch (Throwable t) {
            Log.w(TAG, "Failed requesting audio focus", t);
        }
    }

    private synchronized void launchApp(String targetPackage, String fallbackActivity, String appName) {
        long now = SystemClock.uptimeMillis();
        if (now - lastLaunchTime < 1000) {
            Log.d(TAG, "Debounce skip (" + (now - lastLaunchTime) + "ms) for " + appName);
            return;
        }
        lastLaunchTime = now;
        currentForegroundPackage = targetPackage;
        Log.i(TAG, ">>> Launching " + appName + " (" + targetPackage + ")... <<<");

        // 1. Pause background media sessions
        MediaNotificationListener.pauseAllExcept(targetPackage);

        // 2. Request exclusive audio focus to pause background players (SmartTube, JioSaavn)
        requestExclusiveAudioFocus();

        try {
            PackageManager pm = getPackageManager();
            Intent intent = null;
            if (fallbackActivity != null) {
                intent = new Intent(Intent.ACTION_MAIN);
                if (fallbackActivity.startsWith(".")) {
                    intent.setComponent(new ComponentName(targetPackage, targetPackage + fallbackActivity));
                } else {
                    intent.setComponent(new ComponentName(targetPackage, fallbackActivity));
                }
            } else if (pm != null) {
                intent = pm.getLeanbackLaunchIntentForPackage(targetPackage);
                if (intent == null) {
                    intent = pm.getLaunchIntentForPackage(targetPackage);
                }
            }
            if (intent != null) {
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);

                int piFlags = PendingIntent.FLAG_UPDATE_CURRENT;
                if (Build.VERSION.SDK_INT >= 23) {
                    piFlags |= PendingIntent.FLAG_IMMUTABLE;
                }
                PendingIntent pi = PendingIntent.getActivity(this, 0, intent, piFlags);
                try {
                    pi.send();
                    Log.i(TAG, appName + " PendingIntent.send() successful!");
                } catch (Throwable pe) {
                    Log.w(TAG, "PendingIntent failed, falling back to startActivity", pe);
                    startActivity(intent);
                }
            } else {
                Log.w(TAG, "Could not resolve launch intent for: " + targetPackage);
            }
        } catch (Throwable t) {
            Log.e(TAG, "Error launching " + appName, t);
        }
    }

    private synchronized void launchVoiceAssist() {
        long now = SystemClock.uptimeMillis();
        if (now - lastLaunchTime < 1000) {
            Log.d(TAG, "Debounce skip for Voice Assist");
            return;
        }
        lastLaunchTime = now;
        Log.i(TAG, ">>> Launching Voice Assistant... <<<");

        MediaNotificationListener.pauseAllExcept("com.android.app.jio.voiceassist");
        requestExclusiveAudioFocus();

        // 1. Ensure voice_recognition_service points to VoiceProxyService:
        try {
            Settings.Secure.putString(
                getContentResolver(),
                "voice_recognition_service",
                "com.stb.smartremote/.VoiceProxyService"
            );
        } catch (Throwable t) {
            Log.w(TAG, "Failed setting VoiceProxyService", t);
        }

        try {
            Intent intent = new Intent("com.jio.va.LAUNCHER");
            intent.setComponent(new ComponentName(
                "com.android.app.jio.voiceassist",
                "com.android.app.jio.voiceassist.search.modified.ui.MainActivity"
            ));
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);
            startActivity(intent);
            Log.i(TAG, "Voice Assistant launched successfully!");
        } catch (Throwable t) {
            Log.e(TAG, "Failed to launch Voice Assistant by explicit intent", t);
            try {
                Intent fallback = getPackageManager().getLaunchIntentForPackage("com.android.app.jio.voiceassist");
                if (fallback != null) {
                    fallback.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);
                    startActivity(fallback);
                }
            } catch (Throwable t2) {
                Log.e(TAG, "Voice Assistant fallback also failed", t2);
            }
        }
    }

    private synchronized void handleVoiceAssistKey() {
        long now = SystemClock.uptimeMillis();
        if (now - lastVoiceSearchTime < 1500) {
            Log.d(TAG, "Debounce skip for Voice Assist key (" + (now - lastVoiceSearchTime) + "ms)");
            return;
        }

        lastVoiceSearchTime = now;

        new Thread(new Runnable() {
            @Override
            public void run() {
                try {
                    // Fast path: check in-memory tracked foreground package with zero IPC delay
                    String fg = currentForegroundPackage;
                    if (fg != null && fg.contains("VoiceRecognitionActivity")) {
                        Log.d(TAG, "VoiceRecognitionActivity already active, ignoring voice key press.");
                        return;
                    }
                    if (fg != null && fg.contains("in.startv.hotstar")) {
                        Log.i(TAG, "Voice Assistant key pressed inside Hotstar (in-memory fast path) -> routing to Hotstar voice search handler!");
                        handleHotstarVoiceSearch();
                        return;
                    }
                    if (fg != null && fg.contains("com.gxnet.castle.indiatv")) {
                        Log.i(TAG, "Voice Assistant key pressed inside Castle TV (in-memory fast path) -> routing to Castle TV voice search handler!");
                        handleCastleVoiceSearch(null);
                        return;
                    }
                    if (fg != null && fg.contains("org.smarttube.stable")) {
                        Log.i(TAG, "Voice Assistant key pressed inside SmartTube (in-memory fast path) -> routing to SmartTube voice search handler!");
                        handleSmartTubeVoiceSearch(null);
                        return;
                    }

                    String focusStr = LocalAdb.execute("dumpsys window | grep mCurrentFocus");
                    Log.i(TAG, "Voice Assistant key pressed. Current focus: " + focusStr);
                    if (focusStr != null && focusStr.contains("VoiceRecognitionActivity")) {
                        Log.d(TAG, "VoiceRecognitionActivity already focused, ignoring voice key press.");
                        return;
                    }
                    boolean isHotstar = focusStr != null && focusStr.contains("in.startv.hotstar");
                    boolean isCastle = focusStr != null && focusStr.contains("com.gxnet.castle.indiatv");
                    boolean isSmartTube = focusStr != null && focusStr.contains("org.smarttube.stable");

                    if (isHotstar) {
                        Log.i(TAG, "Voice Assistant key pressed inside Hotstar -> routing to Hotstar voice search handler!");
                        handleHotstarVoiceSearch();
                    } else if (isCastle) {
                        Log.i(TAG, "Voice Assistant key pressed inside Castle TV -> routing to Castle TV voice search handler!");
                        handleCastleVoiceSearch(focusStr);
                    } else if (isSmartTube) {
                        Log.i(TAG, "Voice Assistant key pressed inside SmartTube -> routing to SmartTube voice search handler!");
                        handleSmartTubeVoiceSearch(focusStr);
                    } else if (isInputFieldActive()) {
                        Log.i(TAG, "Input/Search field is active in foreground app -> starting in-app voice typing!");
                        startVoiceTypingIntoInput();
                    } else {
                        Log.i(TAG, "Voice Assistant key pressed outside input field -> launching normal Voice Assistant overlay.");
                        launchVoiceAssist();
                    }
                } catch (Throwable t) {
                    Log.w(TAG, "Error in handleVoiceAssistKey", t);
                    launchVoiceAssist();
                }
            }
        }).start();
    }

    private void startVoiceTypingIntoInput() {
        try {
            Log.i(TAG, "Starting VoiceRecognitionActivity for active input typing...");
            Intent intent = new Intent(this, VoiceRecognitionActivity.class);
            intent.putExtra("type_into_input", true);
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);
            startActivity(intent);
        } catch (Throwable t) {
            Log.e(TAG, "Failed starting VoiceRecognitionActivity", t);
            launchVoiceAssist();
        }
    }

    private void handleCastleVoiceSearch(String focusStr) {
        try {
            String currentFocus = focusStr;
            if (currentFocus == null || !currentFocus.contains("/")) {
                currentFocus = LocalAdb.execute("dumpsys window | grep mCurrentFocus");
            }
            Log.i(TAG, "Castle TV voice search -> checking screen state: " + currentFocus);

            // If inside FilmDetailActivity, back out first
            if (currentFocus != null && currentFocus.contains("FilmDetailActivity")) {
                LocalAdb.execute("input keyevent 4");
            }

            // If not in SearchActivity, tap the exact search icon on Castle Home (bounds [70,40][256,90], center 163, 65)
            if (currentFocus == null || !currentFocus.contains("SearchActivity")) {
                Log.i(TAG, "Castle TV outside SearchActivity -> tapping exact search icon (163, 65)");
                LocalAdb.execute("input tap 163 65 && sleep 0.05 && input keyevent 23");
            }

            Intent intent = new Intent(this, VoiceRecognitionActivity.class);
            intent.putExtra("type_into_input", true);
            intent.putExtra("target_app", "castle");
            intent.putExtra("castle_start_screen", currentFocus != null ? currentFocus : "");
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);
            startActivity(intent);
        } catch (Throwable t) {
            Log.w(TAG, "handleCastleVoiceSearch failed, falling back to voice assist", t);
            launchVoiceAssist();
        }
    }

    private void handleSmartTubeVoiceSearch(String focusStr) {
        try {
            String currentFocus = focusStr;
            if (currentFocus == null || !currentFocus.contains("/")) {
                currentFocus = LocalAdb.execute("dumpsys window | grep mCurrentFocus");
            }
            Log.i(TAG, "SmartTube voice search -> checking screen state: " + currentFocus);

            boolean isSearchScreen = currentFocus != null && currentFocus.contains("SearchTagsActivity");

            // Ensure voice_recognition_service points to VoiceProxyService for SmartTube
            Settings.Secure.putString(getContentResolver(), "voice_recognition_service", "com.stb.smartremote/.VoiceProxyService");

            if (!isSearchScreen) {
                Log.i(TAG, "SmartTube outside search screen -> opening SearchLauncherActivity");
                LocalAdb.execute("am start -n org.smarttube.stable/com.liskovsoft.smartyoutubetv2.tv.launchers.SearchLauncherActivity");
                try {
                    Thread.sleep(250);
                } catch (InterruptedException ignored) {}
            } else {
                // If already in SearchTagsActivity, re-launching SearchLauncherActivity brings focus cleanly to the search bar
                LocalAdb.execute("am start -n org.smarttube.stable/com.liskovsoft.smartyoutubetv2.tv.launchers.SearchLauncherActivity");
                try {
                    Thread.sleep(100);
                } catch (InterruptedException ignored) {}
            }

            // Dismiss soft keyboard (SwaraChakra) if visible to avoid screen obstruction
            String imeRes = LocalAdb.execute("dumpsys input_method | grep mInputShown");
            if (imeRes != null && imeRes.contains("mInputShown=true")) {
                LocalAdb.execute("input keyevent 4");
                try {
                    Thread.sleep(50);
                } catch (InterruptedException ignored) {}
            }

            // Move cursor to start (MOVE_HOME), navigate left to lb_search_bar_speech_orb, and click (DPAD_CENTER)
            // This triggers SmartTube's native Speech.startListening() directly into VoiceProxyService!
            LocalAdb.execute("input keyevent 122 && sleep 0.05 && input keyevent 21 && sleep 0.05 && input keyevent 23");
            Log.i(TAG, "SmartTube native 100% keyboard-free voice search triggered successfully!");
        } catch (Throwable t) {
            Log.w(TAG, "handleSmartTubeVoiceSearch failed, falling back to voice assist", t);
            launchVoiceAssist();
        }
    }

    private void handleHotstarVoiceSearch() {
        try {
            Log.i(TAG, "Hotstar voice search -> activating Hotstar in-app speech");

            String res = LocalAdb.execute("dumpsys input_method | grep -E 'mServedView|mInputShown'");
            boolean isSearchActive = res != null && (
                res.contains("search") ||
                res.contains("explore") ||
                res.contains("CustomFocusLayout") ||
                res.contains("poster") ||
                res.contains("tray") ||
                res.contains("vertical") ||
                res.contains("trending") ||
                res.contains("EditText") ||
                res.contains("fake_focus_catcher") ||
                res.contains("hero_img") ||
                res.contains("mInputShown=true")
            );

            if (!isSearchActive) {
                Log.i(TAG, "Hotstar outside search -> navigating to Search view first...");
                LocalAdb.execute("am start -a android.intent.action.VIEW -d 'https://www.hotstar.com/in/explore' -n in.startv.hotstar/com.hotstar.MainActivity -f 0x4000000 && sleep 0.25");
            }

            if (res != null && res.contains("mInputShown=true")) {
                LocalAdb.execute("input keyevent 4 && sleep 0.05 && input tap 214 131 && sleep 0.05 && input keyevent 23");
            } else {
                LocalAdb.execute("input tap 214 131 && sleep 0.05 && input keyevent 23");
            }
        } catch (Throwable t) {
            Log.w(TAG, "handleHotstarVoiceSearch failed, falling back to voice assist", t);
            launchVoiceAssist();
        }
    }

    private String getActiveCastRemoteIp() {
        String ip = parseCastTcpFile("/proc/net/tcp6");
        if (ip == null) {
            ip = parseCastTcpFile("/proc/net/tcp");
        }
        return ip;
    }

    private String parseCastTcpFile(String path) {
        try {
            java.io.BufferedReader br = new java.io.BufferedReader(new java.io.FileReader(path));
            String l;
            br.readLine(); // skip header
            while ((l = br.readLine()) != null) {
                l = l.trim();
                String[] parts = l.split("\\s+");
                if (parts.length >= 8) {
                    String local = parts[1];
                    String remote = parts[2];
                    String state = parts[3];

                    int localColon = local.indexOf(':');
                    int remoteColon = remote.indexOf(':');
                    if (localColon > 0 && remoteColon > 0) {
                        try {
                            int localPort = Integer.parseInt(local.substring(localColon + 1), 16);
                            if ((localPort == 8009 || localPort == 8008 || localPort == 8443) && "01".equals(state)) {
                                String remoteHex = remote.substring(0, remoteColon);
                                if (remoteHex.startsWith("0000000000000000FFFF0000") && remoteHex.length() >= 32) {
                                    String v4 = remoteHex.substring(24);
                                    int b0 = Integer.parseInt(v4.substring(6, 8), 16);
                                    int b1 = Integer.parseInt(v4.substring(4, 6), 16);
                                    int b2 = Integer.parseInt(v4.substring(2, 4), 16);
                                    int b3 = Integer.parseInt(v4.substring(0, 2), 16);
                                    String ip = b0 + "." + b1 + "." + b2 + "." + b3;
                                    if (!ip.startsWith("127.") && !ip.equals("0.0.0.0")) {
                                        br.close();
                                        return ip;
                                    }
                                } else if (remoteHex.length() == 8) {
                                    int b0 = Integer.parseInt(remoteHex.substring(6, 8), 16);
                                    int b1 = Integer.parseInt(remoteHex.substring(4, 6), 16);
                                    int b2 = Integer.parseInt(remoteHex.substring(2, 4), 16);
                                    int b3 = Integer.parseInt(remoteHex.substring(0, 2), 16);
                                    String ip = b0 + "." + b1 + "." + b2 + "." + b3;
                                    if (!ip.startsWith("127.") && !ip.equals("0.0.0.0")) {
                                        br.close();
                                        return ip;
                                    }
                                }
                            }
                        } catch (Throwable ignored) {}
                    }
                }
            }
            br.close();
        } catch (Throwable t) {
            Log.w(TAG, "Cast tcp parse failed: " + path, t);
        }
        return null;
    }

    private void exitCastToHome() {
        new Thread(new Runnable() {
            @Override
            public void run() {
                try {
                    Log.i(TAG, "Terminating Cast receiver and returning to Monet Home...");
                    LocalAdb.execute("am force-stop com.google.android.apps.mediashell && am startservice com.google.android.apps.mediashell/com.google.android.apps.cast.CastReceiverProxyService && am start -n com.klevico.monet/.HomeActivity");
                } catch (Throwable t) {
                    Log.e(TAG, "Error in exitCastToHome", t);
                }
            }
        }).start();
    }

    private synchronized void toggleScreenRecording() {
        long now = SystemClock.uptimeMillis();
        if (now - lastRecordKeyTime < 600) {
            Log.d(TAG, "Debounce skip (" + (now - lastRecordKeyTime) + "ms) for Record key");
            return;
        }
        lastRecordKeyTime = now;
        try {
            boolean isRecActive = false;
            try {
                isRecActive = Settings.Global.getInt(getContentResolver(), "stb_screen_recorder_active", 0) == 1;
            } catch (Throwable ignored) {}

            if (isRecActive) {
                Log.i(TAG, "toggleScreenRecording: recording is ACTIVE -> sending STOP intent to ScreenRecorder");
                try {
                    Settings.Global.putInt(getContentResolver(), "stb_screen_recorder_active", 0);
                } catch (Throwable ignored) {}

                Intent intent = new Intent("com.stb.screenrecorder.STOP");
                intent.setComponent(new ComponentName("com.stb.screenrecorder", "com.stb.screenrecorder.RecorderService"));
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    startForegroundService(intent);
                } else {
                    startService(intent);
                }
            } else {
                Log.i(TAG, "toggleScreenRecording: recording is INACTIVE -> starting recording via ProjectionTrampolineActivity (TOP FGS)");
                try {
                    Settings.Global.putInt(getContentResolver(), "stb_screen_recorder_active", 1);
                } catch (Throwable ignored) {}

                Intent intent = new Intent("com.stb.screenrecorder.START");
                intent.setComponent(new ComponentName("com.stb.screenrecorder", "com.stb.screenrecorder.ProjectionTrampolineActivity"));
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_NO_ANIMATION);
                startActivity(intent);
            }
        } catch (Throwable t) {
            Log.e(TAG, "Failed toggling screen recording", t);
        }
    }

    private synchronized void toggleScreenRecordingPause() {
        long now = SystemClock.uptimeMillis();
        if (now - lastPauseKeyTime < 1000) {
            Log.d(TAG, "Debounce skip (" + (now - lastPauseKeyTime) + "ms) for Pause key");
            return;
        }
        lastPauseKeyTime = now;
        try {
            Log.i(TAG, "toggleScreenRecordingPause: sending PAUSE_TOGGLE intent to ScreenRecorder");
            Intent intent = new Intent("com.stb.screenrecorder.PAUSE_TOGGLE");
            intent.setComponent(new ComponentName("com.stb.screenrecorder", "com.stb.screenrecorder.RecorderService"));
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                startForegroundService(intent);
            } else {
                startService(intent);
            }
        } catch (Throwable t) {
            Log.e(TAG, "Failed toggling recording pause", t);
        }

        // Restore any media session that might have received native pause
        restoreActiveMediaPlayback();
    }

    private long lastAudioModeToggleTime = 0;

    private synchronized void toggleAudioMode() {
        long now = SystemClock.uptimeMillis();
        if (now - lastAudioModeToggleTime < 800) {
            Log.d(TAG, "Debounce skip (" + (now - lastAudioModeToggleTime) + "ms) for Audio Mode toggle");
            return;
        }
        lastAudioModeToggleTime = now;
        try {
            Log.i(TAG, "toggleAudioMode: sending SWITCH_AUDIO_MODE intent to ScreenRecorder");
            Intent intent = new Intent("com.stb.screenrecorder.SWITCH_AUDIO_MODE");
            intent.setComponent(new ComponentName("com.stb.screenrecorder", "com.stb.screenrecorder.RecorderService"));
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                startForegroundService(intent);
            } else {
                startService(intent);
            }
        } catch (Throwable t) {
            Log.e(TAG, "Failed toggling audio mode", t);
        }
    }

    private void restoreActiveMediaPlayback() {
        mainHandler.postDelayed(new Runnable() {
            @Override
            public void run() {
                MediaNotificationListener.resumeActiveSessions();
                new Thread(new Runnable() {
                    @Override
                    public void run() {
                        try {
                            LocalAdb.execute("input keyevent 126");
                        } catch (Throwable ignored) {}
                    }
                }).start();
            }
        }, 80);

        mainHandler.postDelayed(new Runnable() {
            @Override
            public void run() {
                MediaNotificationListener.resumeActiveSessions();
            }
        }, 250);
    }

    private void handleIncomingCastAttempt() {
        long now = SystemClock.uptimeMillis();
        if (now - lastCastInterceptTime < 3000) {
            return;
        }
        lastCastInterceptTime = now;

        new Thread(new Runnable() {
            @Override
            public void run() {
                try {
                    String clientIp = getActiveCastRemoteIp();
                    if (clientIp == null || clientIp.isEmpty()) {
                        clientIp = "Wi-Fi Device";
                    }
                    Log.i(TAG, "Incoming Cast request detected from IP: " + clientIp);

                    // 1. Check if client is in BLOCKED list
                    String blockedStr = Settings.Global.getString(getContentResolver(), "cast_blocked_ips");
                    if (blockedStr != null && !blockedStr.isEmpty()) {
                        String[] blockedList = blockedStr.split(",");
                        for (String b : blockedList) {
                            if (b.trim().equals(clientIp)) {
                                Log.w(TAG, ">>> SILENTLY DROPPING CAST FROM BLOCKED SPAMMER: " + clientIp + " <<<");
                                LocalAdb.execute("am force-stop com.google.android.apps.mediashell && am startservice com.google.android.apps.mediashell/com.google.android.apps.cast.CastReceiverProxyService");
                                return;
                            }
                        }
                    }

                    // 2. Launch Confirmation Dialog Activity IMMEDIATELY (0ms delay, solid opaque)
                    // Note: No session caching bypass. Every cast attempt requires user confirmation.
                    Log.i(TAG, "Launching Cast Confirmation Dialog immediately for " + clientIp);
                    Intent confirmIntent = new Intent();
                    confirmIntent.setComponent(new ComponentName("com.stb.casttoggle", "com.stb.casttoggle.CastConfirmActivity"));
                    confirmIntent.putExtra("client_ip", clientIp);
                    confirmIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP | Intent.FLAG_ACTIVITY_NO_ANIMATION);
                    startActivity(confirmIntent);
                } catch (Throwable t) {
                    Log.e(TAG, "Error in handleIncomingCastAttempt", t);
                }
            }
        }).start();
    }

    private void startMonitoring() {
        workerThread = new Thread(new Runnable() {
            @Override
            public void run() {
                Log.i(TAG, "RemoteKeyService monitor thread started v2.24");
                while (isRunning) {
                    Process process = null;
                    BufferedReader reader = null;
                    try {
                        process = Runtime.getRuntime().exec(new String[]{
                            "logcat", "-b", "main,system", "-v", "time", "-T", "1",
                            "GlobalKeyManager:D", "JioOS_HomeKeyOnPrerollVideo:D", "ActivityTaskManager:I",
                            "com.android.app.jio.voiceassist:I", "SwaraChakra:D", "*:S"
                        });
                        reader = new BufferedReader(new InputStreamReader(process.getInputStream()), 1024);
                        String line;

                        while (isRunning && (line = reader.readLine()) != null) {
                            // Track active foreground application:
                            if (line.contains("ActivityTaskManager") && line.contains("START")) {
                                int cmpIdx = line.indexOf("cmp=");
                                if (cmpIdx > 0) {
                                    int slashIdx = line.indexOf('/', cmpIdx);
                                    if (slashIdx > cmpIdx) {
                                        String pkg = line.substring(cmpIdx + 4, slashIdx).trim();
                                        if (!pkg.equals("com.stb.smartremote") && !pkg.equals("com.android.app.jio.voiceassist")) {
                                            currentForegroundPackage = pkg;
                                            int endIdx = line.indexOf(' ', cmpIdx);
                                            int braceIdx = line.indexOf('}', cmpIdx);
                                            if (endIdx < 0 || (braceIdx > 0 && braceIdx < endIdx)) {
                                                endIdx = braceIdx;
                                            }
                                            if (endIdx < 0) {
                                                endIdx = line.length();
                                            }
                                            currentForegroundComponent = line.substring(cmpIdx + 4, endIdx).trim();
                                            Log.d(TAG, "Tracked top package: " + currentForegroundPackage + " (" + currentForegroundComponent + ")");
                                        }
                                    }
                                }
                            }

                            // 1. Intercept physical HOME key press (JioOS_HomeKeyOnPrerollVideo)
                            if (line.contains("jioBlockHomeKeyOnPrerollVideo")) {
                                Log.d(TAG, "Matched HOME key press: " + line);
                                unblockJioKeys();
                                launchMonetHome();
                                continue;
                            }

                            // 2. Intercept any attempt to launch stock reliance/hotel launcher
                            if (line.contains("com.iwedia.ui.rjio.launcher.reliance") ||
                                line.contains("IntroActivity") ||
                                line.contains("JioPrerollVideoActivity") ||
                                line.contains("com.jio.stb.hotellauncher")) {
                                Log.d(TAG, "Matched stock launcher launch attempt: " + line);
                                unblockJioKeys();
                                launchMonetHome();
                                continue;
                            }

                            // 3. Remote shortcut keys (ACTION_DOWN)
                            if (line.contains("ACTION_DOWN")) {
                                if (line.contains("KEYCODE_TV") || line.contains("scanCode=377")) {
                                    // Physical Live TV button -> Fenyx JioTV-AndroidTV
                                    Log.d(TAG, "Matched KEYCODE_TV (Live TV key): " + line);
                                    launchApp("com.fenyx.jtv", null, "JTV (JioTV-AndroidTV)");
                                } else if ((line.contains("KEYCODE_VOICE_ASSIST") || line.contains("scanCode=217")) && (line.contains("repeatCount=0") || !line.contains("repeatCount="))) {
                                    // Physical Mic / Voice Assistant button on remote
                                    Log.d(TAG, "Matched Voice Assistant key: " + line);
                                    handleVoiceAssistKey();
                                } else if (line.contains("KEYCODE_DPAD_CENTER") || line.contains("scanCode=353")) {
                                    // Physical OK button held down (remote scanCode=353)
                                    if (currentForegroundPackage != null && currentForegroundPackage.contains("hotstar")) {
                                        isOkHolding = false;
                                        mainHandler.removeCallbacks(okLongPressRunnable);
                                        mainHandler.postDelayed(okLongPressRunnable, 350);
                                    }
                                } else if ((line.contains("KEYCODE_BACK") || line.contains("scanCode=158")) && line.contains("scanCode=158")) {
                                    // Physical remote BACK button pressed
                                    if (line.contains("repeatCount=0") || !line.contains("repeatCount=")) {
                                        if (currentForegroundPackage != null && currentForegroundPackage.contains("mediashell")) {
                                            Log.i(TAG, "Physical BACK pressed during Cast / mediashell - returning to Monet Home");
                                            exitCastToHome();
                                        }
                                    }
                                } else if (line.contains("KEYCODE_F10") || line.contains("scanCode=187")) {
                                    // Physical YouTube button -> SmartTube
                                    Log.d(TAG, "Matched F10 (YouTube key): " + line);
                                    launchApp("org.smarttube.stable", null, "SmartTube");
                                } else if (line.contains("KEYCODE_F7") || line.contains("scanCode=185")) {
                                    // Physical Netflix button -> Castle TV
                                    Log.d(TAG, "Matched F7 (Netflix key): " + line);
                                    launchApp("com.gxnet.castle.indiatv", null, "Castle TV");
                                } else if (line.contains("KEYCODE_F8") || line.contains("KEYCODE_F9") || line.contains("scanCode=184") || line.contains("scanCode=186")) {
                                    // Physical Hotstar button (F8/scanCode=184 or F9/scanCode=186) -> Disney+ Hotstar
                                    Log.d(TAG, "Matched Hotstar key: " + line);
                                    launchApp("in.startv.hotstar", null, "Disney+ Hotstar");
                                } else if (line.contains("KEYCODE_F1") || line.contains("KEYCODE_F6")) {
                                    // Physical JioTV+ / Guide button -> JioTV+
                                    Log.d(TAG, "Matched JioTV+ key: " + line);
                                    launchApp("com.jio.media.jiotvplus", null, "JioTV+");
                                } else if (line.contains("KEYCODE_HELP") || line.contains("scanCode=138")) {
                                    // Physical Help button -> Jio STB Settings (com.rjil.jiostbsetting)
                                    Log.d(TAG, "Matched Help key: " + line);
                                    unblockJioKeys();
                                    launchApp("com.rjil.jiostbsetting", "com.rjil.jiostbsetting.MainActivity", "Jio Settings");
                                } else if (line.contains("KEYCODE_INFO") || line.contains("scanCode=66") || line.contains("scanCode=358") || line.contains("KEYCODE_SETTINGS") || line.contains("scanCode=176")) {
                                    // Physical 'i' (Info/Settings) button -> Default Android TV Settings (com.android.tv.settings)
                                    Log.d(TAG, "Matched 'i' (Info/Settings) key: " + line);
                                    unblockJioKeys();
                                    launchApp("com.android.tv.settings", "com.android.tv.settings.MainSettings", "Default Android TV Settings");
                                } else if (line.contains("KEYCODE_F11")) {
                                    // Physical SonyLIV button -> SonyLIV
                                    Log.d(TAG, "Matched F11 (SonyLIV key): " + line);
                                    launchApp("com.jiotv.sonyliv", null, "SonyLIV");
                                } else if (line.contains("KEYCODE_F12")) {
                                    // Physical Zee5 button -> Zee5
                                    Log.d(TAG, "Matched F12 (Zee5 key): " + line);
                                    launchApp("com.zee5.aosp", null, "Zee5");
                                } else if (line.contains("KEYCODE_MEDIA_RECORD") || line.contains("scanCode=167")) {
                                    // Physical Record button on remote (scanCode=167) -> Toggle screen recording
                                    Log.i(TAG, "Matched Record key (MEDIA_RECORD / scanCode=167): " + line);
                                    toggleScreenRecording();
                                } else if (line.contains("KEYCODE_MEDIA_PLAY_PAUSE") || line.contains("KEYCODE_MEDIA_PAUSE") || line.contains("scanCode=164")) {
                                    // Physical Play/Pause button (scanCode=164)
                                    boolean isRecActive = false;
                                    try {
                                        isRecActive = Settings.Global.getInt(getContentResolver(), "stb_screen_recorder_active", 0) == 1;
                                    } catch (Throwable ignored) {}
                                    if (isRecActive) {
                                        Log.i(TAG, "Pause key pressed while recording is ACTIVE -> toggling Pause/Resume on ScreenRecorder");
                                        toggleScreenRecordingPause();
                                    } else {
                                        Log.d(TAG, "Pause key pressed while recording is INACTIVE -> native playback control untouched.");
                                    }
                                } else if (line.contains("KEYCODE_F5") || line.contains("scanCode=63") || line.contains("KEYCODE_PROFILE")) {
                                    // Physical Profile button (scanCode=63 / KEYCODE_F5)
                                    boolean isRecActive = false;
                                    try {
                                        isRecActive = Settings.Global.getInt(getContentResolver(), "stb_screen_recorder_active", 0) == 1;
                                    } catch (Throwable ignored) {}
                                    if (isRecActive) {
                                        Log.i(TAG, "Profile key pressed while recording is ACTIVE -> switching audio mode on ScreenRecorder");
                                        toggleAudioMode();
                                    } else {
                                        Log.d(TAG, "Matched Profile key (F5/scanCode=63) while not recording: " + line);
                                        unblockJioKeys();
                                        launchApp("com.rjil.jiostbsetting", "com.rjil.jiostbsetting.MainActivity", "Jio Settings / Profile");
                                    }
                                }
                            }

                            // 4. Remote shortcut keys (ACTION_UP)
                            if (line.contains("ACTION_UP")) {
                                if (line.contains("KEYCODE_DPAD_CENTER") || line.contains("scanCode=353")) {
                                    mainHandler.removeCallbacks(okLongPressRunnable);
                                    if (isOkHolding) {
                                        Log.i(TAG, "OK Key released after hold-to-talk");
                                        isOkHolding = false;
                                    }
                                }
                            }

                            // 5. Intercept incoming Cast attempt (CastWebContentsActivity or MirroringActivity)
                            if (line.contains("ActivityTaskManager") && line.contains("START") &&
                                (line.contains("CastWebContentsActivity") || line.contains("MirroringActivity"))) {
                                handleIncomingCastAttempt();
                            }
                        }
                    } catch (Throwable t) {
                        Log.e(TAG, "Exception reading logcat", t);
                    } finally {
                        try {
                            if (reader != null) reader.close();
                            if (process != null) process.destroy();
                        } catch (Throwable ignored) {}
                    }
                    if (isRunning) {
                        try {
                            Thread.sleep(1000);
                        } catch (InterruptedException ignored) {}
                    }
                }
                Log.i(TAG, "RemoteKeyService monitor thread stopped");
            }
        });
        workerThread.setName("SmartRemoteMonitorThread");
        workerThread.start();
    }

    @Override
    public void onDestroy() {
        Log.d(TAG, "RemoteKeyService onDestroy");
        isRunning = false;
        if (keyBlockObserver != null) {
            try {
                getContentResolver().unregisterContentObserver(keyBlockObserver);
            } catch (Throwable ignored) {}
        }
        if (screenStateReceiver != null) {
            try {
                unregisterReceiver(screenStateReceiver);
            } catch (Throwable ignored) {}
        }
        if (workerThread != null) {
            workerThread.interrupt();
        }
        super.onDestroy();
    }

    @Override
    public IBinder onBind(Intent intent) {
        return null;
    }
}
