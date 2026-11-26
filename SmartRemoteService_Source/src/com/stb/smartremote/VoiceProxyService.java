package com.stb.smartremote;

import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.speech.RecognitionListener;
import android.speech.RecognitionService;
import android.speech.RecognizerIntent;
import android.speech.SpeechRecognizer;
import android.util.Log;
import java.util.ArrayList;

public class VoiceProxyService extends RecognitionService {
    private static final String TAG = "VoiceProxy";
    private static final String JIO_PKG = "com.android.app.jio.voiceassist";
    private static final String JIO_SERVICE = "com.android.app.jio.voiceassist.voice.VoiceService.VoiceServiceWrapper";

    private static volatile VoiceProxyService activeInstance;
    private SpeechRecognizer jioRecognizer;
    private Handler mainHandler;
    private Callback currentListener;
    private volatile boolean isStopPending = false;
    private volatile boolean isListeningActive = false;

    @Override
    public void onCreate() {
        super.onCreate();
        activeInstance = this;
        mainHandler = new Handler(Looper.getMainLooper());
        Log.i(TAG, "VoiceProxyService onCreate - Transparent SpeechRecognizer Bridge ready");
    }

    public static boolean isCurrentlyListening() {
        VoiceProxyService inst = activeInstance;
        return inst != null && inst.isListeningActive;
    }

    public static void stopCurrentListening() {
        final VoiceProxyService inst = activeInstance;
        if (inst != null && inst.isListeningActive && inst.mainHandler != null) {
            inst.mainHandler.post(new Runnable() {
                @Override
                public void run() {
                    if (inst.isListeningActive) {
                        Log.i(TAG, "stopCurrentListening() triggered externally -> calling onStopListening");
                        inst.onStopListening(inst.currentListener);
                    }
                }
            });
        }
    }

    public static void prewarm(final Context ctx) {
        // Pre-warming with temporary SpeechRecognizer instances causes hardware microphone
        // contention and triggers ERROR_INSUFFICIENT_PERMISSIONS in Android 11.
        // Kept as a safe no-op stub for backward compatibility.
    }

    @Override
    protected void onStartListening(final Intent recognizerIntent, final Callback listener) {
        Log.i(TAG, ">>> onStartListening called by third-party app! Forwarding to Jio Voice... <<<");
        currentListener = listener;
        isStopPending = false;
        isListeningActive = true;

        mainHandler.post(new Runnable() {
            @Override
            public void run() {
                try {
                    if (jioRecognizer != null) {
                        try {
                            jioRecognizer.destroy();
                        } catch (Throwable ignored) {}
                        jioRecognizer = null;
                    }

                    ComponentName jioComponent = new ComponentName(JIO_PKG, JIO_SERVICE);
                    jioRecognizer = SpeechRecognizer.createSpeechRecognizer(getApplicationContext(), jioComponent);

                    jioRecognizer.setRecognitionListener(new RecognitionListener() {
                        @Override
                        public void onReadyForSpeech(Bundle params) {
                            Log.d(TAG, "JioVoice: onReadyForSpeech");
                            try {
                                if (currentListener != null) {
                                    currentListener.readyForSpeech(params != null ? params : new Bundle());
                                }
                            } catch (Throwable t) {
                                Log.w(TAG, "listener.readyForSpeech error", t);
                            }
                            if (isStopPending && jioRecognizer != null) {
                                Log.i(TAG, "Hold-to-talk was already released before Jio ready. Halting speech capture now.");
                                try {
                                    jioRecognizer.stopListening();
                                } catch (Throwable ignored) {}
                            }
                        }

                        @Override
                        public void onBeginningOfSpeech() {
                            Log.d(TAG, "JioVoice: onBeginningOfSpeech (User speaking into remote mic)");
                            try {
                                if (currentListener != null) currentListener.beginningOfSpeech();
                            } catch (Throwable t) {
                                Log.w(TAG, "listener.beginningOfSpeech error", t);
                            }
                            if (isStopPending && jioRecognizer != null) {
                                try {
                                    jioRecognizer.stopListening();
                                } catch (Throwable ignored) {}
                            }
                        }

                        @Override
                        public void onRmsChanged(float rmsdB) {
                            try {
                                if (currentListener != null) currentListener.rmsChanged(rmsdB);
                            } catch (Throwable ignored) {}
                        }

                        @Override
                        public void onBufferReceived(byte[] buffer) {
                            try {
                                if (currentListener != null) currentListener.bufferReceived(buffer);
                            } catch (Throwable ignored) {}
                        }

                        @Override
                        public void onEndOfSpeech() {
                            Log.d(TAG, "JioVoice: onEndOfSpeech");
                            try {
                                if (currentListener != null) currentListener.endOfSpeech();
                            } catch (Throwable t) {
                                Log.w(TAG, "listener.endOfSpeech error", t);
                            }
                        }

                        @Override
                        public void onError(int error) {
                            Log.w(TAG, "JioVoice: onError (" + error + ")");
                            isListeningActive = false;
                            try {
                                if (currentListener != null) currentListener.error(error);
                            } catch (Throwable t) {
                                Log.w(TAG, "listener.error error", t);
                            }
                            cleanup();
                        }

                        @Override
                        public void onResults(Bundle results) {
                            isListeningActive = false;
                            Bundle outResults = results;
                            ArrayList<String> matches = (results != null) ? results.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION) : null;
                            if ((matches == null || matches.isEmpty()) && results != null) {
                                String fallback = extractFallbackQuery(results);
                                if (fallback != null && !fallback.trim().isEmpty()) {
                                    matches = new ArrayList<>();
                                    matches.add(fallback.trim());
                                    outResults = new Bundle(results);
                                    outResults.putStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION, matches);
                                }
                            }
                            Log.i(TAG, ">>> JioVoice: onResults SUCCESS! Text: " + matches + " <<<");
                            try {
                                if (currentListener != null) currentListener.results(outResults != null ? outResults : new Bundle());
                            } catch (Throwable t) {
                                Log.w(TAG, "listener.results error", t);
                            }
                            cleanup();
                        }

                        @Override
                        public void onPartialResults(Bundle partialResults) {
                            try {
                                if (currentListener != null) currentListener.partialResults(partialResults);
                            } catch (Throwable ignored) {}
                        }

                        @Override
                        public void onEvent(int eventType, Bundle params) {
                            Log.d(TAG, "JioVoice: onEvent " + eventType);
                        }
                    });

                    Intent forwardIntent = new Intent();
                    if (recognizerIntent != null) {
                        forwardIntent.fillIn(recognizerIntent, 0);
                    }

                    // Reverse-engineered bypass & whitelist payload:
                    forwardIntent.putExtra("isGB", true);
                    forwardIntent.putExtra("calling_package", "com.jio.media.ondemand");
                    forwardIntent.putExtra("callingApp", "com.jio.media.ondemand");
                    forwardIntent.putExtra("raw_data", false);
                    forwardIntent.putExtra("farField", "false");

                    if (!forwardIntent.hasExtra(RecognizerIntent.EXTRA_LANGUAGE)) {
                        forwardIntent.putExtra(RecognizerIntent.EXTRA_LANGUAGE, "en-IN");
                    }

                    // Low-latency silence detection: end speech capture swiftly when user stops speaking
                    if (!forwardIntent.hasExtra(RecognizerIntent.EXTRA_SPEECH_INPUT_COMPLETE_SILENCE_LENGTH_MILLIS)) {
                        forwardIntent.putExtra(RecognizerIntent.EXTRA_SPEECH_INPUT_COMPLETE_SILENCE_LENGTH_MILLIS, 600L);
                    }
                    if (!forwardIntent.hasExtra(RecognizerIntent.EXTRA_SPEECH_INPUT_POSSIBLY_COMPLETE_SILENCE_LENGTH_MILLIS)) {
                        forwardIntent.putExtra(RecognizerIntent.EXTRA_SPEECH_INPUT_POSSIBLY_COMPLETE_SILENCE_LENGTH_MILLIS, 600L);
                    }
                    if (!forwardIntent.hasExtra(RecognizerIntent.EXTRA_SPEECH_INPUT_MINIMUM_LENGTH_MILLIS)) {
                        forwardIntent.putExtra(RecognizerIntent.EXTRA_SPEECH_INPUT_MINIMUM_LENGTH_MILLIS, 800L);
                    }
                    forwardIntent.putExtra("complete_silence_length_millis", 600L);
                    forwardIntent.putExtra("possibly_complete_silence_length_millis", 600L);

                    Log.i(TAG, "Forwarding speech recognition intent to JioVoice with isGB=true...");
                    jioRecognizer.startListening(forwardIntent);

                } catch (Throwable t) {
                    Log.e(TAG, "Failed starting Jio SpeechRecognizer", t);
                    isListeningActive = false;
                    try {
                        if (currentListener != null) {
                            currentListener.error(SpeechRecognizer.ERROR_CLIENT);
                        }
                    } catch (Throwable ignored) {}
                    cleanup();
                }
            }
        });
    }

    @Override
    protected void onStopListening(final Callback listener) {
        Log.i(TAG, "onStopListening called (User released hold-to-talk)");
        isStopPending = true;

        try {
            if (currentListener != null) {
                currentListener.endOfSpeech();
            }
        } catch (Throwable t) {
            Log.w(TAG, "onStopListening endOfSpeech notification error", t);
        }

        mainHandler.post(new Runnable() {
            @Override
            public void run() {
                if (jioRecognizer != null) {
                    try {
                        jioRecognizer.stopListening();
                    } catch (Throwable t) {
                        Log.w(TAG, "jioRecognizer.stopListening error", t);
                    }
                }
            }
        });
    }

    @Override
    protected void onCancel(final Callback listener) {
        Log.i(TAG, "onCancel called");
        isListeningActive = false;
        isStopPending = false;
        mainHandler.post(new Runnable() {
            @Override
            public void run() {
                if (jioRecognizer != null) {
                    try {
                        jioRecognizer.cancel();
                    } catch (Throwable ignored) {}
                }
                cleanup();
            }
        });
    }

    private void cleanup() {
        mainHandler.post(new Runnable() {
            @Override
            public void run() {
                currentListener = null;
                isListeningActive = false;
                isStopPending = false;
            }
        });
    }

    private String extractFallbackQuery(Bundle b) {
        if (b == null) return null;
        try {
            String[] arr = b.getStringArray(SpeechRecognizer.RESULTS_RECOGNITION);
            if (arr != null && arr.length > 0 && arr[0] != null && !arr[0].trim().isEmpty()) {
                return arr[0].trim();
            }
            String[] msgArr = b.getStringArray("msg");
            if (msgArr != null && msgArr.length > 0 && msgArr[0] != null && !msgArr[0].trim().isEmpty()) {
                return msgArr[0].trim();
            }
            String msgStr = b.getString("msg");
            if (msgStr != null && !msgStr.trim().isEmpty()) {
                return msgStr.trim();
            }
        } catch (Throwable ignored) {}
        return null;
    }

    @Override
    public void onDestroy() {
        super.onDestroy();
        if (activeInstance == this) {
            activeInstance = null;
        }
        isListeningActive = false;
        mainHandler.post(new Runnable() {
            @Override
            public void run() {
                if (jioRecognizer != null) {
                    try {
                        jioRecognizer.destroy();
                    } catch (Throwable ignored) {}
                    jioRecognizer = null;
                }
            }
        });
        Log.i(TAG, "VoiceProxyService onDestroy");
    }
}
