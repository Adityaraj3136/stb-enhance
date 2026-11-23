package com.stb.smartremote;

import android.view.KeyEvent;
import android.view.MotionEvent;
import android.hardware.input.InputManager;
import android.os.SystemClock;
import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.lang.reflect.Method;

public class InputHelper {
    private static InputManager im;
    private static Method injectMethod;

    private static void init() throws Exception {
        if (im == null) {
            im = (InputManager) InputManager.class.getMethod("getInstance").invoke(null);
            injectMethod = InputManager.class.getMethod("injectInputEvent", android.view.InputEvent.class, int.class);
        }
    }

    private static void injectKey(int keyCode, int metaState) throws Exception {
        long now = SystemClock.uptimeMillis();
        KeyEvent down = new KeyEvent(now, now, KeyEvent.ACTION_DOWN, keyCode, 0, metaState);
        KeyEvent up = new KeyEvent(now, now, KeyEvent.ACTION_UP, keyCode, 0, metaState);
        injectMethod.invoke(im, down, 0);
        injectMethod.invoke(im, up, 0);
    }

    private static void injectTap(float x, float y) throws Exception {
        long now = SystemClock.uptimeMillis();
        MotionEvent down = MotionEvent.obtain(now, now, MotionEvent.ACTION_DOWN, x, y, 0);
        injectMethod.invoke(im, down, 0);
        down.recycle();

        MotionEvent up = MotionEvent.obtain(now, now + 20, MotionEvent.ACTION_UP, x, y, 0);
        injectMethod.invoke(im, up, 0);
        up.recycle();
    }

    private static boolean isImeShown() {
        try {
            Process p = Runtime.getRuntime().exec(new String[]{"dumpsys", "input_method"});
            BufferedReader r = new BufferedReader(new InputStreamReader(p.getInputStream()));
            String line;
            while ((line = r.readLine()) != null) {
                if (line.contains("mInputShown=true")) {
                    p.destroy();
                    return true;
                }
            }
            p.waitFor();
        } catch (Throwable ignored) {}
        return false;
    }

    public static void main(String[] args) {
        try {
            init();
            if (args.length == 0 || "clear".equals(args[0])) {
                // Select all + DEL on active focused input (instant native wipe)
                injectKey(KeyEvent.KEYCODE_A, KeyEvent.META_CTRL_ON | KeyEvent.META_CTRL_LEFT_ON);
                injectKey(KeyEvent.KEYCODE_DEL, 0);
                System.out.println("SELECT_ALL_DEL_OK");
                return;
            }

            String action = args[0];
            if ("castle_search".equals(action) && args.length > 1) {
                String query = args[1];
                // 1. Focus Castle search bar at (265, 80)
                injectTap(265, 80);
                Thread.sleep(80);

                // 2. Select All + DEL
                injectKey(KeyEvent.KEYCODE_A, KeyEvent.META_CTRL_ON | KeyEvent.META_CTRL_LEFT_ON);
                injectKey(KeyEvent.KEYCODE_DEL, 0);
                Thread.sleep(50);

                // 3. Type query via input text
                Process p = Runtime.getRuntime().exec(new String[]{"input", "text", query});
                p.waitFor();

                // 4. Dismiss soft keyboard so suggestions are fully visible and remote can navigate immediately
                Thread.sleep(120);
                if (isImeShown()) {
                    injectKey(KeyEvent.KEYCODE_BACK, 0);
                }

                System.out.println("CASTLE_SEARCH_OK");
            }
        } catch (Throwable t) {
            t.printStackTrace();
        }
    }
}
