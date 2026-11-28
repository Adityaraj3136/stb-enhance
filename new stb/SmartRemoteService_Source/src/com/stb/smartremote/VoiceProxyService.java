package com.stb.smartremote;

import android.content.Context;
import android.content.Intent;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.os.RemoteException;
import android.speech.RecognitionService;
import android.speech.SpeechRecognizer;
import android.util.Log;

import java.io.ByteArrayOutputStream;
import java.util.ArrayList;

/**
 * Standalone Android RecognitionService powered by direct Jio BLE GATT remote
 * mic capture (AB5E0001) + IMA-ADPCM 16kHz decoding + offline Vosk en-in STT.
 */
public class VoiceProxyService extends RecognitionService {
    private static final String TAG = "VoiceProxy";

    private static volatile VoiceProxyService activeInstance;
    private Handler mainHandler;
    private Callback currentListener;
    private volatile boolean isStopPending = false;
    private volatile boolean isListeningActive = false;
    private volatile boolean speechStarted = false;
    private volatile boolean deliveredTerminal = false;
    private volatile boolean readyDelivered = false;
    private volatile String lastPartialText = null;
    private long activeSessionToken = 0L;
    private final ByteArrayOutputStream sessionAudioBuffer = new ByteArrayOutputStream();

    private final Runnable noSpeechWatchdog = new Runnable() {
        @Override
        public void run() {
            if (!isListeningActive || deliveredTerminal) return;
            if (JioBleMicManager.getInstance(VoiceProxyService.this).isCapturingOrProcessing()) {
                mainHandler.postDelayed(noSpeechWatchdog, 1500L);
                return;
            }
            Log.w(TAG, "No-speech/max-listen watchdog fired (speechStarted=" + speechStarted + ")");
            if (speechStarted) {
                VoskSttEngine.getInstance(VoiceProxyService.this).finishSession();
            } else {
                deliverError(SpeechRecognizer.ERROR_SPEECH_TIMEOUT);
            }
        }
    };

    private final Runnable maxListenWatchdog = new Runnable() {
        @Override
        public void run() {
            if (!isListeningActive || deliveredTerminal) return;
            Log.w(TAG, "Max listen duration watchdog fired -> finalizing");
            VoskSttEngine.getInstance(VoiceProxyService.this).finishSession();
        }
    };

    @Override
    public void onCreate() {
        super.onCreate();
        mainHandler = new Handler(Looper.getMainLooper());
        activeInstance = this;
        Log.i(TAG, "VoiceProxyService onCreate - Standalone BLE + Offline Vosk STT ready");
        VoskSttEngine.getInstance(this).prewarmUnpack();
    }

    public static boolean isCurrentlyListening() {
        VoiceProxyService inst = activeInstance;
        return inst != null && inst.isListeningActive;
    }

    public static void stopCurrentListening() {
        final VoiceProxyService inst = activeInstance;
        if (inst != null && inst.mainHandler != null) {
            inst.mainHandler.post(new Runnable() {
                @Override
                public void run() {
                    if (inst.currentListener != null && inst.isListeningActive) {
                        inst.onStopListening(inst.currentListener);
                    }
                }
            });
        }
    }

    public static void prewarm(Context ctx) {
        if (ctx != null) {
            VoskSttEngine.getInstance(ctx).prewarmUnpack();
            JioBleMicManager.getInstance(ctx).prewarm();
        }
    }

    @Override
    protected void onStartListening(final Intent recognizerIntent, final Callback listener) {
        Log.i(TAG, "onStartListening called (standalone BLE + Vosk)!");
        if (mainHandler == null) {
            mainHandler = new Handler(Looper.getMainLooper());
        }

        mainHandler.post(new Runnable() {
            @Override
            public void run() {
                cleanupSession(false);

                activeInstance = VoiceProxyService.this;
                currentListener = listener;
                isStopPending = false;
                isListeningActive = true;
                speechStarted = false;
                deliveredTerminal = false;
                readyDelivered = false;
                lastPartialText = null;
                final long token = ++activeSessionToken;
                // Delay readyForSpeech by 1.3s to match BLE remote mic GATT wakeup (~1-1.5s)
                // while staying safely under SmartTube's ~2s timeout.
                mainHandler.postDelayed(new Runnable() {
                    @Override
                    public void run() {
                        if (token != activeSessionToken || deliveredTerminal || currentListener == null || readyDelivered) return;
                        readyDelivered = true;
                        try {
                            currentListener.readyForSpeech(new Bundle());
                        } catch (RemoteException ignored) {}
                    }
                }, 1300L);
                synchronized (sessionAudioBuffer) {
                    sessionAudioBuffer.reset();
                }

                MediaNotificationListener.pauseAllExcept(getPackageName());

                final VoskSttEngine stt = VoskSttEngine.getInstance(VoiceProxyService.this);
                final JioBleMicManager mic = JioBleMicManager.getInstance(VoiceProxyService.this);

                stt.startSession(new VoskSttEngine.SttCallback() {
                    @Override
                    public void onSpeechStart() {
                        mainHandler.post(new Runnable() {
                            @Override
                            public void run() {
                                if (token != activeSessionToken || deliveredTerminal || currentListener == null) return;
                                if (!speechStarted) {
                                    speechStarted = true;
                                    mainHandler.removeCallbacks(noSpeechWatchdog);
                                    try {
                                        currentListener.beginningOfSpeech();
                                    } catch (RemoteException ignored) {}
                                }
                            }
                        });
                    }

                    @Override
                    public void onPartialText(final String text) {
                        mainHandler.post(new Runnable() {
                            @Override
                            public void run() {
                                if (token != activeSessionToken || deliveredTerminal || currentListener == null) return;
                                lastPartialText = text;
                                Bundle b = new Bundle();
                                ArrayList<String> list = new ArrayList<>();
                                list.add(text);
                                b.putStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION, list);
                                try {
                                    currentListener.partialResults(b);
                                } catch (RemoteException ignored) {}
                            }
                        });
                    }

                    @Override
                    public void onFinalText(final String text) {
                        mainHandler.post(new Runnable() {
                            @Override
                            public void run() {
                                if (token != activeSessionToken || deliveredTerminal) return;
                                Log.i(TAG, "Vosk recognized: \"" + text + "\"");
                                deliverResults(text);
                            }
                        });
                    }

                    @Override
                    public void onSttError(final int errorCode, final String reason) {
                        mainHandler.post(new Runnable() {
                            @Override
                            public void run() {
                                if (token != activeSessionToken || deliveredTerminal) return;
                                if (lastPartialText != null && !lastPartialText.trim().isEmpty()) {
                                    Log.i(TAG, "Delivering lastPartialText fallback: \"" + lastPartialText + "\"");
                                    deliverResults(lastPartialText);
                                    return;
                                }
                                Log.w(TAG, "STT error " + errorCode + ": " + reason);
                                deliverError(errorCode);
                            }
                        });
                    }
                });

                mic.startCapture(new JioBleMicManager.AudioListener() {
                    @Override
                    public void onMicReady() {
                        mainHandler.post(new Runnable() {
                            @Override
                            public void run() {
                                if (token != activeSessionToken || deliveredTerminal || currentListener == null || readyDelivered) return;
                                readyDelivered = true;
                                try {
                                    currentListener.readyForSpeech(new Bundle());
                                } catch (RemoteException ignored) {}
                            }
                        });
                    }

                    @Override
                    public void onPcmAudio(final byte[] pcm16kLe, final int length, final float rmsDb, final double linearRms) {
                        if (token != activeSessionToken || !isListeningActive || deliveredTerminal) return;
                        if (pcm16kLe != null && length > 0) {
                            synchronized (sessionAudioBuffer) {
                                sessionAudioBuffer.write(pcm16kLe, 0, length);
                            }
                        }
                        stt.feedPcm(pcm16kLe, length, linearRms);
                        mainHandler.post(new Runnable() {
                            @Override
                            public void run() {
                                if (token != activeSessionToken || deliveredTerminal || currentListener == null) return;
                                try {
                                    currentListener.rmsChanged(rmsDb);
                                } catch (RemoteException ignored) {}
                            }
                        });
                    }

                    @Override
                    public void onRemoteStreamEnded() {
                        mainHandler.post(new Runnable() {
                            @Override
                            public void run() {
                                if (token != activeSessionToken || deliveredTerminal) return;
                                Log.i(TAG, "Remote ended BLE audio stream -> finalizing utterance");
                                try {
                                    if (currentListener != null) currentListener.endOfSpeech();
                                } catch (RemoteException ignored) {}
                                stt.finishSession();
                            }
                        });
                    }

                    @Override
                    public void onMicError(final String reason) {
                        mainHandler.post(new Runnable() {
                            @Override
                            public void run() {
                                if (token != activeSessionToken || deliveredTerminal) return;
                                Log.w(TAG, "Mic error: " + reason);
                                deliverError(SpeechRecognizer.ERROR_AUDIO);
                            }
                        });
                    }
                });

                mainHandler.postDelayed(noSpeechWatchdog, 15000L);
                mainHandler.postDelayed(maxListenWatchdog, 22000L);
            }
        });
    }

    private void deliverResults(String text) {
        if (deliveredTerminal) return;
        deliveredTerminal = true;
        isListeningActive = false;
        isStopPending = false;
        mainHandler.removeCallbacks(noSpeechWatchdog);
        mainHandler.removeCallbacks(maxListenWatchdog);

        JioBleMicManager.getInstance(this).stopCapture();

        Callback cb = currentListener;
        currentListener = null;
        if (cb != null) {
            try {
                if (speechStarted) {
                    cb.endOfSpeech();
                }
            } catch (RemoteException ignored) {}
            Bundle results = new Bundle();
            ArrayList<String> matches = new ArrayList<>();
            matches.add(text);
            results.putStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION, matches);
            results.putFloatArray(SpeechRecognizer.CONFIDENCE_SCORES, new float[]{0.95f});
            try {
                cb.results(results);
            } catch (RemoteException e) {
                Log.w(TAG, "Failed delivering results to caller", e);
            }
        }
    }

    private void deliverError(int errorCode) {
        if (deliveredTerminal) return;
        deliveredTerminal = true;
        isListeningActive = false;
        isStopPending = false;
        mainHandler.removeCallbacks(noSpeechWatchdog);
        mainHandler.removeCallbacks(maxListenWatchdog);

        JioBleMicManager.getInstance(this).stopCapture();
        VoskSttEngine.getInstance(this).cancelSession();

        Callback cb = currentListener;
        currentListener = null;
        if (cb != null) {
            try {
                cb.error(errorCode);
            } catch (RemoteException ignored) {}
        }
    }

    @Override
    protected void onStopListening(final Callback listener) {
        Log.i(TAG, "onStopListening called");
        if (mainHandler == null) mainHandler = new Handler(Looper.getMainLooper());
        mainHandler.post(new Runnable() {
            @Override
            public void run() {
                if (!isListeningActive || deliveredTerminal || isStopPending) return;
                isStopPending = true;
                JioBleMicManager.getInstance(VoiceProxyService.this).stopCapture();
                try {
                    if (currentListener != null) currentListener.endOfSpeech();
                } catch (RemoteException ignored) {}
                VoskSttEngine.getInstance(VoiceProxyService.this).finishSession();
            }
        });
    }

    @Override
    protected void onCancel(final Callback listener) {
        Log.i(TAG, "onCancel called");
        if (mainHandler == null) mainHandler = new Handler(Looper.getMainLooper());
        mainHandler.post(new Runnable() {
            @Override
            public void run() {
                cleanupSession(false);
            }
        });
    }

    private void cleanupSession(boolean finishStt) {
        activeSessionToken++;
        isListeningActive = false;
        isStopPending = false;
        deliveredTerminal = true;
        currentListener = null;
        if (mainHandler != null) {
            mainHandler.removeCallbacks(noSpeechWatchdog);
            mainHandler.removeCallbacks(maxListenWatchdog);
        }
        synchronized (sessionAudioBuffer) {
            sessionAudioBuffer.reset();
        }
        JioBleMicManager.getInstance(this).stopCapture();
        if (finishStt) {
            VoskSttEngine.getInstance(this).finishSession();
        } else {
            VoskSttEngine.getInstance(this).cancelSession();
        }
    }

    @Override
    public void onDestroy() {
        cleanupSession(false);
        if (activeInstance == this) {
            activeInstance = null;
        }
        super.onDestroy();
    }
}
