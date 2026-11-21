package com.stb.screenrecorder;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.media.projection.MediaProjectionManager;
import android.os.Build;
import android.os.Bundle;
import android.util.Log;

public class ProjectionTrampolineActivity extends Activity {
    private static final String TAG = "ProjTrampoline";
    private static final int REQUEST_CODE = 999;
    private boolean mShouldStartRecorder = false;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        Intent incoming = getIntent();
        if (incoming != null && RecorderService.ACTION_START.equals(incoming.getAction())) {
            mShouldStartRecorder = true;
        }

        if (RecorderService.hasProjectionData()) {
            if (mShouldStartRecorder) {
                startRecorderService();
            }
            finish();
            overridePendingTransition(0, 0);
            return;
        }

        try {
            MediaProjectionManager mpm = (MediaProjectionManager) getSystemService(Context.MEDIA_PROJECTION_SERVICE);
            if (mpm != null) {
                Intent intent = mpm.createScreenCaptureIntent();
                startActivityForResult(intent, REQUEST_CODE);
                return;
            }
        } catch (Exception e) {
            Log.e(TAG, "Error starting projection intent", e);
        }
        finish();
        overridePendingTransition(0, 0);
    }

    @Override
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        if (requestCode == REQUEST_CODE && resultCode == RESULT_OK && data != null) {
            RecorderService.setProjectionData(resultCode, data);
            Log.i(TAG, "MediaProjection intent data cached in RecorderService");
            if (mShouldStartRecorder) {
                startRecorderService();
            }
        } else {
            Log.w(TAG, "Projection result not OK: " + resultCode);
        }
        finish();
        overridePendingTransition(0, 0);
    }

    private void startRecorderService() {
        Intent sIntent = new Intent(this, RecorderService.class);
        sIntent.setAction(RecorderService.ACTION_START);
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundService(sIntent);
        } else {
            startService(sIntent);
        }
        Log.i(TAG, "Dispatched startForegroundService for RecorderService while ProjectionTrampolineActivity is TOP");
    }
}
