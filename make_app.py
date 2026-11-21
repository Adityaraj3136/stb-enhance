import os
import sys
import subprocess
import zipfile
from PIL import Image, ImageDraw

project_dir = r"D:\jio stb\AdGuardToggleApp"
src_dir = os.path.join(project_dir, "src", "com", "adguard", "dnstoggle")
res_dir = os.path.join(project_dir, "res")
res_layout = os.path.join(res_dir, "layout")
res_values = os.path.join(res_dir, "values")
res_drawable = os.path.join(res_dir, "drawable")
bin_dir = os.path.join(project_dir, "bin")

for d in [src_dir, res_layout, res_values, res_drawable, bin_dir]:
    os.makedirs(d, exist_ok=True)

# 1. AndroidManifest.xml with targetSdkVersion=30
manifest_content = """<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.adguard.dnstoggle"
    android:versionCode="2"
    android:versionName="1.1">

    <uses-sdk android:minSdkVersion="28" android:targetSdkVersion="30" />

    <uses-permission android:name="android.permission.WRITE_SECURE_SETTINGS" />

    <uses-feature android:name="android.hardware.touchscreen" android:required="false" />
    <uses-feature android:name="android.software.leanback" android:required="false" />

    <application
        android:label="AdGuard DNS"
        android:icon="@drawable/ic_launcher"
        android:banner="@drawable/banner"
        android:theme="@style/AppTheme">

        <activity
            android:name=".MainActivity"
            android:label="AdGuard DNS"
            android:screenOrientation="landscape"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
                <category android:name="android.intent.category.LEANBACK_LAUNCHER" />
            </intent-filter>
        </activity>
    </application>
</manifest>
"""
with open(os.path.join(project_dir, "AndroidManifest.xml"), "w", encoding="utf-8") as f:
    f.write(manifest_content)

# 2. res/values/styles.xml
styles_content = """<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="AppTheme" parent="@android:style/Theme.NoTitleBar.Fullscreen">
        <item name="android:windowBackground">#0B1120</item>
    </style>
</resources>
"""
with open(os.path.join(res_values, "styles.xml"), "w", encoding="utf-8") as f:
    f.write(styles_content)

# 3. res/values/strings.xml
strings_content = """<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">AdGuard DNS</string>
</resources>
"""
with open(os.path.join(res_values, "strings.xml"), "w", encoding="utf-8") as f:
    f.write(strings_content)

# 4. res/drawable/card_bg.xml
card_bg = """<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#1E293B" />
    <corners android:radius="16dp" />
    <stroke android:width="2dp" android:color="#334155" />
</shape>
"""
with open(os.path.join(res_drawable, "card_bg.xml"), "w", encoding="utf-8") as f:
    f.write(card_bg)

btn_selector = """<?xml version="1.0" encoding="utf-8"?>
<selector xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:state_focused="true">
        <shape android:shape="rectangle">
            <solid android:color="#2563EB" />
            <corners android:radius="14dp" />
            <stroke android:width="4dp" android:color="#38BDF8" />
        </shape>
    </item>
    <item android:state_pressed="true">
        <shape android:shape="rectangle">
            <solid android:color="#1D4ED8" />
            <corners android:radius="14dp" />
        </shape>
    </item>
    <item>
        <shape android:shape="rectangle">
            <solid android:color="#334155" />
            <corners android:radius="14dp" />
            <stroke android:width="1dp" android:color="#475569" />
        </shape>
    </item>
</selector>
"""
with open(os.path.join(res_drawable, "btn_selector.xml"), "w", encoding="utf-8") as f:
    f.write(btn_selector)

btn_red_selector = """<?xml version="1.0" encoding="utf-8"?>
<selector xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:state_focused="true">
        <shape android:shape="rectangle">
            <solid android:color="#DC2626" />
            <corners android:radius="14dp" />
            <stroke android:width="4dp" android:color="#F87171" />
        </shape>
    </item>
    <item android:state_pressed="true">
        <shape android:shape="rectangle">
            <solid android:color="#B91C1C" />
            <corners android:radius="14dp" />
        </shape>
    </item>
    <item>
        <shape android:shape="rectangle">
            <solid android:color="#1E293B" />
            <corners android:radius="14dp" />
            <stroke android:width="1dp" android:color="#475569" />
        </shape>
    </item>
</selector>
"""
with open(os.path.join(res_drawable, "btn_red_selector.xml"), "w", encoding="utf-8") as f:
    f.write(btn_red_selector)

# 5. res/layout/activity_main.xml
layout_content = """<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:orientation="vertical"
    android:gravity="center"
    android:background="#0B1120"
    android:padding="28dp">

    <TextView
        android:layout_width="wrap_content"
        android:layout_height="wrap_content"
        android:text="AdGuard DNS Manager"
        android:textColor="#FFFFFF"
        android:textSize="32sp"
        android:textStyle="bold"
        android:layout_marginBottom="20dp" />

    <LinearLayout
        android:layout_width="740dp"
        android:layout_height="wrap_content"
        android:orientation="vertical"
        android:background="@drawable/card_bg"
        android:padding="22dp"
        android:layout_marginBottom="28dp">

        <TextView
            android:id="@+id/tv_status"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:text="Checking status..."
            android:textColor="#38BDF8"
            android:textSize="22sp"
            android:textStyle="bold"
            android:layout_marginBottom="8dp" />

        <TextView
            android:id="@+id/tv_details"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:text="Reading Private DNS configuration..."
            android:textColor="#94A3B8"
            android:textSize="15sp" />
    </LinearLayout>

    <LinearLayout
        android:layout_width="wrap_content"
        android:layout_height="wrap_content"
        android:orientation="horizontal">

        <Button
            android:id="@+id/btn_standard"
            android:layout_width="230dp"
            android:layout_height="66dp"
            android:text="AdGuard Standard&#10;(Block Ads &amp; Trackers)"
            android:textColor="#FFFFFF"
            android:textSize="14sp"
            android:textStyle="bold"
            android:background="@drawable/btn_selector"
            android:focusable="true"
            android:layout_marginEnd="18dp" />

        <Button
            android:id="@+id/btn_family"
            android:layout_width="230dp"
            android:layout_height="66dp"
            android:text="AdGuard Family&#10;(with Adult Filter)"
            android:textColor="#FFFFFF"
            android:textSize="14sp"
            android:textStyle="bold"
            android:background="@drawable/btn_selector"
            android:focusable="true"
            android:layout_marginEnd="18dp" />

        <Button
            android:id="@+id/btn_disable"
            android:layout_width="230dp"
            android:layout_height="66dp"
            android:text="Turn OFF&#10;(Default ISP DNS)"
            android:textColor="#FFFFFF"
            android:textSize="14sp"
            android:textStyle="bold"
            android:background="@drawable/btn_red_selector"
            android:focusable="true" />
    </LinearLayout>

</LinearLayout>
"""
with open(os.path.join(res_layout, "activity_main.xml"), "w", encoding="utf-8") as f:
    f.write(layout_content)

# 6. Generate Banner and Icon using PIL
banner = Image.new("RGB", (320, 180), color=(15, 23, 42))
b_draw = ImageDraw.Draw(banner)
b_draw.rectangle([10, 10, 310, 170], outline=(56, 189, 248), width=3)
b_draw.text((40, 60), "ADGUARD DNS", fill=(255, 255, 255))
b_draw.text((40, 95), "Ad-Blocking & Privacy", fill=(148, 163, 184))
banner.save(os.path.join(res_drawable, "banner.png"))

icon = Image.new("RGBA", (128, 128), color=(15, 23, 42, 255))
i_draw = ImageDraw.Draw(icon)
i_draw.rounded_rectangle([8, 8, 120, 120], radius=24, fill=(37, 99, 235), outline=(56, 189, 248), width=4)
i_draw.text((35, 50), "DNS", fill=(255, 255, 255))
icon.save(os.path.join(res_drawable, "ic_launcher.png"))

# 7. MainActivity.java
java_content = """package com.adguard.dnstoggle;

import android.app.Activity;
import android.os.Bundle;
import android.provider.Settings;
import android.view.View;
import android.widget.Button;
import android.widget.TextView;
import android.widget.Toast;

public class MainActivity extends Activity {
    private TextView tvStatus;
    private TextView tvDetails;
    private Button btnStandard;
    private Button btnFamily;
    private Button btnDisable;

    private static final String ADGUARD_STANDARD = "dns.adguard-dns.com";
    private static final String ADGUARD_FAMILY = "family.adguard-dns.com";

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);

        tvStatus = (TextView) findViewById(R.id.tv_status);
        tvDetails = (TextView) findViewById(R.id.tv_details);
        btnStandard = (Button) findViewById(R.id.btn_standard);
        btnFamily = (Button) findViewById(R.id.btn_family);
        btnDisable = (Button) findViewById(R.id.btn_disable);

        btnStandard.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                setDns("hostname", ADGUARD_STANDARD, "AdGuard Standard DNS Enabled!");
            }
        });

        btnFamily.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                setDns("hostname", ADGUARD_FAMILY, "AdGuard Family DNS Enabled!");
            }
        });

        btnDisable.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                setDns("off", "", "AdGuard DNS Disabled (Default ISP active)");
            }
        });

        updateStatus();
    }

    @Override
    protected void onResume() {
        super.onResume();
        updateStatus();
    }

    private void updateStatus() {
        try {
            String mode = Settings.Global.getString(getContentResolver(), "private_dns_mode");
            String specifier = Settings.Global.getString(getContentResolver(), "private_dns_specifier");

            if ("hostname".equalsIgnoreCase(mode) && specifier != null && specifier.length() > 0) {
                if (specifier.contains("family")) {
                    tvStatus.setText("STATUS: ACTIVE (AdGuard Family Protection)");
                    tvStatus.setTextColor(0xFF22C55E); // Bright Emerald Green
                } else {
                    tvStatus.setText("STATUS: ACTIVE (AdGuard DNS Protected)");
                    tvStatus.setTextColor(0xFF22C55E); // Bright Emerald Green
                }
                tvDetails.setText("Provider: " + specifier + "\\nAds, trackers and malicious domains are blocked system-wide via DoT.");
            } else if ("opportunistic".equalsIgnoreCase(mode)) {
                tvStatus.setText("STATUS: AUTOMATIC (Opportunistic DoT)");
                tvStatus.setTextColor(0xFFF59E0B); // Amber
                tvDetails.setText("Mode: automatic\\nUsing default network provider.");
            } else {
                tvStatus.setText("STATUS: DISABLED (Unprotected)");
                tvStatus.setTextColor(0xFFEF4444); // Red
                tvDetails.setText("Private DNS is OFF. Using standard ISP/router DNS without ad blocking.");
            }
        } catch (Exception e) {
            tvStatus.setText("Status Unknown");
            tvDetails.setText("Error reading settings: " + e.getMessage());
        }
    }

    private void setDns(String mode, String specifier, String toastMsg) {
        try {
            Settings.Global.putString(getContentResolver(), "private_dns_mode", mode);
            if (specifier != null && specifier.length() > 0) {
                Settings.Global.putString(getContentResolver(), "private_dns_specifier", specifier);
            }
            updateStatus();
            Toast.makeText(this, toastMsg, Toast.LENGTH_SHORT).show();
        } catch (SecurityException e) {
            Toast.makeText(this, "Permission required! Grant WRITE_SECURE_SETTINGS via ADB.", Toast.LENGTH_LONG).show();
            tvDetails.setText("Permission Required! Run this once via ADB:\\nadb shell pm grant com.adguard.dnstoggle android.permission.WRITE_SECURE_SETTINGS");
        } catch (Exception e) {
            Toast.makeText(this, "Error: " + e.getMessage(), Toast.LENGTH_SHORT).show();
        }
    }
}
"""
with open(os.path.join(src_dir, "MainActivity.java"), "w", encoding="utf-8") as f:
    f.write(java_content)

print("Source files generated successfully!")

# Build step
AAPT = r"C:\Users\adity\AppData\Local\Android\Sdk\build-tools\34.0.0\aapt.exe"
D8 = r"C:\Users\adity\AppData\Local\Android\Sdk\build-tools\34.0.0\d8.bat"
ZIPALIGN = r"C:\Users\adity\AppData\Local\Android\Sdk\build-tools\34.0.0\zipalign.exe"
APKSIGNER = r"C:\Users\adity\AppData\Local\Android\Sdk\build-tools\34.0.0\apksigner.bat"
ANDROID_JAR = r"C:\Users\adity\AppData\Local\Android\Sdk\platforms\android-34\android.jar"
KEYTOOL = r"C:\Program Files\Eclipse Adoptium\jdk-17.0.21.9-hotspot\bin\keytool.exe"
JAVAC = r"C:\Program Files\Eclipse Adoptium\jdk-17.0.21.9-hotspot\bin\javac.exe"

out_apk = r"D:\jio stb\AdGuardDNS.apk"

print("1. Running aapt to generate R.java...")
cmd_r = [AAPT, "package", "-m", "-J", os.path.join(project_dir, "src"),
         "-M", os.path.join(project_dir, "AndroidManifest.xml"),
         "-S", res_dir, "-I", ANDROID_JAR]
subprocess.check_call(cmd_r)

print("2. Compiling Java sources with javac...")
java_files = [os.path.join(src_dir, "MainActivity.java"), os.path.join(src_dir, "R.java")]
cmd_javac = [JAVAC, "-d", bin_dir, "-cp", ANDROID_JAR] + java_files
subprocess.check_call(cmd_javac)

print("3. Running d8 to create DEX...")
class_files = []
for root, dirs, files in os.walk(bin_dir):
    for file in files:
        if file.endswith(".class"):
            class_files.append(os.path.join(root, file))
cmd_d8 = [D8, "--output", bin_dir, "--min-api", "28"] + class_files
subprocess.check_call(cmd_d8, shell=True)

print("4. Packaging unaligned APK with aapt...")
unaligned_apk = os.path.join(bin_dir, "unaligned.apk")
if os.path.exists(unaligned_apk):
    os.remove(unaligned_apk)
cmd_pack = [AAPT, "package", "-F", unaligned_apk,
            "-M", os.path.join(project_dir, "AndroidManifest.xml"),
            "-S", res_dir, "-I", ANDROID_JAR]
subprocess.check_call(cmd_pack)

print("5. Adding classes.dex to APK...")
dex_file = os.path.join(bin_dir, "classes.dex")
with zipfile.ZipFile(unaligned_apk, "a") as z:
    z.write(dex_file, "classes.dex")

print("6. Zipalign APK...")
if os.path.exists(out_apk):
    os.remove(out_apk)
cmd_align = [ZIPALIGN, "-v", "-p", "4", unaligned_apk, out_apk]
subprocess.check_call(cmd_align)

print("7. Signing APK with apksigner...")
keystore = os.path.join(project_dir, "debug.keystore")
cmd_sign = [APKSIGNER, "sign", "--ks", keystore,
            "--ks-pass", "pass:android",
            "--ks-key-alias", "debug",
            "--key-pass", "pass:android", out_apk]
subprocess.check_call(cmd_sign, shell=True)

print("SUCCESS: Build v1.1 completed! Output ->", out_apk)
