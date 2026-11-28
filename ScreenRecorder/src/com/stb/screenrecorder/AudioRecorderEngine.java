package com.stb.screenrecorder;

import android.media.AudioAttributes;
import android.media.AudioDeviceInfo;
import android.media.AudioFormat;
import android.media.AudioManager;
import android.media.AudioPlaybackCaptureConfiguration;
import android.media.AudioRecord;
import android.media.MediaCodec;
import android.media.MediaCodecInfo;
import android.media.MediaFormat;
import android.media.MediaMuxer;
import android.media.MediaRecorder;
import android.media.projection.MediaProjection;
import android.os.Build;
import android.util.Log;
import java.io.File;
import java.nio.ByteBuffer;
import java.util.Arrays;

public class AudioRecorderEngine {
    private static final String TAG = "AudioRecorderEngine";
    private static final int SAMPLE_RATE = 48000;
    private static final String MIME_TYPE = "audio/mp4a-latm";

    public static final int MODE_INTERNAL_ONLY = 0;               // Mode 0: Internal audio only (Mute Mic)
    public static final int MODE_BLUETOOTH_MIC_AND_INTERNAL = 1;  // Mode 1: Bluetooth Mic + Internal audio in recording (no speaker playback)

    private final File mOutputFile;
    private final MediaProjection mMediaProjection;
    private final boolean mCaptureInternal;
    private final boolean mCaptureMic;
    private final int mMicSource;
    private final AudioDeviceInfo mPreferredMicDevice;
    private final boolean mStereoEnabled;
    private final boolean mIsScoMode;

    private volatile int mActiveAudioMode = MODE_INTERNAL_ONLY;

    // Hardware Bluetooth SCO link negotiation grace period & de-click ramp
    private volatile int mMicDiscardSamplesRemaining = 0; // Samples to drop during hardware SCO link setup (~1.2s)
    private volatile int mMicRampSamplesRemaining = 0;    // Samples for smooth linear fade-in (~150ms)
    private volatile int mMicTotalRampSamples = 1;

    private AudioRecord mInternalRecord;
    private AudioRecord mMicRecord;
    private int mMicSampleRate = 16000;

    private MediaCodec mCodec;
    private MediaMuxer mMuxer;
    private int mTrackIndex = -1;
    private boolean mMuxerStarted = false;

    private Thread mMainRecordThread;
    private Thread mMicCaptureThread;

    private volatile boolean mIsRecording = false;
    private volatile long mStartNs = 0;

    private MicPcmQueue mMicQueue;

    public AudioRecorderEngine(File outputFile, 
                               MediaProjection mediaProjection, 
                               boolean captureInternal, 
                               boolean captureMic, 
                               int micSource, 
                               AudioDeviceInfo preferredMicDevice, 
                               boolean stereoEnabled,
                               boolean isScoMode,
                               int initialAudioMode) {
        this.mOutputFile = outputFile;
        this.mMediaProjection = mediaProjection;
        this.mCaptureInternal = captureInternal;
        this.mCaptureMic = captureMic;
        this.mMicSource = micSource;
        this.mPreferredMicDevice = preferredMicDevice;
        this.mStereoEnabled = stereoEnabled;
        this.mIsScoMode = isScoMode;
        this.mActiveAudioMode = initialAudioMode;
    }

    public AudioRecorderEngine(File outputFile, 
                               MediaProjection mediaProjection, 
                               boolean captureInternal, 
                               boolean captureMic, 
                               int micSource, 
                               AudioDeviceInfo preferredMicDevice, 
                               boolean stereoEnabled,
                               boolean isScoMode) {
        this(outputFile, mediaProjection, captureInternal, captureMic, micSource, preferredMicDevice, stereoEnabled, isScoMode,
             captureMic ? MODE_BLUETOOTH_MIC_AND_INTERNAL : MODE_INTERNAL_ONLY);
    }

    public synchronized void setAudioMode(int mode) {
        if (mActiveAudioMode == mode) return;
        Log.i(TAG, "setAudioMode: transitioning from " + mActiveAudioMode + " to " + mode);
        mActiveAudioMode = mode;
        if (mode == MODE_BLUETOOTH_MIC_AND_INTERNAL) {
            resetMicWarmup();
            ensureMicStarted();
        } else {
            pauseMic();
        }
    }

    private void resetMicWarmup() {
        // Discard 1.200s of Bluetooth SCO link negotiation noise / uninitialized HAL DMA buffers
        int rate = (mMicSampleRate > 0) ? mMicSampleRate : 16000;
        mMicDiscardSamplesRemaining = (int) (rate * 1.2f); // ~19200 samples @ 16kHz
        mMicTotalRampSamples = Math.max(1, (int) (rate * 0.15f)); // 150ms smooth fade-in ramp
        mMicRampSamplesRemaining = mMicTotalRampSamples;
        if (mMicQueue != null) {
            mMicQueue.clear();
        }
        Log.i(TAG, "resetMicWarmup: configured " + mMicDiscardSamplesRemaining + " discard samples + " + mMicTotalRampSamples + " ramp samples");
    }

    public synchronized void ensureMicStarted() {
        if (mMicRecord == null) {
            initMicRecord();
        }
        if (mMicRecord != null && mMicRecord.getState() == AudioRecord.STATE_INITIALIZED) {
            try {
                mMicRecord.startRecording();
            } catch (Exception e) {
                Log.w(TAG, "mMicRecord.startRecording failed", e);
            }
            if (mMicCaptureThread == null || !mMicCaptureThread.isAlive()) {
                mMicCaptureThread = new Thread(this::micCaptureLoop, "MicCaptureThread");
                mMicCaptureThread.start();
            }
            Log.i(TAG, "ensureMicStarted: Mic recording thread running");
        }
    }

    public synchronized void pauseMic() {
        if (mMicRecord != null && mMicRecord.getState() == AudioRecord.STATE_INITIALIZED) {
            try {
                mMicRecord.stop();
            } catch (Exception ignored) {}
        }
        if (mMicQueue != null) {
            mMicQueue.clear();
        }
        Log.i(TAG, "pauseMic: Mic paused and queue flushed");
    }

    private synchronized boolean initInternalRecord() {
        if (!mCaptureInternal || mMediaProjection == null || Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            return false;
        }
        try {
            AudioPlaybackCaptureConfiguration config = new AudioPlaybackCaptureConfiguration.Builder(mMediaProjection)
                .addMatchingUsage(AudioAttributes.USAGE_MEDIA)
                .addMatchingUsage(AudioAttributes.USAGE_GAME)
                .addMatchingUsage(AudioAttributes.USAGE_UNKNOWN)
                .excludeUid(android.os.Process.myUid())
                .build();

            AudioFormat internalFormat = new AudioFormat.Builder()
                .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                .setSampleRate(SAMPLE_RATE)
                .setChannelMask(AudioFormat.CHANNEL_IN_STEREO)
                .build();

            int minBuf = AudioRecord.getMinBufferSize(SAMPLE_RATE, AudioFormat.CHANNEL_IN_STEREO, AudioFormat.ENCODING_PCM_16BIT);
            int bufSize = Math.max(minBuf * 2, 16384);

            mInternalRecord = new AudioRecord.Builder()
                .setAudioFormat(internalFormat)
                .setBufferSizeInBytes(bufSize)
                .setAudioPlaybackCaptureConfig(config)
                .build();

            if (mInternalRecord.getState() == AudioRecord.STATE_INITIALIZED) {
                Log.i(TAG, "Internal Audio (AudioPlaybackCapture) initialized at 48000Hz Stereo");
                return true;
            }
            Log.w(TAG, "Internal AudioRecord failed to initialize");
            mInternalRecord = null;
        } catch (Exception e) {
            Log.w(TAG, "Error creating Internal AudioRecord", e);
            mInternalRecord = null;
        }
        return false;
    }

    private synchronized void reinitInternalRecord() {
        try {
            if (mInternalRecord != null) {
                try { mInternalRecord.stop(); } catch (Exception ignored) {}
                try { mInternalRecord.release(); } catch (Exception ignored) {}
                mInternalRecord = null;
            }
            if (initInternalRecord() && mIsRecording && mInternalRecord != null) {
                mInternalRecord.startRecording();
                Log.i(TAG, "reinitInternalRecord: recovered internal AudioPlaybackCapture");
            }
        } catch (Exception e) {
            Log.w(TAG, "reinitInternalRecord failed", e);
        }
    }

    private void initMicRecord() {
        try {
            // For Bluetooth SCO headset, 16000Hz is the hardware standard
            mMicSampleRate = 16000;
            int minBuf = AudioRecord.getMinBufferSize(mMicSampleRate, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT);
            int bufSize = Math.max(minBuf * 2, 8192);

            mMicRecord = new AudioRecord(
                MediaRecorder.AudioSource.VOICE_COMMUNICATION,
                mMicSampleRate,
                AudioFormat.CHANNEL_IN_MONO,
                AudioFormat.ENCODING_PCM_16BIT,
                bufSize
            );

            if (mMicRecord.getState() != AudioRecord.STATE_INITIALIZED) {
                Log.i(TAG, "VOICE_COMMUNICATION @ 16000Hz failed, trying 48000Hz");
                mMicSampleRate = SAMPLE_RATE;
                minBuf = AudioRecord.getMinBufferSize(mMicSampleRate, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT);
                bufSize = Math.max(minBuf * 2, 8192);
                mMicRecord = new AudioRecord(
                    MediaRecorder.AudioSource.VOICE_COMMUNICATION,
                    mMicSampleRate,
                    AudioFormat.CHANNEL_IN_MONO,
                    AudioFormat.ENCODING_PCM_16BIT,
                    bufSize
                );
            }

            if (mMicRecord.getState() != AudioRecord.STATE_INITIALIZED) {
                Log.w(TAG, "VOICE_COMMUNICATION failed; retrying with AudioSource.MIC @ 16000Hz");
                mMicSampleRate = 16000;
                minBuf = AudioRecord.getMinBufferSize(mMicSampleRate, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT);
                bufSize = Math.max(minBuf * 2, 8192);
                mMicRecord = new AudioRecord(
                    MediaRecorder.AudioSource.MIC,
                    mMicSampleRate,
                    AudioFormat.CHANNEL_IN_MONO,
                    AudioFormat.ENCODING_PCM_16BIT,
                    bufSize
                );
            }

            if (mMicRecord.getState() == AudioRecord.STATE_INITIALIZED) {
                if (mPreferredMicDevice != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                    mMicRecord.setPreferredDevice(mPreferredMicDevice);
                    Log.i(TAG, "Mic setPreferredDevice: " + mPreferredMicDevice.getProductName());
                }
                if (mMicQueue == null) {
                    mMicQueue = new MicPcmQueue(SAMPLE_RATE * 2); // 2-second buffer at 48kHz
                }
                Log.i(TAG, "Microphone AudioRecord initialized: source=" + mMicRecord.getAudioSource() + " @ " + mMicSampleRate + "Hz Mono");
            } else {
                Log.w(TAG, "Microphone AudioRecord failed to initialize");
                mMicRecord = null;
            }
        } catch (Exception e) {
            Log.w(TAG, "Error initializing Microphone AudioRecord", e);
            mMicRecord = null;
        }
    }

    public synchronized boolean start() {
        if (mIsRecording) return true;

        try {
            // 1. Initialize Internal Audio Capture (AudioPlaybackCapture)
            boolean hasInternal = initInternalRecord();

            // 2. Initialize Microphone if active mode is MODE_BLUETOOTH_MIC_AND_INTERNAL or mCaptureMic
            if (mActiveAudioMode == MODE_BLUETOOTH_MIC_AND_INTERNAL || mCaptureMic) {
                initMicRecord();
            }

            if (!hasInternal && mMicRecord == null) {
                Log.e(TAG, "Neither internal audio nor mic audio could be initialized!");
                releaseResources();
                return false;
            }

            // 3. Configure MediaCodec AAC Audio Encoder
            int outChannels = mStereoEnabled ? 2 : 1;
            int bitRate = mStereoEnabled ? 128000 : 64000;

            MediaFormat format = MediaFormat.createAudioFormat(MIME_TYPE, SAMPLE_RATE, outChannels);
            format.setInteger(MediaFormat.KEY_AAC_PROFILE, MediaCodecInfo.CodecProfileLevel.AACObjectLC);
            format.setInteger(MediaFormat.KEY_BIT_RATE, bitRate);
            format.setInteger(MediaFormat.KEY_MAX_INPUT_SIZE, 16384);

            mCodec = MediaCodec.createEncoderByType(MIME_TYPE);
            mCodec.configure(format, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE);
            mCodec.start();

            if (mOutputFile.exists()) {
                mOutputFile.delete();
            }
            mMuxer = new MediaMuxer(mOutputFile.getAbsolutePath(), MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4);
            mMuxerStarted = false;
            mTrackIndex = -1;

            mIsRecording = true;
            mStartNs = System.nanoTime();

            // 5. Start Hardware Recording
            if (mInternalRecord != null) {
                mInternalRecord.startRecording();
            }

            if (mActiveAudioMode == MODE_BLUETOOTH_MIC_AND_INTERNAL && mMicRecord != null) {
                resetMicWarmup();
                mMicRecord.startRecording();
                mMicCaptureThread = new Thread(this::micCaptureLoop, "MicCaptureThread");
                mMicCaptureThread.start();
            }

            // 6. Main recording and encode loop (clock-driven by audio hardware read)
            mMainRecordThread = new Thread(this::mainRecordLoop, "MainAudioRecordThread");
            mMainRecordThread.start();

            Log.i(TAG, "AudioRecorderEngine running: Internal=" + hasInternal + 
                       ", Mode=" + mActiveAudioMode + ", Stereo=" + mStereoEnabled + " -> " + mOutputFile.getName());
            return true;
        } catch (Exception e) {
            Log.e(TAG, "Failed starting AudioRecorderEngine", e);
            releaseResources();
            return false;
        }
    }

    // Mic background thread: reads from mMicRecord, upsamples to 48kHz with Catmull-Rom cubic Hermite spline if needed
    private void micCaptureLoop() {
        final boolean needsUpsample = (mMicSampleRate == 16000);
        // Use 320 samples (exactly 20.00ms at 16000Hz), which upsamples to 960 samples at 48000Hz
        final int readSize = needsUpsample ? 320 : 1024;
        short[] rawBuf = new short[readSize];
        short[] upBuf = needsUpsample ? new short[readSize * 3] : null;

        // Keep 4 history points for continuous Catmull-Rom cubic Hermite spline interpolation
        short p0 = 0, p1 = 0, p2 = 0, p3 = 0;
        long totalSamplesRead = 0;
        long lastLogTime = System.currentTimeMillis();

        while (mIsRecording) {
            if (mMicRecord == null) break;
            int read = mMicRecord.read(rawBuf, 0, rawBuf.length);
            if (read > 0) {
                // 1. Hardware Bluetooth SCO warmup: drop initial 1.2s of dirty PCM noise
                int offset = 0;
                int validSamples = read;

                if (mMicDiscardSamplesRemaining > 0) {
                    int toDiscard = Math.min(validSamples, mMicDiscardSamplesRemaining);
                    mMicDiscardSamplesRemaining -= toDiscard;
                    offset += toDiscard;
                    validSamples -= toDiscard;
                    if (mMicDiscardSamplesRemaining == 0) {
                        Log.i(TAG, "Bluetooth SCO hardware warmup complete: discarded dirty handshake samples cleanly");
                    }
                    if (validSamples <= 0) {
                        continue;
                    }
                }

                // 2. Smooth volume fade-in ramp (150ms de-click / de-pop)
                if (mMicRampSamplesRemaining > 0) {
                    for (int i = 0; i < validSamples; i++) {
                        if (mMicRampSamplesRemaining > 0) {
                            float factor = 1.0f - ((float) mMicRampSamplesRemaining / mMicTotalRampSamples);
                            rawBuf[offset + i] = (short) (rawBuf[offset + i] * factor);
                            mMicRampSamplesRemaining--;
                        }
                    }
                }

                totalSamplesRead += validSamples;
                long now = System.currentTimeMillis();
                if (now - lastLogTime >= 4000) {
                    short maxAmp = 0;
                    for (int i = 0; i < validSamples; i++) {
                        short a = (short) Math.abs(rawBuf[offset + i]);
                        if (a > maxAmp) maxAmp = a;
                    }
                    Log.i(TAG, "Mic actively capturing: total=" + totalSamplesRead + ", chunk=" + validSamples + ", maxAmp=" + maxAmp);
                    lastLogTime = now;
                }

                if (needsUpsample) {
                    // 16kHz -> 48kHz 3x high-fidelity Catmull-Rom cubic interpolation
                    int upIdx = 0;
                    for (int i = 0; i < validSamples; i++) {
                        p0 = p1;
                        p1 = p2;
                        p2 = p3;
                        p3 = rawBuf[offset + i];

                        // Catmull-Rom cubic spline interpolation at t = 1/3 and t = 2/3
                        int y1 = (-2 * p0 + 23 * p1 + 7 * p2 - 2 * p3) / 26;
                        int y2 = (-2 * p0 + 7 * p1 + 23 * p2 - 2 * p3) / 26;
                        int y3 = p2;

                        if (y1 > 32767) y1 = 32767; else if (y1 < -32768) y1 = -32768;
                        if (y2 > 32767) y2 = 32767; else if (y2 < -32768) y2 = -32768;

                        upBuf[upIdx++] = (short) y1;
                        upBuf[upIdx++] = (short) y2;
                        upBuf[upIdx++] = (short) y3;
                    }
                    if (mMicQueue != null) {
                        mMicQueue.write(upBuf, upIdx);
                    }
                } else {
                    if (mMicQueue != null) {
                        if (offset == 0) {
                            mMicQueue.write(rawBuf, validSamples);
                        } else {
                            short[] slice = new short[validSamples];
                            System.arraycopy(rawBuf, offset, slice, 0, validSamples);
                            mMicQueue.write(slice, validSamples);
                        }
                    }
                }
            } else if (read < 0) {
                Log.w(TAG, "mMicRecord.read error: " + read);
                try { Thread.sleep(15); } catch (InterruptedException ignored) {}
            }
        }
    }

    // Default linear 16-bit PCM clamping (no soft-saturation curve)
    private static short clamp16(int val) {
        if (val > 32767) return 32767;
        if (val < -32768) return -32768;
        return (short) val;
    }

    // Main Audio Loop: Synchronously driven by AudioRecord hardware clock
    private void mainRecordLoop() {
        final int CHUNK_FRAMES = 1024; // 1024 frames = 21.33 ms at 48000Hz
        short[] internalStereoBuf = new short[CHUNK_FRAMES * 2];
        short[] micMonoBuf = new short[CHUNK_FRAMES];
        short[] outShortBuf = new short[CHUNK_FRAMES * (mStereoEnabled ? 2 : 1)];
        byte[] outByteBuf = new byte[outShortBuf.length * 2];

        MediaCodec.BufferInfo bufferInfo = new MediaCodec.BufferInfo();
        long totalFramesEncoded = 0;

        final boolean hasInternal = (mInternalRecord != null);
        long lastInternalLogTime = System.currentTimeMillis();
        int consecutiveInternalErrors = 0;

        while (mIsRecording) {
            int framesRead = 0;

            if (hasInternal) {
                // Synchronous read from AudioPlaybackCapture (48000Hz Stereo)
                int readShorts = mInternalRecord.read(internalStereoBuf, 0, internalStereoBuf.length);
                if (readShorts < 0) {
                    consecutiveInternalErrors++;
                    Log.w(TAG, "mInternalRecord.read error=" + readShorts + " (count=" + consecutiveInternalErrors + ")");
                    if (consecutiveInternalErrors >= 3) {
                        reinitInternalRecord();
                        consecutiveInternalErrors = 0;
                    }
                    readShorts = 0;
                } else {
                    consecutiveInternalErrors = 0;
                }
                if (readShorts <= 0) {
                    // When no media is playing, deliver silence calibrated to wall-clock time
                    long nowNs = System.nanoTime();
                    long activeUs = (nowNs - mStartNs) / 1000L;
                    long expectedFrames = (activeUs * SAMPLE_RATE) / 1000000L;
                    int needed = (int) (expectedFrames - totalFramesEncoded);
                    if (needed <= 0) {
                        try { Thread.sleep(12); } catch (InterruptedException ignored) {}
                        continue;
                    }
                    framesRead = Math.min(needed, CHUNK_FRAMES);
                    Arrays.fill(internalStereoBuf, 0, framesRead * 2, (short) 0);
                    try { Thread.sleep(10); } catch (InterruptedException ignored) {}
                } else {
                    framesRead = readShorts / 2;
                    long nowMs = System.currentTimeMillis();
                    if (nowMs - lastInternalLogTime >= 4000) {
                        short maxIntAmp = 0;
                        for (int i = 0; i < readShorts; i++) {
                            short a = (short) Math.abs(internalStereoBuf[i]);
                            if (a > maxIntAmp) maxIntAmp = a;
                        }
                        Log.i(TAG, "Internal audio capturing: readShorts=" + readShorts + ", maxAmp=" + maxIntAmp);
                        lastInternalLogTime = nowMs;
                    }
                }
            } else if (mMicRecord != null && mMicQueue != null) {
                // Mic only fallback mode: pull from mMicQueue
                int micRead = mMicQueue.read(micMonoBuf, CHUNK_FRAMES, true);
                if (micRead <= 0) {
                    try { Thread.sleep(10); } catch (InterruptedException ignored) {}
                    continue;
                }
                framesRead = micRead;
                Arrays.fill(internalStereoBuf, (short) 0);
            }

            if (framesRead <= 0) continue;

            // Audio Mixing Logic:
            boolean isMicActive = (mActiveAudioMode == MODE_BLUETOOTH_MIC_AND_INTERNAL && mMicQueue != null);

            if (hasInternal && isMicActive) {
                // Bluetooth mode: capture mic AND internal audio into video recording!
                // NO speaker loopback (zero distortion in speaker/earbuds).
                int micSamples = mMicQueue.read(micMonoBuf, framesRead, false);
                for (int i = 0; i < framesRead; i++) {
                    short internalL = internalStereoBuf[i * 2];
                    short internalR = internalStereoBuf[i * 2 + 1];
                    short mic = (i < micSamples) ? micMonoBuf[i] : 0;

                    // 2.4x calibrated vocal boost (+7.6 dB), 40% internal ducking, default linear PCM clamping
                    int micBoosted = (int) (mic * 2.4f);
                    int mixL = (int) (internalL * 0.40f) + micBoosted;
                    int mixR = (int) (internalR * 0.40f) + micBoosted;

                    short outL = clamp16(mixL);
                    short outR = clamp16(mixR);

                    if (mStereoEnabled) {
                        outShortBuf[i * 2] = outL;
                        outShortBuf[i * 2 + 1] = outR;
                    } else {
                        outShortBuf[i] = (short) ((outL + outR) / 2);
                    }
                }
            } else if (hasInternal) {
                // Mode 0: Internal audio only (Mute Mic)
                if (mStereoEnabled) {
                    System.arraycopy(internalStereoBuf, 0, outShortBuf, 0, framesRead * 2);
                } else {
                    for (int i = 0; i < framesRead; i++) {
                        outShortBuf[i] = (short) ((internalStereoBuf[i * 2] + internalStereoBuf[i * 2 + 1]) / 2);
                    }
                }
            } else if (isMicActive) {
                // Mic only fallback
                int micSamples = mMicQueue.read(micMonoBuf, framesRead, true);
                for (int i = 0; i < framesRead; i++) {
                    short mic = (i < micSamples) ? micMonoBuf[i] : 0;
                    short m = clamp16((int) (mic * 2.4f));
                    if (mStereoEnabled) {
                        outShortBuf[i * 2] = m;
                        outShortBuf[i * 2 + 1] = m;
                    } else {
                        outShortBuf[i] = m;
                    }
                }
            }

            int outShorts = framesRead * (mStereoEnabled ? 2 : 1);
            int outBytes = outShorts * 2;

            int bIdx = 0;
            for (int i = 0; i < outShorts; i++) {
                short val = outShortBuf[i];
                outByteBuf[bIdx++] = (byte) (val & 0xFF);
                outByteBuf[bIdx++] = (byte) ((val >> 8) & 0xFF);
            }

            // Sample-accurate PTS: mathematical ground truth based strictly on sample count
            long presentationTimeUs = (totalFramesEncoded * 1000000L) / SAMPLE_RATE;

            // Feed to MediaCodec input buffer
            while (mIsRecording) {
                int inputBufferIndex = mCodec.dequeueInputBuffer(10000); // 10ms timeout
                if (inputBufferIndex >= 0) {
                    ByteBuffer inputBuffer = mCodec.getInputBuffer(inputBufferIndex);
                    inputBuffer.clear();
                    inputBuffer.put(outByteBuf, 0, outBytes);
                    mCodec.queueInputBuffer(inputBufferIndex, 0, outBytes, presentationTimeUs, 0);
                    totalFramesEncoded += framesRead;
                    break;
                }
            }

            // Drain MediaCodec output buffers
            while (mIsRecording) {
                int outputBufferIndex = mCodec.dequeueOutputBuffer(bufferInfo, 0);
                if (outputBufferIndex == MediaCodec.INFO_TRY_AGAIN_LATER) {
                    break;
                } else if (outputBufferIndex == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED) {
                    MediaFormat newFormat = mCodec.getOutputFormat();
                    mTrackIndex = mMuxer.addTrack(newFormat);
                    mMuxer.start();
                    mMuxerStarted = true;
                    Log.i(TAG, "Audio MediaMuxer started with format: " + newFormat);
                } else if (outputBufferIndex >= 0) {
                    ByteBuffer encodedData = mCodec.getOutputBuffer(outputBufferIndex);
                    if (encodedData == null) {
                        mCodec.releaseOutputBuffer(outputBufferIndex, false);
                        continue;
                    }

                    if ((bufferInfo.flags & MediaCodec.BUFFER_FLAG_CODEC_CONFIG) != 0) {
                        bufferInfo.size = 0;
                    }

                    if (bufferInfo.size != 0 && mMuxerStarted) {
                        encodedData.position(bufferInfo.offset);
                        encodedData.limit(bufferInfo.offset + bufferInfo.size);
                        mMuxer.writeSampleData(mTrackIndex, encodedData, bufferInfo);
                    }

                    mCodec.releaseOutputBuffer(outputBufferIndex, false);
                }

                if ((bufferInfo.flags & MediaCodec.BUFFER_FLAG_END_OF_STREAM) != 0) {
                    break;
                }
            }
        }
    }

    public synchronized void stop() {
        if (!mIsRecording) return;
        mIsRecording = false;

        if (mMainRecordThread != null) {
            try { mMainRecordThread.join(2500); } catch (InterruptedException ignored) {}
            mMainRecordThread = null;
        }
        if (mMicCaptureThread != null) {
            try { mMicCaptureThread.join(1000); } catch (InterruptedException ignored) {}
            mMicCaptureThread = null;
        }

        releaseResources();
        Log.i(TAG, "AudioRecorderEngine stopped. File size: " + mOutputFile.length() + " bytes");
    }

    private void releaseResources() {
        if (mInternalRecord != null) {
            try { mInternalRecord.stop(); } catch (Exception ignored) {}
            try { mInternalRecord.release(); } catch (Exception ignored) {}
            mInternalRecord = null;
        }

        if (mMicRecord != null) {
            try { mMicRecord.stop(); } catch (Exception ignored) {}
            try { mMicRecord.release(); } catch (Exception ignored) {}
            mMicRecord = null;
        }

        if (mCodec != null) {
            try { mCodec.stop(); } catch (Exception ignored) {}
            try { mCodec.release(); } catch (Exception ignored) {}
            mCodec = null;
        }

        if (mMuxer != null) {
            try {
                if (mMuxerStarted) {
                    mMuxer.stop();
                }
            } catch (Exception ignored) {}
            try { mMuxer.release(); } catch (Exception ignored) {}
            mMuxer = null;
            mMuxerStarted = false;
        }
    }

    // Thread-safe circular queue for microphone PCM samples
    public static class MicPcmQueue {
        private final short[] buffer;
        private int head = 0;
        private int tail = 0;
        private int count = 0;

        public MicPcmQueue(int capacity) {
            this.buffer = new short[capacity];
        }

        public synchronized void write(short[] data, int length) {
            for (int i = 0; i < length; i++) {
                buffer[head] = data[i];
                head = (head + 1) % buffer.length;
                if (count < buffer.length) {
                    count++;
                } else {
                    tail = (tail + 1) % buffer.length; // Drop oldest sample on overflow
                }
            }
            notifyAll();
        }

        public synchronized int read(short[] out, int length, boolean waitIfEmpty) {
            if (waitIfEmpty && count == 0) {
                try {
                    wait(20);
                } catch (InterruptedException ignored) {}
            }
            int toRead = Math.min(length, count);
            for (int i = 0; i < toRead; i++) {
                out[i] = buffer[tail];
                tail = (tail + 1) % buffer.length;
            }
            count -= toRead;
            // Pad remainder with silence if underflow
            if (toRead < length) {
                Arrays.fill(out, toRead, length, (short) 0);
            }
            return toRead;
        }

        public synchronized void clear() {
            head = 0;
            tail = 0;
            count = 0;
        }

        public synchronized int available() {
            return count;
        }
    }
}
