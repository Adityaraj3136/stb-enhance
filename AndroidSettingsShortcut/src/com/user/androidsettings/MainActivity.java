package com.user.androidsettings;

import android.app.Activity;
import android.content.ComponentName;
import android.content.Intent;
import android.os.Bundle;
import android.provider.Settings;
import android.widget.Toast;

public class MainActivity extends Activity {
    private static final int LAUNCH_FLAGS = Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        if (!tryStart(new Intent()
                .setComponent(new ComponentName("com.android.tv.settings", "com.android.tv.settings.MainSettings"))
                .addFlags(LAUNCH_FLAGS))) {
            if (!tryStart(new Intent(Settings.ACTION_SETTINGS).addFlags(LAUNCH_FLAGS))) {
                Toast.makeText(this, "Android Settings is not available on this device.", Toast.LENGTH_SHORT).show();
            }
        }
        finish();
        overridePendingTransition(0, 0);
    }

    private boolean tryStart(Intent intent) {
        try {
            startActivity(intent);
            return true;
        } catch (Throwable ignored) {
            return false;
        }
    }
}
