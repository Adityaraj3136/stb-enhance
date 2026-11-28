package com.stb.smartremote;

import android.content.Context;
import android.content.SharedPreferences;
import android.content.pm.ApplicationInfo;
import android.content.pm.PackageManager;

public final class KeyMapStore {

    public static final String PREFS_NAME = "smartremote_key_prefs";
    public static final String DISABLED_VALUE = "__DISABLED__";

    public static final class KeyDef {
        public final String prefKey;
        public final String buttonTitle;
        public final String keyHint;
        public final String defaultPackage;
        public final String defaultActivity;
        public final String defaultLabel;

        public KeyDef(String prefKey, String buttonTitle, String keyHint,
                      String defaultPackage, String defaultActivity, String defaultLabel) {
            this.prefKey = prefKey;
            this.buttonTitle = buttonTitle;
            this.keyHint = keyHint;
            this.defaultPackage = defaultPackage;
            this.defaultActivity = defaultActivity;
            this.defaultLabel = defaultLabel;
        }
    }

    public static final KeyDef[] KEYS = new KeyDef[] {
        new KeyDef("key_youtube", "YouTube Button", "KEYCODE_F10 / scanCode=187",
                "org.smarttube.stable", null, "SmartTube"),
        new KeyDef("key_netflix", "Netflix Button", "KEYCODE_F7 / scanCode=185",
                "com.gxnet.castle.indiatv", null, "Castle TV"),
        new KeyDef("key_hotstar", "JioHotstar Button", "KEYCODE_F8, F9 / scanCode=184, 186",
                "in.startv.hotstar", null, "JioHotstar"),
        new KeyDef("key_jiotv", "JioCinema / JioTV+ / Guide Button", "KEYCODE_F1, F6",
                "com.jio.media.jiotvplus", null, "JioTV+"),
        new KeyDef("key_sonyliv", "SonyLIV Button", "KEYCODE_F11",
                "com.jiotv.sonyliv", null, "SonyLIV"),
        new KeyDef("key_zee5", "Zee5 Button", "KEYCODE_F12",
                "com.zee5.aosp", null, "Zee5"),
        new KeyDef("key_info", "Info ('i') / Settings Button", "KEYCODE_INFO / KEYCODE_SETTINGS",
                "com.android.tv.settings", "com.android.tv.settings.MainSettings", "Android TV Settings"),
        new KeyDef("key_help", "Help Button", "KEYCODE_HELP / scanCode=138",
                "com.rjil.jiostbsetting", "com.rjil.jiostbsetting.MainActivity", "Jio Settings"),
        new KeyDef("key_profile", "Profile Button (when not recording)", "KEYCODE_F5 / scanCode=63",
                "com.rjil.jiostbsetting", "com.rjil.jiostbsetting.MainActivity", "Jio Settings")
    };

    private KeyMapStore() {}

    public static KeyDef findByPrefKey(String prefKey) {
        for (KeyDef def : KEYS) {
            if (def.prefKey.equals(prefKey)) {
                return def;
            }
        }
        return null;
    }

    public static String getMappedPackage(Context ctx, KeyDef def) {
        SharedPreferences prefs = ctx.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE);
        return prefs.getString(def.prefKey, def.defaultPackage);
    }

    public static boolean isCustom(Context ctx, KeyDef def) {
        SharedPreferences prefs = ctx.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE);
        return prefs.contains(def.prefKey);
    }

    public static void setMappedPackage(Context ctx, String prefKey, String packageName) {
        SharedPreferences prefs = ctx.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE);
        if (packageName == null) {
            prefs.edit().remove(prefKey).commit();
        } else {
            prefs.edit().putString(prefKey, packageName).commit();
        }
    }

    public static void resetAll(Context ctx) {
        SharedPreferences prefs = ctx.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE);
        prefs.edit().clear().commit();
    }

    public static String resolveAppLabel(Context ctx, String packageName) {
        if (DISABLED_VALUE.equals(packageName)) {
            return "Disabled (Do Nothing)";
        }
        PackageManager pm = ctx.getPackageManager();
        try {
            ApplicationInfo ai = pm.getApplicationInfo(packageName, 0);
            CharSequence label = pm.getApplicationLabel(ai);
            if (label != null && label.length() > 0) {
                return label.toString();
            }
        } catch (PackageManager.NameNotFoundException ignored) {
            return packageName + " [Not Installed]";
        } catch (Throwable ignored) {}
        return packageName;
    }
}
