package com.stb.smartremote;

import android.view.KeyEvent;
import android.hardware.input.InputManager;
import android.os.SystemClock;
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

    public static void main(String[] args) {
        try {
            init();
            // Select all + DEL on active focused input via InputManager
            injectKey(KeyEvent.KEYCODE_A, KeyEvent.META_CTRL_ON | KeyEvent.META_CTRL_LEFT_ON);
            injectKey(KeyEvent.KEYCODE_DEL, 0);
            System.out.println("SELECT_ALL_DEL_OK");
        } catch (Throwable t) {
            t.printStackTrace();
        }
    }
}
