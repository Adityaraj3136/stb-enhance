package com.stb.smartremote;

import android.app.Activity;
import android.content.Intent;
import android.os.Build;
import android.os.Bundle;
import android.provider.Settings;
import android.util.Log;

public class MainActivity extends Activity {
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        Log.d("SmartRemote", "MainActivity started v2.5");
        try {
            Settings.Secure.putString(getContentResolver(), "jio_key_block", "");
            Settings.Secure.putString(getContentResolver(), "jio_block_activity", "");
            Settings.Secure.putString(getContentResolver(), "voice_recognition_service", "com.android.app.jio.voiceassist/.voice.VoiceService.VoiceServiceWrapper");
        } catch (Throwable ignored) {}

        Intent serviceIntent = new Intent(this, RemoteKeyService.class);
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                startForegroundService(serviceIntent);
            } else {
                startService(serviceIntent);
            }
        } catch (Throwable t) {
            Log.e("SmartRemote", "Failed starting service", t);
        }

        finish();
    }
}
