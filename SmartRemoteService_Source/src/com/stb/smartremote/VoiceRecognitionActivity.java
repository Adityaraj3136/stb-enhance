package com.stb.smartremote;

import android.app.Activity;
import android.content.ClipData;
import android.content.ClipboardManager;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.graphics.Color;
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
import java.util.ArrayList;

public class VoiceRecognitionActivity extends Activity {
    private static final String TAG = "VoiceActivity";
    private static final String JIO_PKG = "com.android.app.jio.voiceassist";
    private static final String JIO_SERVICE = "com.android.app.jio.voiceassist.voice.VoiceService.VoiceServiceWrapper";

    private SpeechRecognizer speechRecognizer;
    private FrameLayout root;
    private TextView title;
    private TextView statusText;
    private TextView waveText;
    private TextView resultText;
    private Handler handler;
    private boolean isFinished = false;
    private boolean typeIntoInput = false;

    private int waveFrame = 0;
    private final String[] waveFrames = new String[]{
        "  ▂ ▃ ▅ ▃ ▂  ",
        "▂ ▃ ▅ ▇ ▅ ▃ ▂",
        "▃ ▅ ▇ █ ▇ ▅ ▃",
        "▅ ▇ █ ▇ ▅ ▃ ▂",
        "▃ ▅ ▇ ▅ ▃ ▂  ",
        "▂ ▃ ▅ ▃ ▂    "
    };

    private final Runnable waveAnimationRunnable = new Runnable() {
        @Override
        public void run() {
            if (isFinished || waveText == null) return;
            waveFrame = (waveFrame + 1) % waveFrames.length;
            waveText.setText(waveFrames[waveFrame]);
            handler.postDelayed(this, 130);
        }
    };

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        handler = new Handler(Looper.getMainLooper());
        Intent startingIntent = getIntent();
        if (startingIntent != null) {
            typeIntoInput = startingIntent.getBooleanExtra("type_into_input", false);
        }
        Log.i(TAG, "VoiceRecognitionActivity launched by callingPackage=" + getCallingPackage() + ", typeIntoInput=" + typeIntoInput);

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
        title.setText("Listening from Remote Mic...");
        title.setTextSize(22);
        title.setTextColor(Color.WHITE);
        title.setGravity(Gravity.CENTER);
        dialog.addView(title);

        statusText = new TextView(this);
        statusText.setText("Speak now into your remote control");
        statusText.setTextSize(16);
        statusText.setTextColor(Color.parseColor("#94A3B8"));
        statusText.setGravity(Gravity.CENTER);
        statusText.setPadding(0, dp(12), 0, dp(4));
        dialog.addView(statusText);

        waveText = new TextView(this);
        waveText.setText("•   •   •   •   •");
        waveText.setTextSize(20);
        waveText.setTextColor(Color.parseColor("#38BDF8"));
        waveText.setGravity(Gravity.CENTER);
        waveText.setPadding(0, dp(4), 0, dp(8));
        dialog.addView(waveText);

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

        startVoiceCapture();
    }

    private void startVoiceCapture() {
        try {
            ComponentName jioComp = new ComponentName(JIO_PKG, JIO_SERVICE);
            speechRecognizer = SpeechRecognizer.createSpeechRecognizer(this, jioComp);
            speechRecognizer.setRecognitionListener(new RecognitionListener() {
                @Override
                public void onReadyForSpeech(Bundle params) {
                    Log.d(TAG, "Jio: onReadyForSpeech");
                    statusText.setText("Listening... (Speak into remote mic)");
                    handler.removeCallbacks(waveAnimationRunnable);
                    handler.post(waveAnimationRunnable);
                }

                @Override
                public void onBeginningOfSpeech() {
                    Log.d(TAG, "Jio: onBeginningOfSpeech");
                    statusText.setText("Hearing your voice...");
                    if (waveText != null) {
                        waveText.setTextColor(Color.parseColor("#60A5FA"));
                    }
                }

                @Override
                public void onRmsChanged(float rmsdB) {
                    if (waveText != null && rmsdB > 3.0f) {
                        waveText.setTextColor(Color.parseColor("#38BDF8"));
                    }
                }

                @Override
                public void onBufferReceived(byte[] buffer) {}

                @Override
                public void onEndOfSpeech() {
                    Log.d(TAG, "Jio: onEndOfSpeech");
                    statusText.setText("Processing speech...");
                    handler.removeCallbacks(waveAnimationRunnable);
                    if (waveText != null) {
                        waveText.setText("••••••");
                    }
                }

                @Override
                public void onError(int error) {
                    Log.w(TAG, "Jio: onError " + error);
                    if (isFinished) return;
                    handler.removeCallbacks(waveAnimationRunnable);
                    if (waveText != null) {
                        waveText.setVisibility(View.GONE);
                    }
                    statusText.setText("Voice recognition error (" + error + ")");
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
                    handler.removeCallbacks(waveAnimationRunnable);
                    if (waveText != null) {
                        waveText.setVisibility(View.GONE);
                    }
                    ArrayList<String> matches = results != null ? results.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION) : null;
                    Log.i(TAG, "VoiceRecognitionActivity SUCCESS: " + matches);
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

                        final String targetApp = getIntent() != null ? getIntent().getStringExtra("target_app") : null;
                        final String startScreen = getIntent() != null ? getIntent().getStringExtra("castle_start_screen") : null;

                        // Strict focus guard: check if Castle TV is the focused/target app
                        boolean isCastle = "castle".equals(targetApp) || 
                                          (startScreen != null && startScreen.contains("com.gxnet.castle.indiatv"));
                        boolean isHotstar = "hotstar".equals(targetApp);

                        if (isHotstar) {
                            title.setText("Searching Disney+ Hotstar");
                            statusText.setText("Finding \"" + recognized + "\"...");
                            resultText.setText("");

                            handler.postDelayed(new Runnable() {
                                @Override
                                public void run() {
                                    isFinished = true;
                                    setResult(RESULT_OK, data);
                                    finish();

                                    new Thread(new Runnable() {
                                        @Override
                                        public void run() {
                                            try {
                                                // Wait for VoiceRecognitionActivity overlay to fully dismiss and return focus to Hotstar
                                                for (int i = 0; i < 10; i++) {
                                                    Thread.sleep(80);
                                                    String cur = LocalAdb.execute("dumpsys window | grep mCurrentFocus");
                                                    if (cur != null && !cur.contains("VoiceRecognitionActivity")) {
                                                        break;
                                                    }
                                                }

                                                String escaped = sanitizeForInputText(recognized);
                                                if (!escaped.isEmpty()) {
                                                    Log.i(TAG, "Hotstar voice search: injecting text and submitting: " + escaped);
                                                    String clearCmd = "input keyevent 123 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67";

                                                    // Ensure search/explore screen is active in Hotstar
                                                    String check = LocalAdb.execute("dumpsys input_method | grep -E 'mServedView|mInputShown'");
                                                    if (check == null || (!check.contains("search") && !check.contains("explore") && !check.contains("CustomFocusLayout") && !check.contains("EditText") && !check.contains("hero_img"))) {
                                                        LocalAdb.execute("am start -a android.intent.action.VIEW -d 'https://www.hotstar.com/in/explore' -n in.startv.hotstar/com.hotstar.MainActivity -f 0x4000000 && sleep 0.35");
                                                    }

                                                    // 1. Tap search bar to focus TextInputEditText
                                                    // 2. Clear old text
                                                    // 3. Type recognized query
                                                    // 4. Submit search with KEYCODE_ENTER (66)
                                                    // 5. Shift focus back to mic icon (tap 214 131)
                                                    LocalAdb.execute("input tap 450 131 && sleep 0.1 && " + clearCmd + " && sleep 0.05 && input text " + escaped + " && sleep 0.2 && input keyevent 66 && sleep 0.35 && input tap 214 131");

                                                    // Auto-dismiss soft keyboard (IME) if still showing
                                                    for (int k = 0; k < 6; k++) {
                                                        Thread.sleep(120);
                                                        String imeCheck = LocalAdb.execute("dumpsys input_method | grep mInputShown");
                                                        if (imeCheck != null && imeCheck.contains("mInputShown=true")) {
                                                            Log.i(TAG, "Soft keyboard still showing in Hotstar after search -> auto-dismissing IME");
                                                            LocalAdb.execute("input keyevent 4 && sleep 0.1 && input tap 214 131");
                                                            break;
                                                        }
                                                    }
                                                }
                                            } catch (Throwable t) {
                                                Log.w(TAG, "Failed executing Hotstar voice search", t);
                                            }
                                        }
                                    }).start();
                                }
                            }, 350);
                            return;
                        }

                        if (isCastle) {
                            // Castle TV fast path (ONLY runs when user is inside Castle TV):
                            // 1. Immediately shield the entire screen with an opaque dark background so the user NEVER sees typing/macro navigation.
                            root.setBackgroundColor(Color.parseColor("#0B0F19"));
                            title.setText("Searching Castle TV");
                            statusText.setText("Finding \"" + recognized + "\"...");
                            resultText.setText("");

                            // 2. Transfer window focus immediately back to Castle TV so injected events go directly to Castle TV
                            getWindow().addFlags(android.view.WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE);

                            final String effectiveStartScreen = (startScreen != null && !startScreen.isEmpty()) ? startScreen : "";

                            new Thread(new Runnable() {
                                @Override
                                public void run() {
                                    try {
                                        String apkPath = getPackageCodePath();
                                        String safeQuery = recognized.replace("\"", "").replace("'", "");
                                        String cmd = "CLASSPATH=" + apkPath + " app_process / com.stb.smartremote.FastSearchHelper \"" + safeQuery + "\" \"" + effectiveStartScreen + "\"";
                                        Log.i(TAG, "Running Castle TV FastSearchHelper: " + cmd);
                                        LocalAdb.execute(cmd);
                                    } catch (Throwable t) {
                                        Log.w(TAG, "FastSearchHelper execution failed", t);
                                    }

                                    // FastSearchHelper finished and Banner 1 is focused in Castle TV.
                                    // Dismiss voice overlay to reveal the search results screen directly!
                                    runOnUiThread(new Runnable() {
                                        @Override
                                        public void run() {
                                            isFinished = true;
                                            setResult(RESULT_OK, data);
                                            finish();
                                        }
                                    });
                                }
                            }).start();
                            return;
                        }

                        handler.postDelayed(new Runnable() {
                            @Override
                            public void run() {
                                isFinished = true;
                                setResult(RESULT_OK, data);
                                finish();

                                new Thread(new Runnable() {
                                    @Override
                                    public void run() {
                                        try {
                                            // Wait for VoiceRecognitionActivity overlay to fully dismiss and return focus
                                            for (int i = 0; i < 10; i++) {
                                                Thread.sleep(100);
                                                String cur = LocalAdb.execute("dumpsys window | grep mCurrentFocus");
                                                if (cur != null && !cur.contains("VoiceRecognitionActivity")) {
                                                    break;
                                                }
                                            }

                                            boolean shouldType = typeIntoInput;
                                            String focus = LocalAdb.execute("dumpsys window | grep mCurrentFocus");
                                            if (!shouldType && focus != null) {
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
                                                return;
                                            }

                                            String escaped = sanitizeForInputText(recognized);
                                            if (!escaped.isEmpty()) {
                                                Log.i(TAG, "Injecting transcribed text into active input field: " + escaped);
                                                // Universal clear command: moves cursor to end and sends 50 DEL key events
                                                String clearCmd = "input keyevent 123 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67";
                                                if (focus != null && focus.contains("org.smarttube.stable")) {
                                                    // SmartTube Leanback search: clear field, write text and click search orb to display results
                                                    LocalAdb.execute(clearCmd + " && sleep 0.1 && input text " + escaped + " && sleep 0.25 && input tap 1828 114");
                                                } else {
                                                    // Standard Android TV apps (Hotstar, Play Store, JioTV+, Settings, etc.):
                                                    // Clear field, type text, then submit search with KEYCODE_ENTER (66)
                                                    LocalAdb.execute(clearCmd + " && sleep 0.1 && input text " + escaped + " && sleep 0.2 && input keyevent 66");
                                                }

                                                // Auto-dismiss soft keyboard (IME) after transcription is typed and submitted
                                                // Strictly only dismiss if keyboard remains active
                                                try {
                                                    for (int k = 0; k < 6; k++) {
                                                        Thread.sleep(120);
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
                            }
                        }, 500);
                    } else {
                        exitWithCancel();
                    }
                }

                @Override
                public void onPartialResults(Bundle partialResults) {
                    if (partialResults != null) {
                        ArrayList<String> p = partialResults.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION);
                        if (p != null && !p.isEmpty()) {
                            resultText.setText("\"" + p.get(0) + "\"");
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

            Log.i(TAG, "Starting Jio SpeechRecognizer listening from Activity...");
            speechRecognizer.startListening(intent);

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
            setResult(RESULT_CANCELED);
            finish();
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
        return super.onKeyDown(keyCode, event);
    }

    @Override
    protected void onDestroy() {
        super.onDestroy();
        handler.removeCallbacks(waveAnimationRunnable);
        if (speechRecognizer != null) {
            try {
                speechRecognizer.destroy();
            } catch (Throwable ignored) {}
            speechRecognizer = null;
        }
    }
}
