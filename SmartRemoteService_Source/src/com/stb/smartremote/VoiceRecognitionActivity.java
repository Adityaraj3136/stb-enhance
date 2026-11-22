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
import android.util.Xml;
import org.xmlpull.v1.XmlPullParser;
import java.io.File;
import java.io.FileInputStream;
import java.io.StringReader;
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
    private String targetApp = null;
    private String startScreen = null;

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
            targetApp = startingIntent.getStringExtra("target_app");
            startScreen = startingIntent.getStringExtra("castle_start_screen");
            if (startScreen == null) {
                startScreen = startingIntent.getStringExtra("smarttube_start_screen");
            }
        }

        // Auto-detect target app if launched via system WEB_SEARCH / voice assist intent without explicit targetApp:
        if (targetApp == null || targetApp.isEmpty()) {
            String fg = RemoteKeyService.currentForegroundPackage;
            final String cmp = RemoteKeyService.currentForegroundComponent;
            Log.i(TAG, "No targetApp in intent extras. Inspecting RemoteKeyService state: fg=" + fg + ", cmp=" + cmp);

            if (fg != null) {
                if (fg.contains("org.smarttube.stable")) {
                    targetApp = "smarttube";
                    typeIntoInput = true;
                    startScreen = (cmp != null && !cmp.isEmpty()) ? cmp : "org.smarttube.stable";
                    boolean hasSearchBar = cmp != null && (
                        cmp.contains("SearchTagsActivity") ||
                        cmp.contains("ChannelActivity") ||
                        cmp.contains("ChannelUploadsActivity")
                    );
                    if (!hasSearchBar) {
                        Log.i(TAG, "SmartTube detected outside search/channel in onCreate -> launching SearchLauncherActivity");
                        new Thread(new Runnable() {
                            @Override
                            public void run() {
                                try {
                                    LocalAdb.execute("am start -n org.smarttube.stable/com.liskovsoft.smartyoutubetv2.tv.launchers.SearchLauncherActivity");
                                } catch (Throwable t) {
                                    Log.w(TAG, "Failed launching SearchLauncherActivity in background", t);
                                }
                            }
                        }).start();
                    }
                } else if (fg.contains("com.gxnet.castle.indiatv")) {
                    targetApp = "castle";
                    typeIntoInput = true;
                    startScreen = (cmp != null && !cmp.isEmpty()) ? cmp : "com.gxnet.castle.indiatv";
                    if (cmp == null || !cmp.contains("SearchActivity")) {
                        Log.i(TAG, "Castle TV detected outside SearchActivity in onCreate -> tapping search icon");
                        new Thread(new Runnable() {
                            @Override
                            public void run() {
                                try {
                                    if (cmp != null && cmp.contains("FilmDetailActivity")) {
                                        LocalAdb.execute("input keyevent 4");
                                    }
                                    LocalAdb.execute("input tap 163 65 && sleep 0.05 && input keyevent 23");
                                } catch (Throwable t) {
                                    Log.w(TAG, "Failed opening Castle search in background", t);
                                }
                            }
                        }).start();
                    }
                } else if (fg.contains("in.startv.hotstar")) {
                    Log.i(TAG, "Hotstar detected in foreground during WEB_SEARCH -> delegating directly to Hotstar in-app speech");
                    new Thread(new Runnable() {
                        @Override
                        public void run() {
                            try {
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
                                    LocalAdb.execute("am start -a android.intent.action.VIEW -d 'https://www.hotstar.com/in/explore' -n in.startv.hotstar/com.hotstar.MainActivity -f 0x4000000 && sleep 0.25");
                                }
                                if (res != null && res.contains("mInputShown=true")) {
                                    LocalAdb.execute("input keyevent 4 && sleep 0.05 && input tap 214 131");
                                } else {
                                    LocalAdb.execute("input tap 214 131");
                                }
                            } catch (Throwable t) {
                                Log.w(TAG, "Failed delegating Hotstar voice search", t);
                            }
                        }
                    }).start();
                    finish();
                    return;
                }
            }
        }
        Log.i(TAG, "VoiceRecognitionActivity launched by callingPackage=" + getCallingPackage() + ", typeIntoInput=" + typeIntoInput + ", targetApp=" + targetApp);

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
                    if (error == SpeechRecognizer.ERROR_RECOGNIZER_BUSY || error == 8) {
                        Log.i(TAG, "Recognition service busy (error 8 - host app is already listening) -> dismissing silently without error UI");
                        exitWithCancel();
                        return;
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

                        if (targetApp == null && getIntent() != null) {
                            targetApp = getIntent().getStringExtra("target_app");
                        }
                        if (targetApp == null || targetApp.isEmpty()) {
                            String fg = RemoteKeyService.currentForegroundPackage;
                            if (fg != null) {
                                if (fg.contains("org.smarttube.stable")) targetApp = "smarttube";
                                else if (fg.contains("com.gxnet.castle.indiatv")) targetApp = "castle";
                                else if (fg.contains("in.startv.hotstar")) targetApp = "hotstar";
                            }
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
                        boolean isHotstar = "hotstar".equals(targetApp);
                        boolean isSmartTube = "smarttube".equals(targetApp) ||
                                              (startScreen != null && startScreen.contains("org.smarttube.stable"));

                        if (isHotstar) {
                            title.setText("Searching Disney+ Hotstar");
                            statusText.setText("Finding \"" + recognized + "\"...");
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
                                        String escaped = sanitizeForInputText(recognized);
                                        if (!escaped.isEmpty()) {
                                            Log.i(TAG, "Hotstar voice search: injecting text and submitting: " + escaped);
                                            String clearCmd = "input keyevent 123 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67";

                                            // Ensure search/explore screen is active in Hotstar
                                            String check = LocalAdb.execute("dumpsys input_method | grep -E 'mServedView|mInputShown'");
                                            if (check == null || (!check.contains("search") && !check.contains("explore") && !check.contains("CustomFocusLayout") && !check.contains("EditText") && !check.contains("hero_img"))) {
                                                LocalAdb.execute("am start -a android.intent.action.VIEW -d 'https://www.hotstar.com/in/explore' -n in.startv.hotstar/com.hotstar.MainActivity -f 0x4000000 && sleep 0.25");
                                            }

                                            // 1. Tap search bar to focus TextInputEditText
                                            // 2. Clear old text
                                            // 3. Type recognized query
                                            // 4. Submit search with KEYCODE_ENTER (66)
                                            LocalAdb.execute("input tap 450 131 && " + clearCmd + " && input text " + escaped + " && sleep 0.1 && input keyevent 66");

                                            // Auto-dismiss soft keyboard (IME) if still showing
                                            for (int k = 0; k < 4; k++) {
                                                Thread.sleep(100);
                                                String imeCheck = LocalAdb.execute("dumpsys input_method | grep mInputShown");
                                                if (imeCheck != null && imeCheck.contains("mInputShown=true")) {
                                                    Log.i(TAG, "Soft keyboard still showing in Hotstar after search -> auto-dismissing IME");
                                                    LocalAdb.execute("input keyevent 4");
                                                    break;
                                                }
                                            }
                                        }
                                    } catch (Throwable t) {
                                        Log.w(TAG, "Failed executing Hotstar voice search", t);
                                    }
                                }
                            }).start();
                            return;
                        }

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

                                            String clearCmd = "input keyevent 123 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67";
                                            // Focus search input, clear prior text, type title-cased query, tap suggestion at Y=191, and focus first poster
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

                            final String escaped = sanitizeForInputText(recognized);

                            new Thread(new Runnable() {
                                @Override
                                public void run() {
                                    try {
                                        // Brief 80ms sleep for WindowManager to restore focus cleanly to SmartTube
                                        Thread.sleep(80);

                                        if (!escaped.isEmpty()) {
                                            Log.i(TAG, "SmartTube voice search (ultra-fast): typing query: " + escaped + " (original: " + recognized + ")");

                                            // 35 DEL keys to reliably wipe any long pre-filled channel names or prior queries
                                            String clearCmd = "input keyevent 123 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67";
                                            // Focus search input (500, 105), clear prior text, type query, and tap search submission orb (1828, 114)
                                            LocalAdb.execute("input tap 500 105 && sleep 0.05 && " + clearCmd + " && input text " + escaped + " && sleep 0.15 && input tap 1828 114");

                                            // Note: Leanback search orb tap automatically submits and dismisses IME natively.
                                            // We do NOT send keyevent 4 (BACK) which risks canceling search or exiting the channel/activity.
                                        }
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
                                        // Compact clear command: moves cursor to end and sends 20 DEL key events
                                        String clearCmd = "input keyevent 123 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67";
                                        if (focus != null && focus.contains("org.smarttube.stable")) {
                                            // SmartTube Leanback search: clear field, write text and click search orb to display results
                                            LocalAdb.execute(clearCmd + " && input text " + escaped + " && sleep 0.15 && input tap 1828 114");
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

            // Low-latency silence detection: end speech capture swiftly when user stops speaking
            intent.putExtra(RecognizerIntent.EXTRA_SPEECH_INPUT_COMPLETE_SILENCE_LENGTH_MILLIS, 600L);
            intent.putExtra(RecognizerIntent.EXTRA_SPEECH_INPUT_POSSIBLY_COMPLETE_SILENCE_LENGTH_MILLIS, 600L);
            intent.putExtra(RecognizerIntent.EXTRA_SPEECH_INPUT_MINIMUM_LENGTH_MILLIS, 800L);
            intent.putExtra("complete_silence_length_millis", 600L);
            intent.putExtra("possibly_complete_silence_length_millis", 600L);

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
