package com.stb.smartremote;

import android.app.UiAutomation;
import android.graphics.Rect;
import android.hardware.input.InputManager;
import android.os.HandlerThread;
import android.os.Looper;
import android.os.SystemClock;
import android.view.KeyEvent;
import android.view.MotionEvent;
import android.view.accessibility.AccessibilityNodeInfo;
import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.lang.reflect.Constructor;
import java.lang.reflect.Method;
import java.util.List;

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

    private static String cleanText(String s) {
        if (s == null) return "";
        String t = s.toLowerCase().replaceAll("[^a-z0-9]", " ").replaceAll("\\s+", " ").trim();
        if (t.startsWith("the ")) {
            t = t.substring(4).trim();
        }
        return t;
    }

    private static int calcLevenshtein(String s1, String s2) {
        int[] prev = new int[s2.length() + 1];
        int[] curr = new int[s2.length() + 1];
        for (int j = 0; j <= s2.length(); j++) prev[j] = j;
        for (int i = 1; i <= s1.length(); i++) {
            curr[0] = i;
            for (int j = 1; j <= s2.length(); j++) {
                int cost = (s1.charAt(i - 1) == s2.charAt(j - 1)) ? 0 : 1;
                curr[j] = Math.min(Math.min(curr[j - 1] + 1, prev[j] + 1), prev[j - 1] + cost);
            }
            int[] temp = prev;
            prev = curr;
            curr = temp;
        }
        return prev[s2.length()];
    }

    private static int findBestSuggestionY(String query) {
        int defaultY = 191;
        UiAutomation ui = null;
        HandlerThread thread = null;
        try {
            thread = new HandlerThread("UiHelper");
            thread.start();
            Class<?> connClass = Class.forName("android.app.UiAutomationConnection");
            Object connection = connClass.newInstance();
            Class<?> iConnClass = Class.forName("android.app.IUiAutomationConnection");
            Constructor<UiAutomation> ctor = UiAutomation.class.getConstructor(Looper.class, iConnClass);
            ui = ctor.newInstance(thread.getLooper(), connection);

            try {
                Method connectMethod = UiAutomation.class.getMethod("connect", int.class);
                connectMethod.invoke(ui, 1);
            } catch (NoSuchMethodException e) {
                Method connectMethod = UiAutomation.class.getMethod("connect");
                connectMethod.invoke(ui);
            }

            List<AccessibilityNodeInfo> nodes = null;
            long start = SystemClock.uptimeMillis();
            while (SystemClock.uptimeMillis() - start < 600) {
                AccessibilityNodeInfo root = ui.getRootInActiveWindow();
                if (root != null) {
                    List<AccessibilityNodeInfo> list = root.findAccessibilityNodeInfosByViewId("com.gxnet.castle.indiatv:id/search_key");
                    if (list != null && !list.isEmpty()) {
                        nodes = list;
                        break;
                    }
                }
                Thread.sleep(40);
            }

            if (nodes == null || nodes.isEmpty()) {
                return defaultY;
            }

            String cleanQ = cleanText(query.replace("%s", " "));
            double bestScore = -99999.0;
            int bestY = defaultY;
            String bestText = "";
            Rect r = new Rect();

            for (AccessibilityNodeInfo n : nodes) {
                CharSequence cs = n.getText();
                if (cs == null) continue;
                String text = cs.toString();
                n.getBoundsInScreen(r);
                int cy = r.centerY();
                String cleanT = cleanText(text);

                double score;
                if (cleanT.equals(cleanQ)) {
                    score = 10000.0;
                } else if (cleanT.startsWith(cleanQ)) {
                    score = 5000.0 - Math.abs(cleanT.length() - cleanQ.length());
                } else if (cleanQ.startsWith(cleanT)) {
                    score = 4000.0 - Math.abs(cleanQ.length() - cleanT.length());
                } else if (cleanT.contains(cleanQ) || cleanQ.contains(cleanT)) {
                    score = 3000.0 - Math.abs(cleanT.length() - cleanQ.length());
                } else {
                    int dist = calcLevenshtein(cleanQ, cleanT);
                    int maxLen = Math.max(cleanQ.length(), cleanT.length());
                    if (maxLen < 1) maxLen = 1;
                    double sim = 1.0 - ((double) dist / maxLen);
                    score = sim * 1000.0;
                }

                if (score > bestScore) {
                    bestScore = score;
                    bestY = cy;
                    bestText = text;
                }
            }

            System.out.println("SUGG_BEST: '" + bestText + "' at Y=" + bestY + " score=" + bestScore);
            return bestY;
        } catch (Throwable t) {
            t.printStackTrace();
            return defaultY;
        } finally {
            if (ui != null) {
                try {
                    Method disconnectMethod = UiAutomation.class.getMethod("disconnect");
                    disconnectMethod.invoke(ui);
                } catch (Throwable ignored) {}
            }
            if (thread != null) {
                thread.quit();
            }
        }
    }

    public static void main(String[] args) {
        try {
            init();
            if (args.length == 0 || "clear".equals(args[0])) {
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

                // 4. Dismiss soft keyboard
                Thread.sleep(100);
                if (isImeShown()) {
                    injectKey(KeyEvent.KEYCODE_BACK, 0);
                    Thread.sleep(80);
                }

                // 5. Find highest matched suggestion
                int targetY = findBestSuggestionY(query);

                // 6. Click best suggestion
                injectTap(265, targetY);

                // 7. Focus first movie poster card
                Thread.sleep(200);
                injectKey(KeyEvent.KEYCODE_DPAD_DOWN, 0);
                Thread.sleep(40);
                injectKey(KeyEvent.KEYCODE_DPAD_RIGHT, 0);

                System.out.println("CASTLE_SEARCH_OK targetY=" + targetY);
            }
        } catch (Throwable t) {
            t.printStackTrace();
        }
    }
}
