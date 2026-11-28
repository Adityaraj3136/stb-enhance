package com.stb.smartremote;

import android.app.Activity;
import android.content.ComponentName;
import android.content.Intent;
import android.os.Build;
import android.os.Bundle;
import android.provider.Settings;
import android.util.Log;

public class MainActivity extends Activity {
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        Log.d("SmartRemote", "MainActivity started v2.40");
        try {
            Settings.Secure.putString(getContentResolver(), "jio_key_block", "");
            Settings.Secure.putString(getContentResolver(), "jio_block_activity", "");
            Settings.Secure.putString(getContentResolver(), "voice_recognition_service", "com.android.app.jio.voiceassist/com.android.app.jio.voiceassist.voice.VoiceService.VoiceServiceWrapper");
        } catch (Throwable ignored) {}

        // Start RemoteKeyService while MainActivity is TOP foreground so Android 11 grants
        // allowWhileInUsePermissionInFgs=true (PROCESS_CAPABILITY_FOREGROUND_MICROPHONE)
        Intent serviceIntent = new Intent(this, RemoteKeyService.class);
        if (getIntent() != null && getIntent().getBooleanExtra("is_boot", false)) {
            serviceIntent.putExtra("is_boot", true);
        }
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                startForegroundService(serviceIntent);
            } else {
                startService(serviceIntent);
            }
        } catch (Throwable t) {
            Log.e("SmartRemote", "Failed starting service", t);
        }

        if (getIntent() != null && getIntent().getBooleanExtra("launch_home", false)) {
            try {
                Intent homeIntent = new Intent(Intent.ACTION_MAIN);
                homeIntent.setComponent(new ComponentName("com.klevico.monet", "com.klevico.monet.HomeActivity"));
                homeIntent.addCategory(Intent.CATEGORY_HOME);
                homeIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);
                startActivity(homeIntent);
                Log.i("SmartRemote", "Monet Home launched from MainActivity after foreground service promotion");
            } catch (Throwable t) {
                Log.e("SmartRemote", "Failed launching Monet Home from MainActivity", t);
            }
        }

        finish();
        overridePendingTransition(0, 0);
    }
}
