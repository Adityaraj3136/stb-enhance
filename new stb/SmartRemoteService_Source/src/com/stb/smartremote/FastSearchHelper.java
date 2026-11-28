package com.stb.smartremote;

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.lang.reflect.Method;
import android.os.SystemClock;
import android.view.InputDevice;
import android.view.KeyCharacterMap;
import android.view.KeyEvent;

public class FastSearchHelper {

    private static Object inputManager;
    private static Method injectMethod;

    private static void init() throws Exception {
        Class<?> imClass = Class.forName("android.hardware.input.InputManager");
        Method getInstance = imClass.getMethod("getInstance");
        inputManager = getInstance.invoke(null);
        injectMethod = imClass.getMethod("injectInputEvent", android.view.InputEvent.class, int.class);
    }

    private static void inject(android.view.InputEvent event) {
        try {
            injectMethod.invoke(inputManager, event, 0); // 0 = INJECT_INPUT_EVENT_MODE_ASYNC
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public static void sendKey(int keyCode) {
        long now = SystemClock.uptimeMillis();
        KeyEvent down = new KeyEvent(now, now, KeyEvent.ACTION_DOWN, keyCode, 0, 0,
                KeyCharacterMap.VIRTUAL_KEYBOARD, 0, 0, InputDevice.SOURCE_KEYBOARD);
        KeyEvent up = new KeyEvent(now, now, KeyEvent.ACTION_UP, keyCode, 0, 0,
                KeyCharacterMap.VIRTUAL_KEYBOARD, 0, 0, InputDevice.SOURCE_KEYBOARD);
        inject(down);
        inject(up);
    }

    public static void sendText(String text) {
        KeyCharacterMap kcm = KeyCharacterMap.load(KeyCharacterMap.VIRTUAL_KEYBOARD);
        KeyEvent[] events = kcm.getEvents(text.toCharArray());
        if (events != null) {
            for (KeyEvent e : events) {
                inject(e);
                if (e.getAction() == KeyEvent.ACTION_UP) {
                    try { Thread.sleep(45); } catch (InterruptedException ignored) {}
                }
            }
        }
    }

    private static String getFocusedViewName() {
        try {
            Process p = Runtime.getRuntime().exec(new String[]{"dumpsys", "input_method"});
            BufferedReader r = new BufferedReader(new InputStreamReader(p.getInputStream()));
            String line;
            while ((line = r.readLine()) != null) {
                if (line.contains("mServedView")) {
                    p.destroy();
                    return line;
                }
            }
        } catch (Throwable ignored) {}
        return "";
    }

    public static void main(String[] args) {
        if (args.length == 0) {
            System.out.println("Usage: FastSearchHelper <query> [screenState]");
            return;
        }
        String query = args[0];
        String state = args.length > 1 ? args[1] : "";

        try {
            init();

            // If state does not identify an Activity, inspect current focused window
            if (!state.contains("Activity")) {
                try {
                    Process p = Runtime.getRuntime().exec(new String[]{"dumpsys", "window"});
                    BufferedReader r = new BufferedReader(new InputStreamReader(p.getInputStream()));
                    String line;
                    while ((line = r.readLine()) != null) {
                        if (line.contains("mCurrentFocus")) {
                            state = line;
                            break;
                        }
                    }
                    p.destroy();
                } catch (Throwable ignored) {}
            }

            // 1. If currently inside FilmDetailActivity, back out to MainActivity first
            if (state.contains("FilmDetailActivity")) {
                sendKey(KeyEvent.KEYCODE_BACK);
                Thread.sleep(250);
            }

            // 2. Open SearchActivity or ensure search bar focused
            if (state.contains("SearchActivity")) {
                // If already in SearchActivity, ensure focus is on search bar
                sendKey(KeyEvent.KEYCODE_DPAD_UP);
                sendKey(KeyEvent.KEYCODE_DPAD_UP);
                sendKey(KeyEvent.KEYCODE_DPAD_LEFT);
                sendKey(KeyEvent.KEYCODE_DPAD_LEFT);
                Thread.sleep(50);
            } else {
                // In MainActivity or any other screen in Castle: navigate to Search icon and open SearchActivity
                sendKey(KeyEvent.KEYCODE_DPAD_UP);
                sendKey(KeyEvent.KEYCODE_DPAD_UP);
                sendKey(KeyEvent.KEYCODE_DPAD_LEFT);
                sendKey(KeyEvent.KEYCODE_DPAD_LEFT);
                sendKey(KeyEvent.KEYCODE_DPAD_LEFT);
                sendKey(KeyEvent.KEYCODE_DPAD_CENTER);
                Thread.sleep(300);
            }

            // 3. Fast clear search box without tapping (never tap to avoid virtual keyboard popup)
            sendKey(123); // MOVE_END
            for (int i = 0; i < 30; i++) {
                sendKey(KeyEvent.KEYCODE_DEL);
            }

            // 4. Inject query text directly into et_search
            sendText(query);

            // 5. Wait 700ms for Castle suggestions to populate
            Thread.sleep(700);

            // 6. Step down towards suggestions
            sendKey(KeyEvent.KEYCODE_DPAD_DOWN);
            Thread.sleep(120);

            // 7. Check if suggestion received focus:
            String focused = getFocusedViewName();
            if (focused.contains("search_key_parent") || focused.contains("vgv_search_key")) {
                // Suggestions available -> click first suggestion to submit movie search
                sendKey(KeyEvent.KEYCODE_DPAD_CENTER);
                Thread.sleep(600); // Wait for movie search results to render
                // Step RIGHT from suggestion directly onto Banner 1
                sendKey(KeyEvent.KEYCODE_DPAD_RIGHT);
            } else {
                // Suggestions not available or empty -> TAB moves focus directly from et_search to Banner 1
                sendKey(61); // KEYCODE_TAB
            }

            System.out.println("FastSearchHelper completed successfully for: " + query);
        } catch (Throwable t) {
            t.printStackTrace();
        }
    }
}
