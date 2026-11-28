package com.stb.smartremote;

import android.content.Context;
import android.content.res.AssetManager;
import android.os.Handler;
import android.os.HandlerThread;
import android.util.Log;

import org.json.JSONObject;
import org.vosk.LibVosk;
import org.vosk.LogLevel;
import org.vosk.Model;
import org.vosk.Recognizer;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.util.ArrayList;
import java.util.List;

/**
 * Offline Indian-English Vosk speech-to-text engine running inside SmartRemoteService.
 * Requires zero Jio/Google account login and zero network calls.
 */
public class VoskSttEngine {
    private static final String TAG = "VoskSttEngine";
    private static final String ASSET_MODEL_DIR = "vosk-model-en-in";
    private static final String MODEL_VERSION = "vosk-small-en-in-0.4";
    private static final long MODEL_UNLOAD_DELAY_MS = 120000L;
    private static final float SAMPLE_RATE = 16000.0f;

    // Endpointer / VAD tuning for crisp TV search & voice commands
    private static final double SPEECH_RMS_THRESHOLD = 40.0;
    private static final long SILENCE_AFTER_SPEECH_MS = 450L;
    private static final int MAX_PENDING_CHUNKS = 75;

    public interface SttCallback {
        void onSpeechStart();
        void onPartialText(String text);
        void onFinalText(String text);
        void onSttError(int errorCode, String message);
    }

    private static VoskSttEngine instance;

    public static synchronized VoskSttEngine getInstance(Context ctx) {
        if (instance == null) {
            instance = new VoskSttEngine(ctx.getApplicationContext());
        }
        return instance;
    }

    private final Context appContext;
    private final HandlerThread sttThread;
    private final Handler sttHandler;
    private final Object modelLock = new Object();

    private Model model;
    private Recognizer activeRecognizer;
    private SttCallback activeCallback;
    private volatile boolean sessionActive = false;
    private volatile int sessionGeneration = 0;

    private boolean speechStarted = false;
    private String lastPartial = "";
    private long lastActiveAudioMs = 0L;
    private long sessionStartMs = 0L;
    private final StringBuilder accumulatedPhrases = new StringBuilder();
    private final List<byte[]> pendingPcm = new ArrayList<>();
    private final List<Double> pendingRms = new ArrayList<>();

    private final Runnable unloadModelRunnable = new Runnable() {
        @Override
        public void run() {
            synchronized (modelLock) {
                if (!sessionActive && model != null) {
                    Log.i(TAG, "Unloading idle Vosk model to free RAM");
                    try {
                        model.close();
                    } catch (Throwable ignored) {}
                    model = null;
                }
            }
        }
    };

    private VoskSttEngine(Context ctx) {
        this.appContext = ctx;
        this.sttThread = new HandlerThread("VoskSttWorker");
        this.sttThread.start();
        this.sttHandler = new Handler(this.sttThread.getLooper());
    }

    public void prewarmUnpack() {
        sttHandler.post(new Runnable() {
            @Override
            public void run() {
                try {
                    File modelDir = ensureModelUnpacked();
                    synchronized (modelLock) {
                        if (model == null) {
                            long t0 = System.currentTimeMillis();
                            LibVosk.setLogLevel(LogLevel.WARNINGS);
                            model = new Model(modelDir.getAbsolutePath());
                            Log.i(TAG, "Preloaded Vosk en-in model in " + (System.currentTimeMillis() - t0) + "ms");
                        }
                    }
                    scheduleUnloadLocked();
                } catch (Throwable t) {
                    Log.w(TAG, "Background Vosk model prewarm failed", t);
                }
            }
        });
    }

    public synchronized void startSession(final SttCallback callback) {
        sttHandler.removeCallbacks(unloadModelRunnable);
        final int gen = ++sessionGeneration;
        this.activeCallback = callback;
        this.sessionActive = true;
        this.speechStarted = false;
        this.lastPartial = "";
        this.accumulatedPhrases.setLength(0);
        this.sessionStartMs = System.currentTimeMillis();
        this.lastActiveAudioMs = this.sessionStartMs;

        sttHandler.post(new Runnable() {
            @Override
            public void run() {
                if (gen != sessionGeneration || !sessionActive) {
                    pendingPcm.clear();
                    pendingRms.clear();
                    return;
                }
                try {
                    File modelDir = ensureModelUnpacked();
                    synchronized (modelLock) {
                        if (model == null) {
                            long t0 = System.currentTimeMillis();
                            LibVosk.setLogLevel(LogLevel.WARNINGS);
                            model = new Model(modelDir.getAbsolutePath());
                            Log.i(TAG, "Loaded Vosk en-in model in " + (System.currentTimeMillis() - t0) + "ms");
                        }
                        closeActiveRecognizerLocked();
                        activeRecognizer = new Recognizer(model, SAMPLE_RATE);
                    }
                    for (int i = 0; i < pendingPcm.size(); i++) {
                        if (gen != sessionGeneration || !sessionActive || activeRecognizer == null) break;
                        processAudioChunkLocked(pendingPcm.get(i), pendingPcm.get(i).length, pendingRms.get(i));
                    }
                    pendingPcm.clear();
                    pendingRms.clear();
                } catch (Throwable t) {
                    Log.e(TAG, "Failed initializing Vosk recognizer", t);
                    sessionActive = false;
                    pendingPcm.clear();
                    pendingRms.clear();
                    if (callback != null) {
                        callback.onSttError(5, "Failed loading offline STT: " + t.getMessage());
                    }
                }
            }
        });
    }

    public void feedPcm(final byte[] pcm, final int len, final double linearRms) {
        if (!sessionActive || pcm == null || len <= 0) return;
        final int gen = sessionGeneration;
        final byte[] copy = new byte[len];
        System.arraycopy(pcm, 0, copy, 0, len);
        sttHandler.post(new Runnable() {
            @Override
            public void run() {
                if (gen != sessionGeneration || !sessionActive) return;
                if (activeRecognizer == null) {
                    if (pendingPcm.size() < MAX_PENDING_CHUNKS) {
                        pendingPcm.add(copy);
                        pendingRms.add(linearRms);
                    }
                    return;
                }
                processAudioChunkLocked(copy, len, linearRms);
            }
        });
    }

    private void processAudioChunkLocked(byte[] pcm, int len, double linearRms) {
        if (!sessionActive || activeRecognizer == null) return;
        try {
            long now = System.currentTimeMillis();
            if (linearRms >= SPEECH_RMS_THRESHOLD) {
                lastActiveAudioMs = now;
                if (!speechStarted) {
                    speechStarted = true;
                    if (activeCallback != null) activeCallback.onSpeechStart();
                }
            }

            boolean finalized = activeRecognizer.acceptWaveForm(pcm, len);
            if (finalized) {
                String text = extractJsonText(activeRecognizer.getResult(), "text");
                if (!text.isEmpty()) {
                    if (accumulatedPhrases.length() > 0) accumulatedPhrases.append(" ");
                    accumulatedPhrases.append(text);
                    Log.i(TAG, "Vosk endpoint phrase: \"" + text + "\" (accumulated: \"" + accumulatedPhrases + "\")");
                }
            }

            String partial = extractJsonText(activeRecognizer.getPartialResult(), "partial");
            if (!partial.isEmpty()) {
                if (!speechStarted) {
                    speechStarted = true;
                    lastActiveAudioMs = now;
                    if (activeCallback != null) activeCallback.onSpeechStart();
                }
                if (!partial.equals(lastPartial)) {
                    lastPartial = partial;
                    lastActiveAudioMs = now;
                    if (activeCallback != null) {
                        activeCallback.onPartialText(partial);
                    }
                }
            }

            if (speechStarted && (!lastPartial.isEmpty() || accumulatedPhrases.length() > 0) && (now - lastActiveAudioMs) >= SILENCE_AFTER_SPEECH_MS) {
                Log.i(TAG, "Silence VAD triggered finalization (" + (now - lastActiveAudioMs) + "ms)");
                String finalText = extractJsonText(activeRecognizer.getFinalResult(), "text");
                if (finalText.isEmpty()) {
                    finalText = lastPartial;
                }
                completeSessionLocked(finalText);
            }
        } catch (Throwable t) {
            Log.e(TAG, "Error feeding PCM to Vosk", t);
        }
    }

    public synchronized void finishSession() {
        if (!sessionActive) return;
        final int gen = sessionGeneration;
        sttHandler.post(new Runnable() {
            @Override
            public void run() {
                if (gen != sessionGeneration || !sessionActive) return;
                String finalText = "";
                try {
                    if (activeRecognizer != null) {
                        finalText = extractJsonText(activeRecognizer.getFinalResult(), "text");
                    }
                } catch (Throwable ignored) {}

                if (accumulatedPhrases.length() > 0) {
                    if (!finalText.isEmpty()) {
                        finalText = accumulatedPhrases.toString() + " " + finalText;
                    } else {
                        finalText = accumulatedPhrases.toString();
                    }
                }
                if (finalText.isEmpty()) {
                    finalText = lastPartial;
                }
                if (finalText.isEmpty()) {
                    sessionActive = false;
                    closeActiveRecognizerLocked();
                    SttCallback cb = activeCallback;
                    activeCallback = null;
                    scheduleUnloadLocked();
                    if (cb != null) {
                        cb.onSttError(7, "No speech recognized");
                    }
                } else {
                    completeSessionLocked(finalText);
                }
            }
        });
    }

    public synchronized void cancelSession() {
        sessionGeneration++;
        sessionActive = false;
        activeCallback = null;
        sttHandler.post(new Runnable() {
            @Override
            public void run() {
                pendingPcm.clear();
                pendingRms.clear();
                accumulatedPhrases.setLength(0);
                closeActiveRecognizerLocked();
                scheduleUnloadLocked();
            }
        });
    }

    private void completeSessionLocked(String text) {
        sessionActive = false;
        SttCallback cb = activeCallback;
        activeCallback = null;
        pendingPcm.clear();
        pendingRms.clear();
        closeActiveRecognizerLocked();
        scheduleUnloadLocked();
        if (cb != null) {
            if (text != null && !text.trim().isEmpty()) {
                cb.onFinalText(text.trim());
            } else {
                cb.onSttError(7, "Empty speech result");
            }
        }
    }

    private void scheduleUnloadLocked() {
        sttHandler.removeCallbacks(unloadModelRunnable);
        sttHandler.postDelayed(unloadModelRunnable, MODEL_UNLOAD_DELAY_MS);
    }

    private void closeActiveRecognizerLocked() {
        if (activeRecognizer != null) {
            try {
                activeRecognizer.close();
            } catch (Throwable ignored) {}
            activeRecognizer = null;
        }
    }

    private static String extractJsonText(String json, String field) {
        if (json == null || json.isEmpty()) return "";
        try {
            return new JSONObject(json).optString(field, "").trim();
        } catch (Throwable t) {
            return "";
        }
    }

    private File ensureModelUnpacked() throws IOException {
        File outDir = new File(appContext.getFilesDir(), ASSET_MODEL_DIR);
        File marker = new File(outDir, ".model_version");
        if (marker.exists()) {
            try (BufferedReader br = new BufferedReader(new InputStreamReader(new FileInputStream(marker), "UTF-8"))) {
                if (MODEL_VERSION.equals(br.readLine())) {
                    return outDir;
                }
            } catch (Throwable ignored) {}
        }

        Log.i(TAG, "Unpacking offline Vosk model to " + outDir.getAbsolutePath());
        deleteDir(outDir);
        if (!outDir.mkdirs() && !outDir.isDirectory()) {
            throw new IOException("Cannot create model directory: " + outDir);
        }

        AssetManager am = appContext.getAssets();
        byte[] buf = new byte[32768];
        try (BufferedReader br = new BufferedReader(new InputStreamReader(am.open(ASSET_MODEL_DIR + "/model_manifest.txt"), "UTF-8"))) {
            String ver = br.readLine();
            String rel;
            while ((rel = br.readLine()) != null) {
                rel = rel.trim();
                if (rel.isEmpty()) continue;
                File target = new File(outDir, rel);
                File parent = target.getParentFile();
                if (parent != null && !parent.exists()) {
                    parent.mkdirs();
                }
                try (InputStream in = am.open(ASSET_MODEL_DIR + "/" + rel);
                     FileOutputStream out = new FileOutputStream(target)) {
                    int n;
                    while ((n = in.read(buf)) > 0) {
                        out.write(buf, 0, n);
                    }
                }
            }
        }
        try (FileOutputStream fos = new FileOutputStream(marker)) {
            fos.write((MODEL_VERSION + "\n").getBytes("UTF-8"));
        }
        Log.i(TAG, "Offline Vosk model unpacked successfully");
        return outDir;
    }

    private static void deleteDir(File f) {
        if (f == null || !f.exists()) return;
        File[] children = f.listFiles();
        if (children != null) {
            for (File c : children) {
                deleteDir(c);
            }
        }
        f.delete();
    }
}
