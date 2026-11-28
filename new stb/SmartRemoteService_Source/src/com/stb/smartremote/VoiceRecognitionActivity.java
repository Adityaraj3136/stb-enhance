package com.stb.smartremote;

import android.app.Activity;
import android.content.ClipData;
import android.content.ClipboardManager;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Paint;
import android.graphics.drawable.GradientDrawable;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.speech.RecognitionListener;
import android.speech.RecognizerIntent;
import android.speech.SpeechRecognizer;
import android.util.Log;
import android.view.Gravity;
import android.view.KeyEvent;
import android.view.View;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.util.Xml;
import org.xmlpull.v1.XmlPullParser;
import android.content.pm.ApplicationInfo;
import android.content.pm.PackageManager;
import android.content.pm.ResolveInfo;
import java.io.File;
import java.io.FileOutputStream;
import android.util.Base64;
import java.io.FileInputStream;
import java.io.StringReader;
import java.util.ArrayList;
import java.util.List;

public class VoiceRecognitionActivity extends Activity {
    private static final String TAG = "VoiceActivity";
    private static final String JIO_PKG = "com.android.app.jio.voiceassist";
    private static final String JIO_SERVICE = "com.android.app.jio.voiceassist.voice.VoiceService.VoiceServiceWrapper";

    private static volatile VoiceRecognitionActivity activeInstance;

    public static boolean isCurrentlyActive() {
        VoiceRecognitionActivity act = activeInstance;
        return act != null && !act.isFinished;
    }

    public static void stopCurrentListening() {
        final VoiceRecognitionActivity act = activeInstance;
        if (act != null && !act.isFinished && act.speechRecognizer != null) {
            act.runOnUiThread(new Runnable() {
                @Override
                public void run() {
                    try {
                        if (act.statusText != null) {
                            act.statusText.setText("Processing voice...");
                            act.statusText.setTextColor(Color.parseColor("#60A5FA"));
                        }
                        if (act.speechRecognizer != null) {
                            act.speechRecognizer.stopListening();
                        }
                    } catch (Throwable ignored) {}
                }
            });
        }
    }

    private SpeechRecognizer speechRecognizer;
    private FrameLayout root;
    private TextView title;
    private TextView statusText;
    private EqualizerView equalizerView;
    private TextView resultText;
    private Handler handler;
    private boolean isFinished = false;
    private boolean typeIntoInput = false;
    private boolean isAssistantMode = false;
    private String callingPackage = null;
    private String targetApp = null;
    private String startScreen = null;

    private static final String INPUT_HELPER_DEX_BASE64 = "ZGV4CjAzNQAeelNCrN9rRvpR7iGu/TRbHB5dudw+ltGsCAAAcAAAAHhWNBIAAAAAAAAAAOgHAAAuAAAAcAAAABUAAAAoAQAACQAAAHwBAAAEAAAA6AEAAAwAAAAIAgAAAQAAAGgCAAAkBgAAiAIAAFYEAABeBAAAYQQAAHMEAAB2BAAAegQAAH8EAACmBAAAwAQAANsEAAD0BAAAFwUAADMFAABKBQAAXQUAAHQFAACJBQAAnQUAALEFAADFBQAA3AUAAPgFAAALBgAAEQYAABQGAAAZBgAAIgYAACYGAAA6BgAATwYAAGQGAABxBgAAfAYAAIAGAACGBgAAmAYAAKMGAACxBgAAuQYAAL8GAADEBgAA1QYAAN4GAADsBgAA8wYAAPwGAAABAAAAAwAAAAYAAAAHAAAACAAAAAkAAAAKAAAACwAAAAwAAAANAAAADgAAAA8AAAAQAAAAEQAAABIAAAATAAAAFAAAABcAAAAbAAAAHAAAAB0AAAADAAAAAQAAAAAAAAAEAAAACwAAABgEAAAFAAAADAAAACAEAAAFAAAAEAAAACgEAAAXAAAAEQAAAAAAAAAYAAAAEQAAADAEAAAZAAAAEQAAADgEAAAaAAAAEQAAAEgEAAAaAAAAEQAAAFAEAAAGAAIAIAAAAAYAEAAkAAAACwAJABYAAAAOAAgAJwAAAAMAAAAqAAAABQAGAAAAAAAGAAQAAAAAAAYABAAhAAAABgAFACMAAAAGAAgAJgAAAAgABwApAAAACQADAB8AAAALAAEALAAAAAwABAAAAAAADwAEACgAAAAQAAIAJQAAAAYAAAABAAAADAAAAAAAAAACAAAAyAcAAKIHAAAAAAAAAQABAAEAAADvAwAABAAAAHAQCQAAAA4ABAAAAAMAAADzAwAAMQAAAGIAAAA5AC4AHAACABoBHgASAiMjEgBuMAcAEAMMABIBIyMTAG4wCwAQAwwAHwACAGkAAAAcAAIAEiEjERIAHAMEAE0DAQISEmIDAgBNAwECGgIiAG4wBwAgAQwAaQABAA4AAAAPAAIACQAAAP4DAAA5AAAAcQAAAAAACwkiCwUAEgUSBwewBJEEkwHWAeh2CQEAAAAiDAUAEhUHwHYJAQAAAGINAQBiDgAAEiAjARMAEgJxEAgAAgAMA00LAQISFE0DAQRuMAsA7QFiDQEAYg4AACMAEwBNDAACTQMABG4wCwDtAA4AAAACAAEAAgABAAsEAAAdAAAAcQADAAAAEwEdABMAADBxIAQAAQATAUMAEgBxIAQAAQBiAQMAGgAVAG4gBgABACgFDQFuEAoAAQAOAAAAAAAAABcAAQABABgIAA4ADQAOSwEWDwEWEAAUAgAADkvDeAEUD9IAHQEADj14aXobHj0AAAEAAAAAAAAAAgAAAAwAEwACAAAADQASAAIAAAAAAAAABgAAAAEAAQAAAAAAAAAAAAEAAAANAAAAAQAAABQABjxpbml0PgABSQAQSW5wdXRIZWxwZXIuamF2YQABSgACTEkAA0xMTAAlTGFuZHJvaWQvaGFyZHdhcmUvaW5wdXQvSW5wdXRNYW5hZ2VyOwAYTGFuZHJvaWQvb3MvU3lzdGVtQ2xvY2s7ABlMYW5kcm9pZC92aWV3L0lucHV0RXZlbnQ7ABdMYW5kcm9pZC92aWV3L0tleUV2ZW50OwAhTGNvbS9zdGIvc21hcnRyZW1vdGUvSW5wdXRIZWxwZXI7ABpMZGFsdmlrL2Fubm90YXRpb24vVGhyb3dzOwAVTGphdmEvaW8vUHJpbnRTdHJlYW07ABFMamF2YS9sYW5nL0NsYXNzOwAVTGphdmEvbGFuZy9FeGNlcHRpb247ABNMamF2YS9sYW5nL0ludGVnZXI7ABJMamF2YS9sYW5nL09iamVjdDsAEkxqYXZhL2xhbmcvU3RyaW5nOwASTGphdmEvbGFuZy9TeXN0ZW07ABVMamF2YS9sYW5nL1Rocm93YWJsZTsAGkxqYXZhL2xhbmcvcmVmbGVjdC9NZXRob2Q7ABFTRUxFQ1RfQUxMX0RFTF9PSwAEVFlQRQABVgADVklJAAdWSkpJSUlJAAJWTAASW0xqYXZhL2xhbmcvQ2xhc3M7ABNbTGphdmEvbGFuZy9PYmplY3Q7ABNbTGphdmEvbGFuZy9TdHJpbmc7AAtnZXRJbnN0YW5jZQAJZ2V0TWV0aG9kAAJpbQAEaW5pdAAQaW5qZWN0SW5wdXRFdmVudAAJaW5qZWN0S2V5AAxpbmplY3RNZXRob2QABmludm9rZQAEbWFpbgADb3V0AA9wcmludFN0YWNrVHJhY2UAB3ByaW50bG4ADHVwdGltZU1pbGxpcwAFdmFsdWUAB3ZhbHVlT2YAmwF+fkQ4eyJiYWNrZW5kIjoiZGV4IiwiY29tcGlsYXRpb24tbW9kZSI6ImRlYnVnIiwiaGFzLWNoZWNrc3VtcyI6ZmFsc2UsIm1pbi1hcGkiOjEsInNoYS0xIjoiZmFjZWRmNDFiYmQyOGI1NjNkMWU5ZTA5YzVmNzJkN2M1Y2E1OThkNSIsInZlcnNpb24iOiI4LjIuMi1kZXYifQACBwErHAEYCgIABAAACgEKAoGABIgFAQqgBQEKlAYBCZgHAAAAAAEAAACaBwAAvAcAAAAAAAACAAAAAAAAAAMAAADABwAABAAAAMAHAAAQAAAAAAAAAAEAAAAAAAAAAQAAAC4AAABwAAAAAgAAABUAAAAoAQAAAwAAAAkAAAB8AQAABAAAAAQAAADoAQAABQAAAAwAAAAIAgAABgAAAAEAAABoAgAAASAAAAQAAACIAgAAAyAAAAQAAADvAwAAARAAAAcAAAAYBAAAAiAAAC4AAABWBAAABCAAAAEAAACaBwAAACAAAAEAAACiBwAAAxAAAAIAAAC8BwAABiAAAAEAAADIBwAAABAAAAEAAADoBwAA";
    private volatile String lastRecognizedQuery = null;
    private volatile boolean isEndOfSpeech = false;

    private final Runnable fastTriggerRunnable = new Runnable() {
        @Override
        public void run() {
            if (isFinished) return;
            if (lastRecognizedQuery != null && !lastRecognizedQuery.trim().isEmpty()) {
                Log.i(TAG, "Fast-triggering search immediately upon speech completion (bypassing Jio NLU delay): " + lastRecognizedQuery);
                ArrayList<String> matches = new ArrayList<>();
                matches.add(lastRecognizedQuery);
                try {
                    if (speechRecognizer != null) {
                        speechRecognizer.cancel();
                    }
                } catch (Throwable ignored) {}
                dispatchResults(matches, null);
            }
        }
    };

    private static void ensureInputHelperDex() {
        try {
            File f = new File("/data/local/tmp/input_helper.dex");
            if (f.exists() && f.length() > 1000) {
                return;
            }
            byte[] bytes = Base64.decode(INPUT_HELPER_DEX_BASE64, Base64.DEFAULT);
            if (!f.exists() || f.length() != bytes.length) {
                FileOutputStream fos = new FileOutputStream(f);
                fos.write(bytes);
                fos.flush();
                fos.close();
                f.setReadable(true, false);
                f.setWritable(true, false);
                f.setExecutable(true, false);
                Log.i(TAG, "Deployed /data/local/tmp/input_helper.dex (" + bytes.length + " bytes)");
            }
        } catch (Throwable t) {
            Log.w(TAG, "Failed ensuring /data/local/tmp/input_helper.dex", t);
        }
    }

    private String extractQueryFromBundle(Bundle b) {
        if (b == null) return null;
        try {
            ArrayList<String> list = b.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION);
            if (list != null && !list.isEmpty() && list.get(0) != null && !list.get(0).isEmpty()) {
                return list.get(0);
            }
            String[] arr = b.getStringArray(SpeechRecognizer.RESULTS_RECOGNITION);
            if (arr != null && arr.length > 0 && arr[0] != null && !arr[0].isEmpty()) {
                return arr[0];
            }
            String[] msgArr = b.getStringArray("msg");
            if (msgArr != null && msgArr.length > 0 && msgArr[0] != null && !msgArr[0].isEmpty()) {
                return msgArr[0];
            }
            String msgStr = b.getString("msg");
            if (msgStr != null && !msgStr.trim().isEmpty()) {
                return msgStr.trim();
            }
            for (String key : b.keySet()) {
                Object val = b.get(key);
                if (val instanceof ArrayList) {
                    ArrayList<?> al = (ArrayList<?>) val;
                    if (!al.isEmpty() && al.get(0) instanceof String) {
                        return (String) al.get(0);
                    }
                } else if (val instanceof String[]) {
                    String[] sa = (String[]) val;
                    if (sa.length > 0 && sa[0] != null) return sa[0];
                } else if (val instanceof String) {
                    String s = (String) val;
                    if (!s.isEmpty()) return s;
                }
            }
        } catch (Throwable ignored) {}
        return null;
    }


    public static class EqualizerView extends View {
        private final Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final float[] currentHeights = new float[]{0.3f, 0.5f, 0.8f, 0.5f, 0.3f};
        private final float[] targetHeights = new float[]{0.3f, 0.5f, 0.8f, 0.5f, 0.3f};
        private int animPhase = 0;
        private boolean isSpeechActive = false;

        public EqualizerView(Context context) {
            super(context);
            paint.setStyle(Paint.Style.FILL);
            paint.setColor(Color.parseColor("#38BDF8"));
        }

        public void stepAnimation() {
            animPhase = (animPhase + 1) % 24;
            if (!isSpeechActive) {
                // Smooth sinusoidal wave when waiting for speech
                double rad = animPhase * (Math.PI / 12.0);
                targetHeights[0] = (float) (0.25 + 0.20 * Math.abs(Math.sin(rad)));
                targetHeights[1] = (float) (0.35 + 0.35 * Math.abs(Math.sin(rad + 0.5)));
                targetHeights[2] = (float) (0.45 + 0.45 * Math.abs(Math.sin(rad + 1.0)));
                targetHeights[3] = (float) (0.35 + 0.35 * Math.abs(Math.sin(rad + 1.5)));
                targetHeights[4] = (float) (0.25 + 0.20 * Math.abs(Math.sin(rad + 2.0)));
            }
            invalidate();
        }

        public void updateRms(float rmsDb) {
            isSpeechActive = true;
            paint.setColor(Color.parseColor("#60A5FA"));
            // Scale audio level 0..10 dB to bar heights
            float scale = Math.max(0.2f, Math.min(1.0f, (rmsDb + 2.0f) / 10.0f));
            targetHeights[0] = Math.max(0.2f, scale * 0.60f);
            targetHeights[1] = Math.max(0.3f, scale * 0.85f);
            targetHeights[2] = Math.max(0.4f, scale * 1.00f);
            targetHeights[3] = Math.max(0.3f, scale * 0.85f);
            targetHeights[4] = Math.max(0.2f, scale * 0.60f);
            invalidate();
        }

        public void setSpeechDetected(boolean detected) {
            this.isSpeechActive = detected;
            if (detected) {
                paint.setColor(Color.parseColor("#60A5FA"));
            } else {
                paint.setColor(Color.parseColor("#38BDF8"));
            }
            invalidate();
        }

        public void settle() {
            isSpeechActive = false;
            for (int i = 0; i < 5; i++) {
                targetHeights[i] = 0.2f;
            }
            invalidate();
        }

        @Override
        protected void onDraw(Canvas canvas) {
            super.onDraw(canvas);
            int w = getWidth();
            int h = getHeight();
            if (w <= 0 || h <= 0) return;

            int barCount = 5;
            float density = getResources().getDisplayMetrics().density;
            float barWidth = 6f * density;
            float barSpacing = 8f * density;
            float totalWidth = (barCount * barWidth) + ((barCount - 1) * barSpacing);
            float startX = (w - totalWidth) / 2f;
            float cornerRadius = barWidth / 2f;

            for (int i = 0; i < barCount; i++) {
                currentHeights[i] += (targetHeights[i] - currentHeights[i]) * 0.35f;
                float barHeight = Math.max(cornerRadius * 2, currentHeights[i] * h * 0.85f);
                float left = startX + i * (barWidth + barSpacing);
                float top = (h - barHeight) / 2f;
                float right = left + barWidth;
                float bottom = top + barHeight;

                canvas.drawRoundRect(left, top, right, bottom, cornerRadius, cornerRadius, paint);
            }
        }
    }

    private final Runnable waveAnimationRunnable = new Runnable() {
        @Override
        public void run() {
            if (isFinished || equalizerView == null) return;
            equalizerView.stepAnimation();
            handler.postDelayed(this, 60);
        }
    };

    private final Runnable watchdogTimeoutRunnable = new Runnable() {
        @Override
        public void run() {
            if (!isFinished) {
                Log.w(TAG, "Voice capture watchdog timeout reached (9s) -> dismissing gracefully");
                showActionFeedback("Voice recognition timed out. Try speaking closer to remote.", "Timeout");
                dismissAfterDelay(1600);
            }
        }
    };

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        activeInstance = this;
        handler = new Handler(Looper.getMainLooper());
        Intent startingIntent = getIntent();
        callingPackage = getCallingPackage();
        if (startingIntent != null) {
            typeIntoInput = startingIntent.getBooleanExtra("type_into_input", false);
            isAssistantMode = startingIntent.getBooleanExtra("is_assistant_mode", false);
            targetApp = startingIntent.getStringExtra("target_app");
            startScreen = startingIntent.getStringExtra("castle_start_screen");
            if (startScreen == null) {
                startScreen = startingIntent.getStringExtra("smarttube_start_screen");
            }
        }
        if (callingPackage != null && !callingPackage.equals(getPackageName())) {
            typeIntoInput = false;
            isAssistantMode = false;
            Log.i(TAG, "VoiceRecognitionActivity invoked by callingPackage=" + callingPackage + " via startActivityForResult -> typeIntoInput forced to false");
        }
        if (isAssistantMode) {
            targetApp = null;
            typeIntoInput = false;
        }

        Log.i(TAG, "VoiceRecognitionActivity launched by callingPackage=" + getCallingPackage() + ", typeIntoInput=" + typeIntoInput + ", targetApp=" + targetApp + ", isAssistantMode=" + isAssistantMode);

        final String testQuery = (startingIntent != null) ? startingIntent.getStringExtra("test_query") : null;
        if (testQuery != null && !testQuery.isEmpty()) {
            handler.postDelayed(new Runnable() {
                @Override
                public void run() {
                    ArrayList<String> testList = new ArrayList<>();
                    testList.add(testQuery);
                    dispatchResults(testList, null);
                }
            }, 100);
        }

        // Fullscreen semi-transparent dim overlay
        root = new FrameLayout(this);
        root.setBackgroundColor(Color.parseColor("#AA000000"));

        // Modern TV dialog card
        LinearLayout dialog = new LinearLayout(this);
        dialog.setOrientation(LinearLayout.VERTICAL);
        dialog.setGravity(Gravity.CENTER);
        int pad = dp(24);
        dialog.setPadding(pad, pad, pad, pad);

        GradientDrawable bg = new GradientDrawable();
        bg.setColor(Color.parseColor("#F0131B2E"));
        bg.setCornerRadius(dp(16));
        bg.setStroke(dp(2), Color.parseColor("#3B82F6"));
        dialog.setBackground(bg);

        title = new TextView(this);
        if (isAssistantMode) {
            title.setText("Smart Voice Assistant");
        } else if ("com.fenyx.jtv".equals(callingPackage)) {
            title.setText("Searching JTV");
        } else {
            title.setText("Listening from Remote Mic...");
        }
        title.setTextSize(22);
        title.setTextColor(Color.WHITE);
        title.setGravity(Gravity.CENTER);
        dialog.addView(title);

        statusText = new TextView(this);
        statusText.setText("Connecting remote mic...");
        statusText.setTextSize(17);
        statusText.setTextColor(Color.parseColor("#FBBF24")); // Amber
        statusText.setGravity(Gravity.CENTER);
        statusText.setPadding(0, dp(10), 0, dp(2));
        dialog.addView(statusText);

        TextView hintText = new TextView(this);
        hintText.setText("Speak in Hindi or English • Press OK or Mic when done");
        hintText.setTextSize(13);
        hintText.setTextColor(Color.parseColor("#94A3B8"));
        hintText.setGravity(Gravity.CENTER);
        hintText.setPadding(0, dp(2), 0, dp(4));
        dialog.addView(hintText);

        equalizerView = new EqualizerView(this);
        LinearLayout.LayoutParams eqLp = new LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT, dp(32)
        );
        eqLp.topMargin = dp(6);
        eqLp.bottomMargin = dp(6);
        dialog.addView(equalizerView, eqLp);

        resultText = new TextView(this);
        resultText.setText("");
        resultText.setTextSize(18);
        resultText.setTextColor(Color.parseColor("#60A5FA"));
        resultText.setGravity(Gravity.CENTER);
        dialog.addView(resultText);

        FrameLayout.LayoutParams dialogLp = new FrameLayout.LayoutParams(dp(500), FrameLayout.LayoutParams.WRAP_CONTENT);
        dialogLp.gravity = Gravity.CENTER;
        root.addView(dialog, dialogLp);

        setContentView(root);

        // Immediate visual wave animation so user has instant responsive feedback
        handler.post(waveAnimationRunnable);

        startVoiceCapture();
    }

    private void startVoiceCapture() {
        try {
            ComponentName jioComp = new ComponentName(JIO_PKG, JIO_SERVICE);
            speechRecognizer = SpeechRecognizer.createSpeechRecognizer(this, jioComp);
            if (speechRecognizer == null) {
                Log.w(TAG, "SpeechRecognizer for jioComp was null, falling back to default recognizer");
                speechRecognizer = SpeechRecognizer.createSpeechRecognizer(this);
            }
            speechRecognizer.setRecognitionListener(new RecognitionListener() {
                @Override
                public void onReadyForSpeech(Bundle params) {
                    Log.d(TAG, "Jio: onReadyForSpeech");
                    statusText.setText("Listening... Speak now!");
                    statusText.setTextColor(Color.parseColor("#10B981")); // Emerald Green
                }

                @Override
                public void onBeginningOfSpeech() {
                    Log.d(TAG, "Jio: onBeginningOfSpeech");
                    statusText.setText("Hearing your voice...");
                    statusText.setTextColor(Color.parseColor("#38BDF8")); // Sky Blue
                    if (equalizerView != null) {
                        equalizerView.setSpeechDetected(true);
                    }
                }

                @Override
                public void onRmsChanged(float rmsdB) {
                    if (equalizerView != null && rmsdB > 2.0f) {
                        equalizerView.updateRms(rmsdB);
                    }
                }

                @Override
                public void onBufferReceived(byte[] buffer) {}

                @Override
                public void onEndOfSpeech() {
                    Log.d(TAG, "Jio: onEndOfSpeech");
                    isEndOfSpeech = true;
                    handler.removeCallbacks(waveAnimationRunnable);
                    handler.removeCallbacks(watchdogTimeoutRunnable);
                    if (equalizerView != null) {
                        equalizerView.settle();
                    }
                    if (lastRecognizedQuery != null && !lastRecognizedQuery.trim().isEmpty()) {
                        statusText.setText("Recognized!");
                        handler.removeCallbacks(fastTriggerRunnable);
                        handler.postDelayed(fastTriggerRunnable, 80);
                    } else {
                        statusText.setText("Processing speech...");
                        handler.postDelayed(fastTriggerRunnable, 400);
                    }
                }

                @Override
                public void onError(int error) {
                    Log.w(TAG, "Jio: onError " + error);
                    if (isFinished) return;
                    handler.removeCallbacks(waveAnimationRunnable);
                    handler.removeCallbacks(watchdogTimeoutRunnable);
                    if (equalizerView != null) {
                        equalizerView.setVisibility(View.GONE);
                    }
                    if (error == SpeechRecognizer.ERROR_RECOGNIZER_BUSY || error == 8) {
                        Log.i(TAG, "Recognition service busy (error 8 - host app is already listening) -> dismissing silently without error UI");
                        exitWithCancel();
                        return;
                    }
                    if (error == SpeechRecognizer.ERROR_SPEECH_TIMEOUT || error == SpeechRecognizer.ERROR_NO_MATCH || error == 6 || error == 7) {
                        statusText.setText("No speech recognized. Speak closer to remote mic.");
                        statusText.setTextColor(Color.parseColor("#F87171"));
                    } else {
                        statusText.setText("Voice recognition error (" + error + ")");
                    }
                    handler.postDelayed(new Runnable() {
                        @Override
                        public void run() {
                            exitWithCancel();
                        }
                    }, 1200);
                }

                @Override
                public void onResults(Bundle results) {
                    if (isFinished) return;
                    handler.removeCallbacks(fastTriggerRunnable);
                    handler.removeCallbacks(waveAnimationRunnable);
                    handler.removeCallbacks(watchdogTimeoutRunnable);
                    if (equalizerView != null) {
                        equalizerView.setVisibility(View.GONE);
                    }
                    ArrayList<String> matches = results != null ? results.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION) : null;
                    if ((matches == null || matches.isEmpty()) && lastRecognizedQuery != null) {
                        matches = new ArrayList<>();
                        matches.add(lastRecognizedQuery);
                    }
                    dispatchResults(matches, results);
                }

                @Override
                public void onPartialResults(Bundle partialResults) {
                    if (partialResults != null) {
                        String query = extractQueryFromBundle(partialResults);
                        if (query != null && !query.trim().isEmpty()) {
                            lastRecognizedQuery = query.trim();
                            resultText.setText("\"" + lastRecognizedQuery + "\"");
                            Log.d(TAG, "Jio: onPartialResults -> " + lastRecognizedQuery);
                            if (isEndOfSpeech) {
                                handler.removeCallbacks(fastTriggerRunnable);
                                handler.post(fastTriggerRunnable);
                            }
                        }
                    }
                }

                @Override
                public void onEvent(int eventType, Bundle params) {}
            });

            Intent intent = new Intent();
            if (getIntent() != null) {
                intent.fillIn(getIntent(), 0);
            }
            // Inject reverse-engineered bypass & initialization payload:
            intent.putExtra("isGB", true);
            intent.putExtra("calling_package", "com.jio.media.ondemand");
            intent.putExtra("callingApp", "com.jio.media.ondemand");
            intent.putExtra("farField", "false");
            intent.putExtra("raw_data", false);
            if (!intent.hasExtra(RecognizerIntent.EXTRA_LANGUAGE)) {
                intent.putExtra(RecognizerIntent.EXTRA_LANGUAGE, "en-IN");
            }

            // Low-latency silence detection: end speech capture swiftly when user stops speaking
            intent.putExtra(RecognizerIntent.EXTRA_SPEECH_INPUT_COMPLETE_SILENCE_LENGTH_MILLIS, 450L);
            intent.putExtra(RecognizerIntent.EXTRA_SPEECH_INPUT_POSSIBLY_COMPLETE_SILENCE_LENGTH_MILLIS, 450L);
            intent.putExtra(RecognizerIntent.EXTRA_SPEECH_INPUT_MINIMUM_LENGTH_MILLIS, 600L);
            intent.putExtra("complete_silence_length_millis", 450L);
            intent.putExtra("possibly_complete_silence_length_millis", 450L);

            Log.i(TAG, "Starting Jio SpeechRecognizer listening from Activity...");
            speechRecognizer.startListening(intent);
            handler.postDelayed(watchdogTimeoutRunnable, 9000);

        } catch (Throwable t) {
            Log.e(TAG, "Failed creating speech recognizer in Activity", t);
            exitWithCancel();
        }
    }

    private String sanitizeForInputText(String text) {
        if (text == null) return "";
        StringBuilder sb = new StringBuilder();
        for (char c : text.toCharArray()) {
            if (Character.isWhitespace(c)) {
                sb.append("%s");
            } else if (c == '&' || c == '|' || c == ';' || c == '$' || c == '`' || c == '<' || c == '>' || c == '\\' || c == '"' || c == '\'') {
                // skip shell metacharacters
            } else {
                sb.append(c);
            }
        }
        return sb.toString();
    }

    private void exitWithCancel() {
        if (!isFinished) {
            isFinished = true;
            handler.removeCallbacks(waveAnimationRunnable);
            handler.removeCallbacks(watchdogTimeoutRunnable);
            setResult(RESULT_CANCELED);
            finish();
            overridePendingTransition(0, 0);
        }
    }

    private int dp(int val) {
        return (int) (val * getResources().getDisplayMetrics().density + 0.5f);
    }

    @Override
    public boolean onKeyDown(int keyCode, KeyEvent event) {
        if (keyCode == KeyEvent.KEYCODE_BACK) {
            exitWithCancel();
            return true;
        }
        if (keyCode == KeyEvent.KEYCODE_DPAD_CENTER || keyCode == KeyEvent.KEYCODE_ENTER || keyCode == KeyEvent.KEYCODE_VOICE_ASSIST) {
            if (!isFinished && !isEndOfSpeech) {
                Log.i(TAG, "User finished speech early (keyCode=" + keyCode + ") -> stopping listener immediately");
                statusText.setText("Processing voice...");
                statusText.setTextColor(Color.parseColor("#60A5FA"));
                if (speechRecognizer != null) {
                    try {
                        speechRecognizer.stopListening();
                    } catch (Throwable ignored) {}
                }
                return true;
            }
        }
        return super.onKeyDown(keyCode, event);
    }

    @Override
    protected void onNewIntent(Intent intent) {
        super.onNewIntent(intent);
        setIntent(intent);
        if (intent != null) {
            boolean newType = intent.getBooleanExtra("type_into_input", false);
            if (newType) typeIntoInput = true;
            String newApp = intent.getStringExtra("target_app");
            if (newApp != null && !newApp.isEmpty()) targetApp = newApp;
            String newScreen = intent.getStringExtra("castle_start_screen");
            if (newScreen == null) {
                newScreen = intent.getStringExtra("smarttube_start_screen");
            }
            if (newScreen != null && !newScreen.isEmpty()) startScreen = newScreen;
            Log.i(TAG, "VoiceRecognitionActivity onNewIntent: typeIntoInput=" + typeIntoInput + ", targetApp=" + targetApp);
        }
    }

    private int findBestCastleSuggestionY(String xml, String query) {
        int defaultY = 191;
        try {
            String xmlContent = xml;
            if (xmlContent == null || !xmlContent.contains("search_key")) {
                File f = new File("/data/local/tmp/sugg.xml");
                if (f.exists()) {
                    FileInputStream fis = new FileInputStream(f);
                    byte[] b = new byte[(int) f.length()];
                    fis.read(b);
                    fis.close();
                    xmlContent = new String(b, "UTF-8");
                }
            }

            if (xmlContent == null || !xmlContent.contains("search_key")) {
                Log.w(TAG, "No search_key suggestions found in UI dump, returning default Y=" + defaultY);
                return defaultY;
            }

            int xmlStart = xmlContent.indexOf("<?xml");
            if (xmlStart < 0) xmlStart = xmlContent.indexOf("<hierarchy");
            if (xmlStart >= 0) {
                xmlContent = xmlContent.substring(xmlStart);
            }

            String cleanQ = cleanText(query);
            String[] qWords = cleanQ.split("\\s+");

            XmlPullParser parser = Xml.newPullParser();
            parser.setInput(new StringReader(xmlContent));

            int eventType = parser.getEventType();
            double bestScore = -99999.0;
            String bestText = null;
            int bestY = defaultY;

            while (eventType != XmlPullParser.END_DOCUMENT) {
                if (eventType == XmlPullParser.START_TAG && "node".equals(parser.getName())) {
                    String resId = parser.getAttributeValue(null, "resource-id");
                    if ("com.gxnet.castle.indiatv:id/search_key".equals(resId)) {
                        String text = parser.getAttributeValue(null, "text");
                        String bounds = parser.getAttributeValue(null, "bounds");
                        if (text != null && !text.isEmpty() && bounds != null) {
                            int cy = parseCenterY(bounds, defaultY);
                            String cleanT = cleanText(text);

                            double score;
                            if (cleanT.equals(cleanQ)) {
                                score = 10000.0;
                            } else {
                                int dist = calcLevenshtein(cleanQ, cleanT);
                                int maxLen = Math.max(cleanQ.length(), cleanT.length());
                                if (maxLen < 1) maxLen = 1;
                                double sim = 1.0 - ((double) dist / maxLen);

                                double prefixBonus = (cleanT.startsWith(cleanQ) || cleanQ.startsWith(cleanT)) ? 0.25 : 0.0;

                                String[] tWords = cleanT.split("\\s+");
                                double wordPenalty = Math.abs(qWords.length - tWords.length) * 0.20;

                                score = (sim + prefixBonus - wordPenalty) * 1000.0;
                            }

                            Log.d(TAG, "Castle suggestion candidate: \"" + text + "\" score=" + score + " cy=" + cy);
                            if (score > bestScore) {
                                bestScore = score;
                                bestText = text;
                                bestY = cy;
                            }
                        }
                    }
                }
                eventType = parser.next();
            }

            Log.i(TAG, "Castle TV best matched suggestion for \"" + query + "\" -> \"" + bestText + "\" (score " + bestScore + ") at Y=" + bestY);
            return bestY;
        } catch (Throwable t) {
            Log.w(TAG, "Failed finding best Castle suggestion", t);
            return defaultY;
        }
    }

    private String toTitleCase(String text) {
        if (text == null || text.isEmpty()) return "";
        StringBuilder sb = new StringBuilder();
        boolean nextCapital = true;
        for (char c : text.toCharArray()) {
            if (Character.isWhitespace(c)) {
                sb.append(c);
                nextCapital = true;
            } else if (nextCapital) {
                sb.append(Character.toUpperCase(c));
                nextCapital = false;
            } else {
                sb.append(Character.toLowerCase(c));
            }
        }
        return sb.toString();
    }

    private String cleanText(String s) {
        if (s == null) return "";
        return s.toLowerCase().replaceAll("[^a-z0-9 ]", "").trim();
    }

    private int parseCenterY(String bounds, int fallback) {
        try {
            int firstComma = bounds.indexOf(',');
            int firstClose = bounds.indexOf(']');
            int secondComma = bounds.indexOf(',', firstClose);
            int secondClose = bounds.indexOf(']', secondComma);
            if (firstComma > 0 && firstClose > firstComma && secondComma > firstClose && secondClose > secondComma) {
                int y1 = Integer.parseInt(bounds.substring(firstComma + 1, firstClose).trim());
                int y2 = Integer.parseInt(bounds.substring(secondComma + 1, secondClose).trim());
                return (y1 + y2) / 2;
            }
        } catch (Throwable ignored) {}
        return fallback;
    }

    private int calcLevenshtein(String s1, String s2) {
        int[] prev = new int[s2.length() + 1];
        for (int j = 0; j <= s2.length(); j++) prev[j] = j;
        for (int i = 0; i < s1.length(); i++) {
            int[] curr = new int[s2.length() + 1];
            curr[0] = i + 1;
            char c1 = s1.charAt(i);
            for (int j = 0; j < s2.length(); j++) {
                char c2 = s2.charAt(j);
                int cost = (c1 == c2) ? 0 : 1;
                curr[j + 1] = Math.min(Math.min(curr[j] + 1, prev[j + 1] + 1), prev[j] + cost);
            }
            prev = curr;
        }
        return prev[s2.length()];
    }

    private void showActionFeedback(final String status, final String titleText) {
        handler.post(new Runnable() {
            @Override
            public void run() {
                if (title != null && titleText != null) title.setText(titleText);
                if (statusText != null && status != null) statusText.setText(status);
                if (equalizerView != null) equalizerView.setVisibility(View.GONE);
            }
        });
    }

    private void runShell(final String cmd) {
        new Thread(new Runnable() {
            @Override
            public void run() {
                try {
                    LocalAdb.execute(cmd);
                } catch (Throwable t) {
                    Log.w(TAG, "Failed running shell cmd: " + cmd, t);
                }
            }
        }).start();
    }

    private void dismissAfterDelay(long delayMs) {
        isFinished = true;
        handler.removeCallbacks(waveAnimationRunnable);
        handler.removeCallbacks(watchdogTimeoutRunnable);
        handler.postDelayed(new Runnable() {
            @Override
            public void run() {
                finish();
                overridePendingTransition(0, 0);
            }
        }, delayMs);
    }

    private boolean isPackageInstalled(String pkg) {
        try {
            getPackageManager().getPackageInfo(pkg, 0);
            return true;
        } catch (Throwable t) {
            return false;
        }
    }

    private void launchContentSearch(final String query) {
        if (query == null || query.trim().isEmpty()) {
            showActionFeedback("No search query provided", "Search Error");
            dismissAfterDelay(1500);
            return;
        }

        // 1. SmartTube (Primary leanback TV YouTube player)
        if (isPackageInstalled("org.smarttube.stable")) {
            showActionFeedback("Searching SmartTube for \"" + query + "\"...", "SmartTube");
            new Thread(new Runnable() {
                @Override
                public void run() {
                    try {
                        String urlEncoded = java.net.URLEncoder.encode(query, "UTF-8");
                        LocalAdb.execute("am start -a android.intent.action.VIEW -d 'https://www.youtube.com/results?search_query=" + urlEncoded + "' -p org.smarttube.stable");
                    } catch (Throwable t) {
                        Log.w(TAG, "Failed launching SmartTube search", t);
                    }
                }
            }).start();
            dismissAfterDelay(1200);
            return;
        }

        // 2. Official YouTube for Android TV
        if (isPackageInstalled("com.google.android.youtube.tv")) {
            showActionFeedback("Searching YouTube TV for \"" + query + "\"...", "YouTube");
            new Thread(new Runnable() {
                @Override
                public void run() {
                    try {
                        String esc = sanitizeForInputText(query);
                        LocalAdb.execute("am start -a android.intent.action.VIEW -d 'https://www.youtube.com/results?search_query=" + esc + "' -p com.google.android.youtube.tv");
                    } catch (Throwable t) {
                        Log.w(TAG, "Failed launching YouTube TV", t);
                    }
                }
            }).start();
            dismissAfterDelay(1200);
            return;
        }

        // 3. Official YouTube (standard)
        if (isPackageInstalled("com.google.android.youtube")) {
            showActionFeedback("Searching YouTube for \"" + query + "\"...", "YouTube");
            new Thread(new Runnable() {
                @Override
                public void run() {
                    try {
                        String esc = sanitizeForInputText(query);
                        LocalAdb.execute("am start -a android.intent.action.VIEW -d 'https://www.youtube.com/results?search_query=" + esc + "' -p com.google.android.youtube");
                    } catch (Throwable t) {
                        Log.w(TAG, "Failed launching YouTube", t);
                    }
                }
            }).start();
            dismissAfterDelay(1200);
            return;
        }

        // 4. Spotify TV
        if (isPackageInstalled("com.spotify.tv.android")) {
            showActionFeedback("Searching Spotify for \"" + query + "\"...", "Spotify");
            new Thread(new Runnable() {
                @Override
                public void run() {
                    try {
                        String esc = sanitizeForInputText(query);
                        LocalAdb.execute("am start -a android.media.action.MEDIA_PLAY_FROM_SEARCH -e query '" + esc + "' -p com.spotify.tv.android");
                    } catch (Throwable t) {
                        Log.w(TAG, "Failed launching Spotify TV", t);
                    }
                }
            }).start();
            dismissAfterDelay(1200);
            return;
        }

        // 5. JioSaavn / JioBeats
        if (isPackageInstalled("com.jio.media.jiobeats")) {
            showActionFeedback("Opening JioSaavn for \"" + query + "\"...", "JioSaavn");
            new Thread(new Runnable() {
                @Override
                public void run() {
                    try {
                        LocalAdb.execute("am start -n com.jio.media.jiobeats/.screen.SplashScreenActivity");
                    } catch (Throwable t) {
                        Log.w(TAG, "Failed launching JioBeats", t);
                    }
                }
            }).start();
            dismissAfterDelay(1200);
            return;
        }

        // 6. JioMusic
        if (isPackageInstalled("com.jio.mymusic.app")) {
            showActionFeedback("Opening JioMusic for \"" + query + "\"...", "JioMusic");
            new Thread(new Runnable() {
                @Override
                public void run() {
                    try {
                        LocalAdb.execute("am start -n com.jio.mymusic.app/com.jio.mymusic.ui.WelcomeActivity");
                    } catch (Throwable t) {
                        Log.w(TAG, "Failed launching JioMusic", t);
                    }
                }
            }).start();
            dismissAfterDelay(1200);
            return;
        }

        // No media player available: show clean feedback and dismiss
        showActionFeedback("No player installed (SmartTube, YouTube, Spotify, or JioSaavn not found)", "Player Not Available");
        dismissAfterDelay(2500);
    }

    public static class AppTarget {
        public final String packageName;
        public final String activityName;
        public final String label;

        public AppTarget(String packageName, String activityName, String label) {
            this.packageName = packageName;
            this.activityName = activityName;
            this.label = label;
        }
    }

    private void launchAppFeedback(final AppTarget app) {
        if (app == null) return;
        showActionFeedback("Opening " + app.label + "...", app.label);
        new Thread(new Runnable() {
            @Override
            public void run() {
                try {
                    if (app.activityName != null && !app.activityName.isEmpty()) {
                        String comp = app.activityName.startsWith(".") ? (app.packageName + app.activityName) : app.activityName;
                        if (!comp.contains("/")) comp = app.packageName + "/" + comp;
                        LocalAdb.execute("am start -n " + comp);
                    } else {
                        LocalAdb.execute("am start -a android.intent.action.MAIN -c android.intent.category.LEANBACK_LAUNCHER -p " + app.packageName + " || am start -a android.intent.action.MAIN -c android.intent.category.LAUNCHER -p " + app.packageName);
                    }
                } catch (Throwable t) {
                    Log.w(TAG, "Failed launching app " + app.packageName, t);
                }
            }
        }).start();
        dismissAfterDelay(750);
    }

    private AppTarget findInstalledApp(String rawQuery) {
        if (rawQuery == null || rawQuery.trim().isEmpty()) return null;
        String q = rawQuery.trim().toLowerCase();

        // Strip polite and action prefixes (English + Hindi):
        if (q.startsWith("please ")) q = q.substring(7).trim();
        if (q.startsWith("can you ")) q = q.substring(8).trim();
        if (q.startsWith("could you ")) q = q.substring(10).trim();
        if (q.startsWith("zara ")) q = q.substring(5).trim();
        if (q.startsWith("kripya ")) q = q.substring(7).trim();

        // Leading action verbs:
        String[] leadingVerbs = {
            "open ", "launch ", "start ", "show ", "go to ", "switch to ", "run ",
            "kholo ", "chalao ", "lagao ", "dikhao ", "chalu karo ", "shuru karo ", "play "
        };
        for (String pfx : leadingVerbs) {
            if (q.startsWith(pfx)) {
                q = q.substring(pfx.length()).trim();
                break;
            }
        }

        // Trailing action verbs (Hindi & Hinglish & Vosk phonetics):
        String[] trailingVerbs = {
            " application", " app",
            " chalao", " kholo", " lagao", " dikhao", " chalu karo", " shuru karo",
            " on karo", " open karo", " start karo", " chala do", " khol do",
            // Vosk phonetic interpretations of Hindi verbs:
            " shall all", " to go", " call low", " follow", " hello", " let go", " allowed", " below"
        };
        boolean strippedTrailing = true;
        while (strippedTrailing) {
            strippedTrailing = false;
            for (String sfx : trailingVerbs) {
                if (q.endsWith(sfx)) {
                    q = q.substring(0, q.length() - sfx.length()).trim();
                    strippedTrailing = true;
                    break;
                }
            }
        }

        // Strip noise words:
        if (q.startsWith("the ")) q = q.substring(4).trim();

        String cleanQ = q.replaceAll("[^a-z0-9]", "");
        if (cleanQ.isEmpty()) return null;

        // 1. HARDCODED ALIASES & FAST-PATH SHORTCUTS:
        if (cleanQ.equals("spacedesk") || cleanQ.equals("spacedeskbeta") || cleanQ.contains("spacedesk")) {
            return new AppTarget("ph.spacedesk.beta", "ph.spacedesk.httpwww.spacedesk.SAActivityConnect", "Spacedesk");
        }
        if (cleanQ.equals("screenrecord") || cleanQ.equals("screenrecorder") || cleanQ.equals("recorder") ||
            cleanQ.equals("stbrecorder") || cleanQ.equals("stbscreenrecorder")) {
            return new AppTarget("com.stb.screenrecorder", "com.stb.screenrecorder.MainActivity", "Screen Recorder");
        }
        if (cleanQ.equals("anexplorer") || cleanQ.equals("filemanager") || cleanQ.equals("files") ||
            cleanQ.equals("fileexplorer") || cleanQ.equals("myfiles") || cleanQ.equals("explorer")) {
            return new AppTarget("dev.dworks.apps.anexplorer.pro", "dev.dworks.apps.anexplorer.DocumentsActivity", "AnExplorer Pro");
        }
        if (cleanQ.equals("rustdesk") || cleanQ.equals("remotedesktop") || cleanQ.equals("hbb")) {
            return new AppTarget("com.carriez.flutter_hbb", "com.carriez.flutter_hbb.MainActivity", "RustDesk");
        }
        if (cleanQ.equals("shizuku") || cleanQ.equals("shevery")) {
            return new AppTarget("com.hamondev.shevery", "moe.shizuku.manager.MainActivity", "Shizuku");
        }
        if (cleanQ.equals("sendfilestotv") || cleanQ.equals("sendfiles") || cleanQ.equals("sftv") || cleanQ.equals("filestotv")) {
            return new AppTarget("com.yablio.sendfilestotv", "com.yablio.sendfilestotv.ui.MainActivity", "Send Files To TV");
        }
        if (cleanQ.equals("gallery") || cleanQ.equals("photos") || cleanQ.equals("fossify") || cleanQ.equals("fossifygallery") || cleanQ.equals("photo")) {
            return new AppTarget("org.fossify.gallery", "org.fossify.gallery.activities.SplashActivity.Green", "Fossify Gallery");
        }
        if (cleanQ.equals("vlc") || cleanQ.equals("vlcplayer") || cleanQ.equals("videoplayer")) {
            return new AppTarget("org.videolan.vlc", "org.videolan.vlc.StartActivity", "VLC");
        }
        if (cleanQ.equals("youtube") || cleanQ.equals("smarttube") || cleanQ.equals("smarttubetv")) {
            return new AppTarget("org.smarttube.stable", "com.liskovsoft.smartyoutubetv2.tv.ui.main.SplashActivity", "SmartTube");
        }
        if (cleanQ.equals("netflix") || cleanQ.equals("castle") || cleanQ.equals("castletv") || cleanQ.equals("movie") || cleanQ.equals("movies")) {
            return new AppTarget("com.gxnet.castle.indiatv", "com.xunbai.daqiantvpro.ui.splash.SplashActivity", "Castle TV");
        }
        if (cleanQ.equals("hotstar") || cleanQ.equals("disney") || cleanQ.equals("disneyplus") || cleanQ.equals("disneyhotstar") || cleanQ.equals("jiohotstar")) {
            return new AppTarget("in.startv.hotstar", "com.hotstar.MainActivity", "Disney+ Hotstar");
        }
        if (cleanQ.equals("livetv") || cleanQ.equals("fenyx") || cleanQ.equals("jtv") || cleanQ.equals("fenyxjtv") || cleanQ.equals("tv")) {
            return new AppTarget("com.fenyx.jtv", "com.fenyx.jtv.MainActivity", "Live TV (Fenyx JTV)");
        }
        if (cleanQ.equals("jiotv") || cleanQ.equals("jiotvplus") || cleanQ.equals("guide") || cleanQ.equals("tvplus")) {
            return new AppTarget("com.jio.media.jiotvplus", "com.jio.media.stb.ondemand.patchwall.views.MainActivity", "JioTV+");
        }
        if (cleanQ.equals("sonyliv") || cleanQ.equals("sony")) {
            return new AppTarget("com.jiotv.sonyliv", null, "SonyLIV");
        }
        if (cleanQ.equals("zee5") || cleanQ.equals("zee")) {
            return new AppTarget("com.zee5.aosp", null, "Zee5");
        }
        if (cleanQ.equals("jiosetting") || cleanQ.equals("jiosettings") || cleanQ.equals("profile")) {
            return new AppTarget("com.rjil.jiostbsetting", "com.example.remotelibrary.RemoteMainActivity", "Jio Settings");
        }
        if (cleanQ.equals("setting") || cleanQ.equals("settings") || cleanQ.equals("androidsettings") || cleanQ.equals("tvsettings")) {
            return new AppTarget("com.android.tv.settings", "com.android.tv.settings.MainSettings", "Android TV Settings");
        }
        if (cleanQ.equals("dns") || cleanQ.equals("adguard") || cleanQ.equals("dnstoggle")) {
            return new AppTarget("com.adguard.dnstoggle", "com.adguard.dnstoggle.MainActivity", "Private DNS");
        }
        if (cleanQ.equals("cast") || cleanQ.equals("casttoggle") || cleanQ.equals("screencast")) {
            return new AppTarget("com.stb.casttoggle", "com.stb.casttoggle.MainActivity", "Cast Toggle");
        }
        if (cleanQ.equals("clock") || cleanQ.equals("deskclock") || cleanQ.equals("alarm") || cleanQ.equals("time")) {
            return new AppTarget("com.android.deskclock", "com.android.deskclock.DeskClock", "Clock");
        }
        if (cleanQ.equals("jiobeats") || cleanQ.equals("music") || cleanQ.equals("jiomusic")) {
            return new AppTarget("com.jio.media.jiobeats", "com.jio.media.jiobeats.screen.SplashScreenActivity", "JioBeats");
        }
        if (cleanQ.equals("browser") || cleanQ.equals("chrome") || cleanQ.equals("jiopages") || cleanQ.equals("web") || cleanQ.equals("internet")) {
            return new AppTarget("com.jio.web", "com.google.android.apps.chrome.Main", "JioPages");
        }

        // 2. DYNAMIC INSTALLED PACKAGE RESOLVER:
        try {
            PackageManager pm = getPackageManager();
            List<ResolveInfo> allApps = new ArrayList<>();

            Intent mainIntent = new Intent(Intent.ACTION_MAIN, null);
            mainIntent.addCategory(Intent.CATEGORY_LAUNCHER);
            List<ResolveInfo> lApps = pm.queryIntentActivities(mainIntent, 0);
            if (lApps != null) allApps.addAll(lApps);

            Intent lbIntent = new Intent(Intent.ACTION_MAIN, null);
            lbIntent.addCategory(Intent.CATEGORY_LEANBACK_LAUNCHER);
            List<ResolveInfo> lbApps = pm.queryIntentActivities(lbIntent, 0);
            if (lbApps != null) {
                for (ResolveInfo ri : lbApps) {
                    if (ri.activityInfo != null) {
                        boolean duplicate = false;
                        for (ResolveInfo existing : allApps) {
                            if (existing.activityInfo != null && existing.activityInfo.packageName.equals(ri.activityInfo.packageName)) {
                                duplicate = true;
                                break;
                            }
                        }
                        if (!duplicate) allApps.add(ri);
                    }
                }
            }

            String[] rawTokens = q.split("\\s+");
            List<String> queryTokens = new ArrayList<>();
            for (String rt : rawTokens) {
                String c = rt.replaceAll("[^a-z0-9]", "");
                if (!c.isEmpty()) queryTokens.add(c);
            }

            AppTarget bestTarget = null;
            int bestScore = 0;

            for (ResolveInfo ri : allApps) {
                if (ri.activityInfo == null || ri.activityInfo.packageName == null) continue;
                String pkg = ri.activityInfo.packageName;
                String cls = ri.activityInfo.name;

                CharSequence labelSeq = ri.loadLabel(pm);
                String labelStr = labelSeq != null ? labelSeq.toString() : pkg;

                String cleanLabel = labelStr.toLowerCase()
                    .replaceAll("\\b(beta|pro|tv|for tv|app|player|hd|free|mobile|official)\\b", "")
                    .replaceAll("[^a-z0-9]", "");
                String cleanPkg = pkg.toLowerCase().replaceAll("[^a-z0-9]", "");
                String cleanCls = cls != null ? cls.toLowerCase().replaceAll("[^a-z0-9]", "") : "";

                int score = 0;
                if (cleanQ.equals(cleanLabel)) {
                    score = 1000;
                } else if (cleanLabel.equals(cleanQ)) {
                    score = 950;
                } else if (cleanLabel.startsWith(cleanQ) || cleanQ.startsWith(cleanLabel)) {
                    score = 850;
                } else if (cleanLabel.contains(cleanQ) || cleanQ.contains(cleanLabel)) {
                    score = 750;
                } else if (cleanPkg.contains(cleanQ) || cleanCls.contains(cleanQ)) {
                    score = 650;
                } else {
                    int matched = 0;
                    for (String t : queryTokens) {
                        if (cleanLabel.contains(t) || cleanPkg.contains(t)) {
                            matched++;
                        }
                    }
                    if (matched == queryTokens.size() && !queryTokens.isEmpty()) {
                        score = 550 + matched * 10;
                    } else if (matched > 0) {
                        score = 250 + matched * 20;
                    }
                }

                if (score > bestScore && score >= 400) {
                    bestScore = score;
                    bestTarget = new AppTarget(pkg, cls, labelStr);
                }
            }

            if (bestTarget != null) {
                Log.i(TAG, "Dynamic app matched query \"" + rawQuery + "\" -> " + bestTarget.label + " (" + bestTarget.packageName + ") score=" + bestScore);
                return bestTarget;
            }
        } catch (Throwable t) {
            Log.w(TAG, "Error in dynamic app resolver", t);
        }
        return null;
    }

    private boolean executeVoiceCommand(String rawQuery) {
        if (rawQuery == null || rawQuery.trim().isEmpty()) return false;
        String q = rawQuery.trim().toLowerCase();

        // Strip polite prefixes (English + Hindi):
        if (q.startsWith("please ")) q = q.substring(7).trim();
        if (q.startsWith("can you ")) q = q.substring(8).trim();
        if (q.startsWith("could you ")) q = q.substring(10).trim();
        if (q.startsWith("zara ")) q = q.substring(5).trim();
        if (q.startsWith("kripya ")) q = q.substring(7).trim();

        // 1. MEDIA CONTROLS (English + Hindi + Hinglish)
        // Pause / Stop:
        if (q.equals("pause") || q.equals("stop") || q.startsWith("pause ") || q.startsWith("stop ") ||
            q.equals("pause music") || q.equals("pause video") || q.equals("pause playback") || q.equals("freeze") ||
            q.equals("roko") || q.equals("ruk jao") || q.equals("rok do") || q.equals("band karo") ||
            q.equals("band kar") || q.equals("pause karo") || q.equals("stop karo") || q.equals("rock oh") ||
            q.equals("thahro") || q.contains("band karo") || q.contains("rok do")) {
            showActionFeedback("Pausing playback...", "Media Paused");
            runShell("input keyevent 127 || input keyevent 85");
            dismissAfterDelay(900);
            return true;
        }

        // Play / Resume:
        if (q.equals("play") || q.equals("resume") || q.startsWith("resume ") || q.equals("continue") ||
            q.equals("unpause") || q.equals("play music") || q.equals("play video") || q.equals("start playback") ||
            q.equals("chalu karo") || q.equals("chalao") || q.equals("chalu kar") || q.equals("play karo") ||
            q.equals("shuru karo") || q.equals("start karo") || q.equals("resume karo")) {
            showActionFeedback("Resuming playback...", "Media Playing");
            runShell("input keyevent 126 || input keyevent 85");
            dismissAfterDelay(900);
            return true;
        }

        // Special case: "play <content>" (e.g. "play song", "play Arijit Singh" or "play latest news"):
        if (q.startsWith("play ") && q.length() > 5) {
            String sub = q.substring(5).trim();
            if (!sub.equals("playback")) {
                launchContentSearch(sub);
                return true;
            }
        }

        // Volume Up:
        if (q.contains("volume up") || q.contains("increase volume") || q.contains("sound up") || q.contains("louder") ||
            q.contains("awaaz badhao") || q.contains("awaz badhao") || q.contains("sound badhao") ||
            q.contains("awaaz badha") || q.contains("volume badhao") || q.contains("sound badha") ||
            q.contains("hours but how") || q.contains("awaaz jyada") || q.contains("sound jyada")) {
            showActionFeedback("Increasing volume...", "Volume Up");
            runShell("input keyevent 24 24 24");
            dismissAfterDelay(900);
            return true;
        }

        // Volume Down:
        if (q.contains("volume down") || q.contains("decrease volume") || q.contains("sound down") ||
            q.contains("lower volume") || q.contains("quieter") || q.contains("awaaz kam") ||
            q.contains("awaz kam") || q.contains("sound kam") || q.contains("volume kam") ||
            q.contains("awaaz ghatao") || q.contains("sound low")) {
            showActionFeedback("Decreasing volume...", "Volume Down");
            runShell("input keyevent 25 25 25");
            dismissAfterDelay(900);
            return true;
        }

        // Mute / Unmute:
        if (q.equals("mute") || q.equals("unmute") || q.contains("mute volume") || q.contains("mute audio") ||
            q.contains("mute sound") || q.equals("silence") || q.equals("chup") || q.equals("chup karo") ||
            q.contains("awaaz band") || q.contains("awaz band") || q.contains("sound band")) {
            showActionFeedback("Toggling mute...", "Audio Mute");
            runShell("input keyevent 164");
            dismissAfterDelay(900);
            return true;
        }

        // Next track / song:
        if (q.contains("next") || q.equals("skip") || q.equals("next track") || q.equals("next song") ||
            q.equals("next video") || q.equals("next music") || q.equals("play next") ||
            q.equals("aage karo") || q.equals("aage badhao") || q.equals("agla") || q.equals("agla gana")) {
            showActionFeedback("Playing next...", "Next Track");
            runShell("input keyevent 87");
            dismissAfterDelay(900);
            return true;
        }

        // Previous track / song:
        if (q.contains("previous") || q.equals("prev") || q.equals("previous track") || q.equals("previous song") ||
            q.equals("play previous") || q.equals("replay") || q.equals("previous music") ||
            q.equals("piche karo") || q.equals("peeche karo") || q.equals("pichhla gana")) {
            showActionFeedback("Playing previous...", "Previous Track");
            runShell("input keyevent 88");
            dismissAfterDelay(900);
            return true;
        }

        // 2. SYSTEM NAVIGATION (English + Hindi)
        if (q.equals("home") || q.equals("go home") || q.equals("open home") || q.equals("launcher") ||
            q.equals("main screen") || q.equals("exit to home") || q.equals("monet") ||
            q.equals("ghar jao") || q.equals("home jao") || q.equals("home screen")) {
            showActionFeedback("Going Home...", "Monet Home");
            runShell("am start -n com.klevico.monet/.HomeActivity");
            dismissAfterDelay(700);
            return true;
        }

        if (q.equals("back") || q.equals("go back") || q.equals("wapas") || q.equals("wapas jao") || q.equals("piche jao")) {
            showActionFeedback("Going back...", "Back");
            runShell("input keyevent 4");
            dismissAfterDelay(600);
            return true;
        }

        if (!q.startsWith("open ") && !q.startsWith("launch ") && !q.startsWith("start app ") &&
            (q.equals("record") || q.equals("start recording") || q.equals("stop recording") ||
             q.equals("toggle record") || q.equals("toggle recording") || q.equals("record now") ||
             q.equals("record screen") || q.equals("screen recording") || q.equals("start record") || q.equals("stop record"))) {
            showActionFeedback("Toggling screen recorder...", "Screen Recorder");
            runShell("am startforegroundservice -a com.stb.screenrecorder.TOGGLE_RECORD -n com.stb.screenrecorder/.ScreenRecordService");
            dismissAfterDelay(900);
            return true;
        }

        // 3. LAUNCH APPS (Dynamic, Aliased, Hindi & Hinglish verbs)
        boolean isOpenRequest = q.startsWith("open ") || q.startsWith("launch ") || q.startsWith("start ") ||
                               q.startsWith("run ") || q.startsWith("go to ") || q.startsWith("switch to ") ||
                               q.startsWith("kholo ") || q.startsWith("chalao ") ||
                               q.endsWith(" chalao") || q.endsWith(" kholo") || q.endsWith(" lagao") ||
                               q.endsWith(" app") || q.endsWith(" application");

        AppTarget matchedApp = findInstalledApp(rawQuery);
        if (matchedApp != null) {
            launchAppFeedback(matchedApp);
            return true;
        }

        // If user explicitly asked to open an app, but that app is NOT found/installed on this TV:
        if (isOpenRequest) {
            String requestedAppName = rawQuery.trim();
            for (String pfx : new String[]{"open ", "launch ", "start ", "run ", "go to ", "switch to ", "kholo ", "chalao "}) {
                if (requestedAppName.toLowerCase().startsWith(pfx)) {
                    requestedAppName = requestedAppName.substring(pfx.length()).trim();
                    break;
                }
            }
            String[] trailings = {" application", " app", " chalao", " kholo", " lagao"};
            for (String sfx : trailings) {
                if (requestedAppName.toLowerCase().endsWith(sfx)) {
                    requestedAppName = requestedAppName.substring(0, requestedAppName.length() - sfx.length()).trim();
                    break;
                }
            }
            if (!requestedAppName.isEmpty()) {
                requestedAppName = Character.toUpperCase(requestedAppName.charAt(0)) + requestedAppName.substring(1);
            }
            showActionFeedback("App \"" + requestedAppName + "\" is not installed on this TV", "App Not Available");
            dismissAfterDelay(2200);
            return true;
        }

        // 4. SEARCH INTENTS (English + Hindi): "search <q>", "<q> search karo", "<q> dhundo"
        if (q.startsWith("search ") || q.startsWith("find ") || q.startsWith("look for ") || q.startsWith("dhundo ")) {
            String query = q;
            if (q.startsWith("search ")) query = q.substring(7).trim();
            else if (q.startsWith("find ")) query = q.substring(5).trim();
            else if (q.startsWith("look for ")) query = q.substring(9).trim();
            else if (q.startsWith("dhundo ")) query = q.substring(7).trim();
            launchContentSearch(query);
            return true;
        }
        if (q.endsWith(" search karo") || q.endsWith(" dhundo") || q.endsWith(" dikhao") || q.endsWith(" sunao")) {
            String query = q;
            if (query.endsWith(" search karo")) query = query.substring(0, query.length() - 12).trim();
            else if (query.endsWith(" dhundo")) query = query.substring(0, query.length() - 7).trim();
            else if (query.endsWith(" dikhao")) query = query.substring(0, query.length() - 7).trim();
            else if (query.endsWith(" sunao")) query = query.substring(0, query.length() - 6).trim();
            if (!query.isEmpty()) {
                launchContentSearch(query);
                return true;
            }
        }

        return false;
    }

    @Override
    protected void onDestroy() {
        super.onDestroy();
        if (activeInstance == this) {
            activeInstance = null;
        }
        handler.removeCallbacks(waveAnimationRunnable);
        handler.removeCallbacks(watchdogTimeoutRunnable);
        if (speechRecognizer != null) {
            try {
                speechRecognizer.destroy();
            } catch (Throwable ignored) {}
            speechRecognizer = null;
        }
    }

    private void dispatchResults(final ArrayList<String> matches, final Bundle dataBundle) {
        if (isFinished) return;
        handler.removeCallbacks(fastTriggerRunnable);
        handler.removeCallbacks(waveAnimationRunnable);
        handler.removeCallbacks(watchdogTimeoutRunnable);
        if (equalizerView != null) {
            equalizerView.setVisibility(View.GONE);
        }
        Log.i(TAG, "VoiceRecognitionActivity dispatchResults: " + matches);
        if (matches != null && !matches.isEmpty()) {
                        final String recognized = matches.get(0);
                        resultText.setText("\"" + recognized + "\"");
                        statusText.setText("Done!");

                        // Copy to system clipboard as convenience:
                        try {
                            ClipboardManager cm = (ClipboardManager) getSystemService(Context.CLIPBOARD_SERVICE);
                            if (cm != null) {
                                cm.setPrimaryClip(ClipData.newPlainText("voice", recognized));
                            }
                        } catch (Throwable ignored) {}

                        final Intent data = new Intent();
                        data.putStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS, matches);
                        data.putExtra(RecognizerIntent.EXTRA_CONFIDENCE_SCORES, new float[]{1.0f});

                        if (callingPackage != null && !callingPackage.equals(getPackageName())) {
                            Log.i(TAG, "Delivering speech recognition results to calling app (" + callingPackage + ") via setResult(RESULT_OK) and exiting cleanly");
                            isFinished = true;
                            setResult(RESULT_OK, data);
                            finish();
                            overridePendingTransition(0, 0);
                            return;
                        }

                        // Universal Voice Command Execution (Open apps, Media controls, Volume, System navigation):
                        if (executeVoiceCommand(recognized)) {
                            return;
                        }

                        if (!isAssistantMode && targetApp == null && getIntent() != null) {
                            targetApp = getIntent().getStringExtra("target_app");
                        }
                        if (startScreen == null && getIntent() != null) {
                            startScreen = getIntent().getStringExtra("castle_start_screen");
                            if (startScreen == null) {
                                startScreen = getIntent().getStringExtra("smarttube_start_screen");
                            }
                        }

                        // Strict focus guard: check if Castle TV is the focused/target app
                        boolean isCastle = "castle".equals(targetApp) || 
                                          (startScreen != null && startScreen.contains("com.gxnet.castle.indiatv"));
                        boolean isSmartTube = "smarttube".equals(targetApp) ||
                                              (startScreen != null && startScreen.contains("org.smarttube.stable"));

                        if (isCastle) {
                            title.setText("Searching Castle TV");
                            statusText.setText("Searching for \"" + recognized + "\"...");
                            resultText.setText("");

                            isFinished = true;
                            setResult(RESULT_OK, data);
                            finish();
                            overridePendingTransition(0, 0);

                            final String titleCased = toTitleCase(recognized);
                            final String escaped = sanitizeForInputText(titleCased);

                            new Thread(new Runnable() {
                                @Override
                                public void run() {
                                    try {
                                        // Brief 80ms sleep for WindowManager to restore focus cleanly to Castle
                                        Thread.sleep(80);

                                        if (!escaped.isEmpty()) {
                                            Log.i(TAG, "Castle TV voice search (ultra-fast): typing query: " + escaped + " (original: " + recognized + ")");

                                            // Double-check that SearchActivity is active before typing into search bar
                                            String focus = LocalAdb.execute("dumpsys window | grep mCurrentFocus");
                                            if (focus != null && !focus.contains("SearchActivity")) {
                                                Log.i(TAG, "SearchActivity not focused (" + focus + ") -> activating SearchActivity via double tap (163, 65)");
                                                if (focus.contains("FilmDetailActivity")) {
                                                    LocalAdb.execute("input keyevent 4 && sleep 0.15 && input tap 163 65 && input tap 163 65 && sleep 0.2");
                                                } else {
                                                    String win = LocalAdb.execute("dumpsys window | grep -E 'DIM_BEHIND|com.gxnet.castle'");
                                                    if (win != null && win.contains("DIM_BEHIND")) {
                                                        LocalAdb.execute("input keyevent 4 && sleep 0.15 && input tap 163 65 && input tap 163 65 && sleep 0.2");
                                                    } else {
                                                        LocalAdb.execute("input tap 163 65 && input tap 163 65 && sleep 0.2");
                                                    }
                                                }
                                            }

                                            ensureInputHelperDex();
                                            String clearCmd = "export CLASSPATH=/data/local/tmp/input_helper.dex && app_process /data/local/tmp com.stb.smartremote.InputHelper clear";
                                            LocalAdb.execute("input tap 265 80 && " + clearCmd + " && input text " + escaped + " && sleep 0.05 && input tap 265 191 && sleep 0.15 && input keyevent 20 22");
                                        }
                                    } catch (Throwable t) {
                                        Log.w(TAG, "Failed executing Castle TV voice search", t);
                                    }
                                }
                            }).start();
                            return;
                        }

                        if (isSmartTube) {
                            title.setText("Searching SmartTube");
                            statusText.setText("Searching for \"" + recognized + "\"...");
                            resultText.setText("");

                            isFinished = true;
                            setResult(RESULT_OK, data);
                            finish();
                            overridePendingTransition(0, 0);

                            new Thread(new Runnable() {
                                @Override
                                public void run() {
                                    try {
                                        Thread.sleep(80);
                                        Log.i(TAG, "SmartTube voice search: opening search results for query: " + recognized);
                                        String urlEncoded = java.net.URLEncoder.encode(recognized, "UTF-8");
                                        LocalAdb.execute("am start -a android.intent.action.VIEW -d 'https://www.youtube.com/results?search_query=" + urlEncoded + "' -p org.smarttube.stable");
                                    } catch (Throwable t) {
                                        Log.w(TAG, "Failed executing SmartTube voice search", t);
                                    }
                                }
                            }).start();
                            return;
                        }

                        isFinished = true;
                        setResult(RESULT_OK, data);
                        finish();
                        overridePendingTransition(0, 0);

                        new Thread(new Runnable() {
                            @Override
                            public void run() {
                                try {
                                    Thread.sleep(80);

                                    boolean shouldType = typeIntoInput;
                                    String focus = LocalAdb.execute("dumpsys window | grep mCurrentFocus");
                                    boolean isMonetHome = focus == null || focus.contains("com.klevico.monet") || focus.contains("HomeActivity");

                                    if (isAssistantMode || isMonetHome) {
                                        shouldType = false;
                                    } else if (!shouldType && focus != null) {
                                        if (focus.contains("org.smarttube.stable")) {
                                            shouldType = true;
                                        } else {
                                            String ime = LocalAdb.execute("dumpsys input_method | grep -E 'mServedInputConnectionWrapper|mServedView'");
                                            if (ime != null && (ime.contains("ControlledInputConnectionWrapper") || ime.contains("EditText"))) {
                                                shouldType = true;
                                            }
                                        }
                                    }

                                    if (!shouldType) {
                                        if (focus != null && focus.contains("in.startv.hotstar")) {
                                            String escapedHotstar = sanitizeForInputText(recognized);
                                            if (!escapedHotstar.isEmpty()) {
                                                Log.i(TAG, "Hotstar WEB_SEARCH fallback: navigating to Search and typing: " + escapedHotstar);
                                                LocalAdb.execute("am start -a android.intent.action.VIEW -d 'https://www.hotstar.com/in/explore' -n in.startv.hotstar/com.hotstar.MainActivity -f 0x4000000");
                                                for (int i = 0; i < 12; i++) {
                                                    try { Thread.sleep(150); } catch (InterruptedException ignored) {}
                                                    String top = LocalAdb.execute("dumpsys activity top | grep 'app:id/search_bar'");
                                                    if (top != null && top.contains("app:id/search_bar")) {
                                                        break;
                                                    }
                                                }
                                                ensureInputHelperDex();
                                                String clearCmd = "export CLASSPATH=/data/local/tmp/input_helper.dex && app_process /data/local/tmp com.stb.smartremote.InputHelper clear";
                                                LocalAdb.execute("input tap 500 131 && sleep 0.1 && " + clearCmd + " && input text " + escapedHotstar + " && sleep 0.1 && input keyevent 66");
                                                try {
                                                    Thread.sleep(200);
                                                    String imeCheck = LocalAdb.execute("dumpsys input_method | grep mInputShown");
                                                    if (imeCheck != null && imeCheck.contains("mInputShown=true")) {
                                                        LocalAdb.execute("input keyevent 4");
                                                    }
                                                } catch (Throwable ignored) {}
                                            }
                                            return;
                                        }
                                        if (isAssistantMode || isMonetHome) {
                                            Log.i(TAG, "Assistant mode fallback: searching content for: " + recognized);
                                            launchContentSearch(recognized);
                                        }
                                        return;
                                    }

                                    String escaped = sanitizeForInputText(recognized);
                                    if (!escaped.isEmpty()) {
                                        Log.i(TAG, "Injecting transcribed text into active input field: " + escaped);
                                        // Compact clear command: moves cursor to end and sends 20 DEL key events
                                        ensureInputHelperDex();
                                        String clearCmd = "export CLASSPATH=/data/local/tmp/input_helper.dex && app_process /data/local/tmp com.stb.smartremote.InputHelper clear";
                                        if (focus != null && focus.contains("org.smarttube.stable")) {
                                            // SmartTube Leanback search: open search results natively via YouTube VIEW search intent
                                            String urlEncoded = java.net.URLEncoder.encode(recognized, "UTF-8");
                                            LocalAdb.execute("am start -a android.intent.action.VIEW -d 'https://www.youtube.com/results?search_query=" + urlEncoded + "' -p org.smarttube.stable");
                                        } else if (focus != null && focus.contains("com.fenyx.jtv")) {
                                            // In JTV Live TV, the channel list filters dynamically as text is typed into the search bar.
                                            // We clear and type text, but DO NOT send KEYCODE_ENTER (66) because if the on-screen "Speak" button is focused,
                                            // keyevent 66 would click "Speak" and trigger an infinite listening loop!
                                            LocalAdb.execute(clearCmd + " && input text " + escaped);
                                        } else {
                                            // Standard Android TV apps (Hotstar, Play Store, JioTV+, Settings, etc.):
                                            // Clear field, type text, then submit search with KEYCODE_ENTER (66)
                                            LocalAdb.execute(clearCmd + " && input text " + escaped + " && sleep 0.1 && input keyevent 66");
                                        }

                                        // Auto-dismiss soft keyboard (IME) after transcription is typed and submitted
                                        try {
                                            for (int k = 0; k < 4; k++) {
                                                Thread.sleep(100);
                                                String imeCheck = LocalAdb.execute("dumpsys input_method | grep mInputShown");
                                                if (imeCheck != null && imeCheck.contains("mInputShown=true")) {
                                                    Log.i(TAG, "Soft keyboard still showing after voice typing -> auto-dismissing IME");
                                                    LocalAdb.execute("input keyevent 4");
                                                    break;
                                                }
                                            }
                                        } catch (Throwable ignored) {}
                                    }
                                } catch (Throwable t) {
                                    Log.w(TAG, "Failed typing speech into input field", t);
                                }
                            }
                        }).start();
                    } else {
                        exitWithCancel();
                    }
                
    }

}
