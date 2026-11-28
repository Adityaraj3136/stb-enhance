package com.stb.smartremote;

import android.content.BroadcastReceiver;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.os.Build;
import android.provider.Settings;
import android.util.Log;

public class BootReceiver extends BroadcastReceiver {
    private static final String TAG = "SmartRemote";

    @Override
    public void onReceive(Context context, Intent intent) {
        String action = (intent != null ? intent.getAction() : "null");
        Log.i(TAG, "BootReceiver received action: " + action);

        // 1. Immediately clear carrier key blocking locks, anchor voice proxy, zero accessibility & notification listener
        try {
            Settings.Secure.putString(context.getContentResolver(), "jio_key_block", "");
            Settings.Secure.putString(context.getContentResolver(), "jio_block_activity", "");
            Settings.Secure.putString(context.getContentResolver(), "voice_recognition_service", "com.android.app.jio.voiceassist/com.android.app.jio.voiceassist.voice.VoiceService.VoiceServiceWrapper");
            Settings.Secure.putInt(context.getContentResolver(), "accessibility_enabled", 0);
            Settings.Secure.putString(context.getContentResolver(), "enabled_accessibility_services", "");

            String listeners = Settings.Secure.getString(context.getContentResolver(), "enabled_notification_listeners");
            String myListener = "com.stb.smartremote/com.stb.smartremote.MediaNotificationListener";
            if (listeners == null || !listeners.contains(myListener)) {
                String updated = (listeners == null || listeners.isEmpty()) ? myListener : (listeners + ":" + myListener);
                Settings.Secure.putString(context.getContentResolver(), "enabled_notification_listeners", updated);
            }

            // Immediately enforce fast Wi-Fi scanning & prevent sleep scan throttling
            Settings.Global.putInt(context.getContentResolver(), "wifi_scan_always_enabled", 1);
            Settings.Global.putInt(context.getContentResolver(), "wifi_scan_throttle_enabled", 0);
            Settings.Global.putInt(context.getContentResolver(), "wifi_wakeup_enabled", 1);
            Settings.Global.putInt(context.getContentResolver(), "wifi_on", 1);

            Log.i(TAG, "BootReceiver: cleared locks, anchored VoiceProxyService, notification listener, fast wifi scanning & zero accessibility");
        } catch (Throwable t) {
            Log.w(TAG, "BootReceiver: could not clear jio_key_block directly", t);
        }

        // 2. Launch translucent MainActivity first so Android 11 starts RemoteKeyService from TOP
        // foreground state (ensuring allowWhileInUsePermissionInFgs=true for VoiceProxyService mic access),
        // then immediately forward to Monet Home Launcher.
        try {
            Intent mainIntent = new Intent(context, MainActivity.class);
            mainIntent.putExtra("is_boot", true);
            mainIntent.putExtra("launch_home", true);
            mainIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_NO_ANIMATION);
            context.startActivity(mainIntent);
            Log.i(TAG, "MainActivity launched from BootReceiver to start RemoteKeyService with foreground mic capability");
            return;
        } catch (Throwable t) {
            Log.w(TAG, "BootReceiver: MainActivity launch failed, falling back to direct service + home", t);
        }

        // Fallback: Start foreground RemoteKeyService + Monet Home directly
        Intent serviceIntent = new Intent(context, RemoteKeyService.class);
        serviceIntent.putExtra("is_boot", true);
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(serviceIntent);
            } else {
                context.startService(serviceIntent);
            }
        } catch (Throwable t) {
            Log.e(TAG, "Failed to start RemoteKeyService on boot", t);
        }

        try {
            Intent homeIntent = new Intent(Intent.ACTION_MAIN);
            homeIntent.setComponent(new ComponentName("com.klevico.monet", "com.klevico.monet.HomeActivity"));
            homeIntent.addCategory(Intent.CATEGORY_HOME);
            homeIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);
            context.startActivity(homeIntent);
            Log.i(TAG, "Monet Home launched directly from BootReceiver");
        } catch (Throwable t) {
            Log.e(TAG, "Failed to launch Monet Home from BootReceiver", t);
        }
    }
}
