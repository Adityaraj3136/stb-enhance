package com.stb.smartremote;

import android.content.ComponentName;
import android.content.Context;
import android.media.session.MediaController;
import android.media.session.MediaSessionManager;
import android.media.session.PlaybackState;
import android.service.notification.NotificationListenerService;
import android.util.Log;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class MediaNotificationListener extends NotificationListenerService {
    private static final String TAG = "SmartRemoteMedia";
    private static volatile MediaNotificationListener sInstance = null;
    private MediaSessionManager mediaSessionManager;
    private ComponentName componentName;
    private final Map<MediaController, MediaController.Callback> callbacks = new HashMap<>();
    private static String sLastPlayingPackage = "";

    public static MediaNotificationListener getInstance() {
        return sInstance;
    }

    @Override
    public void onListenerConnected() {
        super.onListenerConnected();
        sInstance = this;
        Log.i(TAG, ">>> MediaNotificationListener CONNECTED! <<<");
        try {
            mediaSessionManager = (MediaSessionManager) getSystemService(Context.MEDIA_SESSION_SERVICE);
            componentName = new ComponentName(this, MediaNotificationListener.class);
            registerSessionListener();
        } catch (Throwable t) {
            Log.e(TAG, "Error in onListenerConnected", t);
        }
    }

    @Override
    public void onListenerDisconnected() {
        Log.w(TAG, "MediaNotificationListener disconnected");
        sInstance = null;
        super.onListenerDisconnected();
    }

    private synchronized void registerSessionListener() {
        if (mediaSessionManager == null || componentName == null) return;
        try {
            List<MediaController> sessions = mediaSessionManager.getActiveSessions(componentName);
            Log.d(TAG, "Initial active sessions count: " + (sessions != null ? sessions.size() : 0));
            updateControllers(sessions);

            mediaSessionManager.addOnActiveSessionsChangedListener(
                new MediaSessionManager.OnActiveSessionsChangedListener() {
                    @Override
                    public void onActiveSessionsChanged(List<MediaController> controllers) {
                        Log.d(TAG, "Active sessions changed, count: " + (controllers != null ? controllers.size() : 0));
                        updateControllers(controllers);
                    }
                },
                componentName
            );
        } catch (Throwable t) {
            Log.e(TAG, "Error registering session listener", t);
        }
    }

    private synchronized void updateControllers(List<MediaController> controllers) {
        if (controllers == null) return;
        for (Map.Entry<MediaController, MediaController.Callback> entry : callbacks.entrySet()) {
            try {
                entry.getKey().unregisterCallback(entry.getValue());
            } catch (Throwable ignored) {}
        }
        callbacks.clear();

        for (final MediaController controller : controllers) {
            try {
                MediaController.Callback cb = new MediaController.Callback() {
                    @Override
                    public void onPlaybackStateChanged(PlaybackState state) {
                        if (state != null && state.getState() == PlaybackState.STATE_PLAYING) {
                            String activePkg = controller.getPackageName();
                            if ("com.stb.screenrecorder".equals(activePkg)) {
                                return; // Never treat ScreenRecorder as a media playback source!
                            }
                            if (!activePkg.equals(sLastPlayingPackage)) {
                                sLastPlayingPackage = activePkg;
                                Log.i(TAG, "New app began PLAYING: " + activePkg + ", auto-pausing other sessions...");
                                pauseOtherSessions(activePkg);
                            }
                        }
                    }
                };
                controller.registerCallback(cb);
                callbacks.put(controller, cb);
            } catch (Throwable t) {
                Log.w(TAG, "Could not register callback for " + controller.getPackageName(), t);
            }
        }
    }

    public synchronized void pauseOtherSessions(String exceptPackage) {
        try {
            if (mediaSessionManager == null || componentName == null) return;
            List<MediaController> controllers = mediaSessionManager.getActiveSessions(componentName);
            if (controllers == null) return;
            for (MediaController c : controllers) {
                try {
                    String pkg = c.getPackageName();
                    if (exceptPackage != null && exceptPackage.equals(pkg)) {
                        continue;
                    }
                    PlaybackState state = c.getPlaybackState();
                    if (state != null && state.getState() == PlaybackState.STATE_PLAYING) {
                        Log.i(TAG, ">>> Auto-pausing background session: " + pkg + " <<<");
                        c.getTransportControls().pause();
                    }
                } catch (Throwable e) {
                    Log.w(TAG, "Error pausing controller: " + c.getPackageName(), e);
                }
            }
        } catch (Throwable t) {
            Log.e(TAG, "Error in pauseOtherSessions", t);
        }
    }

    public static void pauseAllExcept(String exceptPackage) {
        if (exceptPackage != null) {
            sLastPlayingPackage = exceptPackage;
        }
        MediaNotificationListener listener = sInstance;
        if (listener != null) {
            listener.pauseOtherSessions(exceptPackage);
        }
    }

    public static void pauseAll() {
        pauseAllExcept(null);
    }

    public synchronized void resumeIfPaused() {
        try {
            if (mediaSessionManager == null || componentName == null) return;
            List<MediaController> controllers = mediaSessionManager.getActiveSessions(componentName);
            if (controllers == null) return;
            for (MediaController c : controllers) {
                try {
                    String pkg = c.getPackageName();
                    if ("com.stb.screenrecorder".equals(pkg)) continue;
                    PlaybackState state = c.getPlaybackState();
                    if (state != null && state.getState() == PlaybackState.STATE_PAUSED) {
                        Log.i(TAG, "Restoring playback for " + pkg + " which paused during screen recording");
                        c.getTransportControls().play();
                    }
                } catch (Throwable e) {
                    Log.w(TAG, "Error resuming controller: " + c.getPackageName(), e);
                }
            }
        } catch (Throwable t) {
            Log.e(TAG, "Error in resumeIfPaused", t);
        }
    }

    public static void resumeActiveSessions() {
        MediaNotificationListener listener = sInstance;
        if (listener != null) {
            listener.resumeIfPaused();
        }
    }
}
