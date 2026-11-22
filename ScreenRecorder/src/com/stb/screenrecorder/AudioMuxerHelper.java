package com.stb.screenrecorder;

import android.media.MediaCodec;
import android.media.MediaExtractor;
import android.media.MediaFormat;
import android.media.MediaMuxer;
import android.util.Log;
import java.io.File;
import java.nio.ByteBuffer;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

public class AudioMuxerHelper {
    private static final String TAG = "AudioMuxerHelper";

    public static boolean mux(File videoFile, File audioFile, File outputFile) {
        return mux(videoFile, audioFile, outputFile, 0);
    }

    public static boolean mux(File videoFile, File audioFile, File outputFile, int targetFps) {
        if (videoFile == null) return false;
        return mux(Collections.singletonList(videoFile), audioFile, outputFile, targetFps);
    }

    public static boolean mux(List<File> videoFiles, File audioFile, File outputFile) {
        return mux(videoFiles, audioFile, outputFile, 0);
    }

    public static boolean mux(List<File> videoFiles, File audioFile, File outputFile, int targetFps) {
        if (videoFiles == null || videoFiles.isEmpty()) {
            Log.e(TAG, "No video files provided for muxing");
            return false;
        }

        List<File> validVideoFiles = new ArrayList<>();
        for (File vf : videoFiles) {
            if (vf != null && vf.exists() && vf.length() > 0) {
                validVideoFiles.add(vf);
            }
        }

        if (validVideoFiles.isEmpty()) {
            Log.e(TAG, "All video files are missing or empty");
            return false;
        }

        MediaExtractor audioExtractor = null;
        MediaMuxer muxer = null;

        try {
            boolean hasAudio = audioFile != null && audioFile.exists() && audioFile.length() > 0;
            if (hasAudio) {
                try {
                    audioExtractor = new MediaExtractor();
                    audioExtractor.setDataSource(audioFile.getAbsolutePath());
                } catch (Exception e) {
                    Log.w(TAG, "Could not open audio data source, proceeding video-only", e);
                    hasAudio = false;
                    if (audioExtractor != null) {
                        try { audioExtractor.release(); } catch (Exception ignored) {}
                        audioExtractor = null;
                    }
                }
            }

            if (outputFile.exists()) {
                outputFile.delete();
            }

            muxer = new MediaMuxer(outputFile.getAbsolutePath(), MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4);

            // 1. Determine Video Format from first valid segment
            MediaExtractor firstVideoExtractor = new MediaExtractor();
            firstVideoExtractor.setDataSource(validVideoFiles.get(0).getAbsolutePath());

            int videoTrackIndex = -1;
            MediaFormat videoFormat = null;
            for (int i = 0; i < firstVideoExtractor.getTrackCount(); i++) {
                MediaFormat format = firstVideoExtractor.getTrackFormat(i);
                String mime = format.getString(MediaFormat.KEY_MIME);
                if (mime != null && mime.startsWith("video/")) {
                    videoTrackIndex = i;
                    videoFormat = format;
                    break;
                }
            }
            firstVideoExtractor.release();

            if (videoFormat == null) {
                Log.e(TAG, "No video track found in " + validVideoFiles.get(0).getAbsolutePath());
                return false;
            }

            if (targetFps > 0) {
                videoFormat.setInteger(MediaFormat.KEY_FRAME_RATE, targetFps);
                try {
                    videoFormat.setInteger("capture-rate", targetFps);
                } catch (Exception ignored) {}
                Log.i(TAG, "Configured video track target frame rate: " + targetFps + " fps");
            }

            int videoInMuxer = muxer.addTrack(videoFormat);
            Log.i(TAG, "Added video track to muxer: " + videoInMuxer);

            // 2. Determine Audio Format (if present)
            int audioInMuxer = -1;
            if (hasAudio && audioExtractor != null) {
                for (int i = 0; i < audioExtractor.getTrackCount(); i++) {
                    MediaFormat format = audioExtractor.getTrackFormat(i);
                    String mime = format.getString(MediaFormat.KEY_MIME);
                    if (mime != null && mime.startsWith("audio/")) {
                        audioExtractor.selectTrack(i);
                        audioInMuxer = muxer.addTrack(format);
                        Log.i(TAG, "Added audio track to muxer: " + audioInMuxer);
                        break;
                    }
                }
                if (audioInMuxer < 0) {
                    hasAudio = false;
                    try { audioExtractor.release(); } catch (Exception ignored) {}
                    audioExtractor = null;
                }
            }

            muxer.start();

            ByteBuffer buf = ByteBuffer.allocate(2 * 1024 * 1024);
            MediaCodec.BufferInfo bi = new MediaCodec.BufferInfo();

            long firstAudioPts = -1;
            long lastAudioPtsWritten = -1;
            long lastVideoPtsWritten = -1;

            long currentSegmentBasePtsUs = 0;
            boolean audioDone = !hasAudio || (audioInMuxer < 0);
            long normAudioPts = 0;
            long normVideoPts = 0;

            long totalVideoFrames = 0;
            long totalAudioFrames = 0;

            // Iterate across each video segment (handles pause/resume seamlessly)
            for (int segIdx = 0; segIdx < validVideoFiles.size(); segIdx++) {
                File segFile = validVideoFiles.get(segIdx);
                MediaExtractor segExtractor = new MediaExtractor();
                try {
                    segExtractor.setDataSource(segFile.getAbsolutePath());
                } catch (Exception e) {
                    Log.w(TAG, "Could not open segment " + segFile.getName() + ", skipping", e);
                    continue;
                }

                int segTrack = -1;
                for (int i = 0; i < segExtractor.getTrackCount(); i++) {
                    MediaFormat fmt = segExtractor.getTrackFormat(i);
                    String mime = fmt.getString(MediaFormat.KEY_MIME);
                    if (mime != null && mime.startsWith("video/")) {
                        segTrack = i;
                        break;
                    }
                }

                if (segTrack < 0) {
                    segExtractor.release();
                    continue;
                }

                segExtractor.selectTrack(segTrack);
                long segFirstRawPts = -1;
                long segLastPtsWritten = currentSegmentBasePtsUs;
                boolean segDone = false;

                // Update normVideoPts for initial comparison
                long initialSampleTime = segExtractor.getSampleTime();
                if (initialSampleTime >= 0) {
                    segFirstRawPts = initialSampleTime;
                    normVideoPts = currentSegmentBasePtsUs;
                } else {
                    segDone = true;
                }

                // Interleaved writing loop for this segment
                while (!segDone || (!audioDone && segIdx == validVideoFiles.size() - 1)) {
                    if (!segDone && (audioDone || normVideoPts <= normAudioPts)) {
                        int sampleSize = segExtractor.readSampleData(buf, 0);
                        if (sampleSize < 0) {
                            segDone = true;
                        } else {
                            long rawTime = segExtractor.getSampleTime();
                            if (segFirstRawPts < 0) segFirstRawPts = rawTime;

                            long targetPts = currentSegmentBasePtsUs + (rawTime - segFirstRawPts);
                            if (targetPts <= lastVideoPtsWritten) {
                                targetPts = lastVideoPtsWritten + 1000;
                            }
                            lastVideoPtsWritten = targetPts;
                            segLastPtsWritten = targetPts;

                            bi.offset = 0;
                            bi.size = sampleSize;
                            bi.presentationTimeUs = targetPts;
                            bi.flags = segExtractor.getSampleFlags();
                            buf.position(0);
                            buf.limit(sampleSize);
                            muxer.writeSampleData(videoInMuxer, buf, bi);
                            totalVideoFrames++;
                            buf.clear();

                            segExtractor.advance();

                            long nextRaw = segExtractor.getSampleTime();
                            if (nextRaw >= 0) {
                                normVideoPts = currentSegmentBasePtsUs + (nextRaw - segFirstRawPts);
                            } else {
                                segDone = true;
                            }
                        }
                    } else if (!audioDone) {
                        int sampleSize = audioExtractor.readSampleData(buf, 0);
                        if (sampleSize < 0) {
                            audioDone = true;
                        } else {
                            bi.offset = 0;
                            bi.size = sampleSize;
                            long rawAudioTime = audioExtractor.getSampleTime();
                            if (firstAudioPts < 0) firstAudioPts = rawAudioTime;

                            long pts = rawAudioTime - firstAudioPts;
                            if (pts <= lastAudioPtsWritten) {
                                pts = lastAudioPtsWritten + 1;
                            }
                            lastAudioPtsWritten = pts;

                            bi.presentationTimeUs = pts;
                            bi.flags = audioExtractor.getSampleFlags();
                            muxer.writeSampleData(audioInMuxer, buf, bi);
                            totalAudioFrames++;
                            audioExtractor.advance();

                            long nextAudioTime = audioExtractor.getSampleTime();
                            if (nextAudioTime >= 0) {
                                normAudioPts = nextAudioTime - firstAudioPts;
                            } else {
                                audioDone = true;
                            }
                        }
                    }
                }

                segExtractor.release();
                // Continuous timeline to next segment: +33.3ms (nominal 1 frame step)
                currentSegmentBasePtsUs = segLastPtsWritten + 33333;
                Log.i(TAG, "Segment " + segIdx + " (" + segFile.getName() + ") muxed up to " + (segLastPtsWritten / 1000) + "ms");
            }

            // Drain any trailing audio frames to ensure no audio tail is clipped
            while (!audioDone) {
                int sampleSize = audioExtractor.readSampleData(buf, 0);
                if (sampleSize < 0) {
                    audioDone = true;
                } else {
                    bi.offset = 0;
                    bi.size = sampleSize;
                    long rawAudioTime = audioExtractor.getSampleTime();
                    if (firstAudioPts < 0) firstAudioPts = rawAudioTime;

                    long pts = rawAudioTime - firstAudioPts;
                    if (pts <= lastAudioPtsWritten) {
                        pts = lastAudioPtsWritten + 1;
                    }
                    lastAudioPtsWritten = pts;

                    bi.presentationTimeUs = pts;
                    bi.flags = audioExtractor.getSampleFlags();
                    muxer.writeSampleData(audioInMuxer, buf, bi);
                    totalAudioFrames++;
                    audioExtractor.advance();
                }
            }

            muxer.stop();
            muxer.release();
            muxer = null;

            Log.i(TAG, "Muxing finished cleanly. Video frames: " + totalVideoFrames + " (" + (lastVideoPtsWritten / 1000) + "ms), Audio frames: " + totalAudioFrames + " (" + (lastAudioPtsWritten / 1000) + "ms). Output size: " + outputFile.length() + " bytes");
            return true;
        } catch (Exception e) {
            Log.e(TAG, "Muxing failed with exception", e);
            return false;
        } finally {
            if (audioExtractor != null) {
                try { audioExtractor.release(); } catch (Exception ignored) {}
            }
            if (muxer != null) {
                try { muxer.release(); } catch (Exception ignored) {}
            }
        }
    }
}
