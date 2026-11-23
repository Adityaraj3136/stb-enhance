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

        // 1. Immediately clear carrier key blocking locks & set voice proxy
        try {
            Settings.Secure.putString(context.getContentResolver(), "jio_key_block", "");
            Settings.Secure.putString(context.getContentResolver(), "jio_block_activity", "");
            Settings.Secure.putString(context.getContentResolver(), "voice_recognition_service", "com.stb.smartremote/.VoiceProxyService");
            Log.i(TAG, "BootReceiver: cleared jio_key_block locks & anchored VoiceProxyService");
        } catch (Throwable t) {
            Log.w(TAG, "BootReceiver: could not clear jio_key_block directly", t);
        }

        // 2. Start foreground RemoteKeyService with is_boot=true flag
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

        // 3. Launch Monet Home Launcher immediately on boot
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
