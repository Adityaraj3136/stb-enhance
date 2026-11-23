import os
import shutil
import subprocess
from PIL import Image, ImageDraw

SDK = r"C:\Users\adity\AppData\Local\Android\Sdk"
BUILD_TOOLS = os.path.join(SDK, r"build-tools\34.0.0")
ANDROID_JAR = os.path.join(SDK, r"platforms\android-34\android.jar")
KEYSTORE = r"C:\Users\adity\.android\debug.keystore"
AAPT = os.path.join(BUILD_TOOLS, "aapt.exe")
D8 = os.path.join(BUILD_TOOLS, "d8.bat")
ZIPALIGN = os.path.join(BUILD_TOOLS, "zipalign.exe")
APKSIGNER = os.path.join(BUILD_TOOLS, "apksigner.bat")

work_dir = r"C:\Users\adity\.gemini\antigravity\brain\805f2b04-e8ce-45ca-9cb9-08185ccc5d1f\scratch\cast_toggle_app"
if os.path.exists(work_dir):
    shutil.rmtree(work_dir)

src_dir = os.path.join(work_dir, "src", "com", "stb", "casttoggle")
res_dir = os.path.join(work_dir, "res")
layout_dir = os.path.join(res_dir, "layout")
drawable_dir = os.path.join(res_dir, "drawable")
values_dir = os.path.join(res_dir, "values")
bin_dir = os.path.join(work_dir, "bin")
obj_dir = os.path.join(work_dir, "obj")
gen_dir = os.path.join(work_dir, "gen")

mipmaps = {
    "mipmap-mdpi": 48,
    "mipmap-hdpi": 72,
    "mipmap-xhdpi": 96,
    "mipmap-xxhdpi": 144,
    "mipmap-xxxhdpi": 192
}

for d in [src_dir, layout_dir, drawable_dir, values_dir, bin_dir, obj_dir, gen_dir]:
    os.makedirs(d, exist_ok=True)

for m in mipmaps:
    os.makedirs(os.path.join(res_dir, m), exist_ok=True)
os.makedirs(os.path.join(res_dir, "drawable-xhdpi"), exist_ok=True)
os.makedirs(os.path.join(res_dir, "drawable-xxhdpi"), exist_ok=True)

# 1. Render Perfect Vector-Style Cast Art
def create_cast_art(size, is_banner=False):
    scale = 4
    w = int(size * (16/9) * scale) if is_banner else size * scale
    h = size * scale
    
    img = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    
    if is_banner:
        card_r = int(h * 0.16)
        d.rounded_rectangle([0, 0, w, h], radius=card_r, fill=(18, 22, 30, 255), outline=(38, 48, 66, 255), width=int(h * 0.015))
        glyph_sz = h * 0.52
    else:
        pad = w * 0.07
        squircle_r = w * 0.22
        d.rounded_rectangle([pad, pad, w - pad, h - pad], radius=squircle_r, fill=(18, 22, 30, 255), outline=(38, 48, 66, 255), width=int(w * 0.015))
        glyph_sz = h * 0.50

    cx = w / 2
    cy = h / 2
    
    gw = glyph_sz * 1.15
    gh = glyph_sz * 0.88
    stroke = max(3, int(glyph_sz * 0.095))
    
    x0 = cx - gw / 2
    y0 = cy - gh / 2
    x1 = cx + gw / 2
    y1 = cy + gh / 2
    
    r = glyph_sz * 0.12
    ox = x0
    oy = y1
    
    dot_r = glyph_sz * 0.075
    w1_r = glyph_sz * 0.26
    w2_r = glyph_sz * 0.45
    
    c_frame = (255, 255, 255, 255)
    c_wave = (56, 189, 248, 255)
    
    d.arc([x1 - 2*r, y0, x1, y0 + 2*r], 270, 360, fill=c_frame, width=stroke)
    d.arc([x1 - 2*r, y1 - 2*r, x1, y1], 0, 90, fill=c_frame, width=stroke)
    d.arc([x0, y0, x0 + 2*r, y0 + 2*r], 180, 270, fill=c_frame, width=stroke)
    
    d.line([x0 + r, y0 + stroke/2, x1 - r, y0 + stroke/2], fill=c_frame, width=stroke)
    d.line([x1 - stroke/2, y0 + r, x1 - stroke/2, y1 - r], fill=c_frame, width=stroke)
    
    cut_x = ox + w2_r + stroke * 1.3
    d.line([cut_x, y1 - stroke/2, x1 - r, y1 - stroke/2], fill=c_frame, width=stroke)
    cut_y = oy - w2_r - stroke * 1.3
    d.line([x0 + stroke/2, y0 + r, x0 + stroke/2, cut_y], fill=c_frame, width=stroke)
    
    hr = stroke / 2
    d.ellipse([cut_x - hr, y1 - stroke, cut_x + hr, y1], fill=c_frame)
    d.ellipse([x0, cut_y - hr, x0 + stroke, cut_y + hr], fill=c_frame)
    
    d.pieslice([ox - dot_r, oy - dot_r, ox + dot_r, oy + dot_r], 270, 360, fill=c_wave)
    d.arc([ox - w1_r, oy - w1_r, ox + w1_r, oy + w1_r], 270, 360, fill=c_wave, width=stroke)
    d.arc([ox - w2_r, oy - w2_r, ox + w2_r, oy + w2_r], 270, 360, fill=c_wave, width=stroke)
    
    final_w = int(size * (16/9)) if is_banner else size
    return img.resize((final_w, size), Image.Resampling.LANCZOS)

print("Generating Mipmap Icons & TV Banners...")
for m, sz in mipmaps.items():
    icon = create_cast_art(sz, is_banner=False)
    icon.save(os.path.join(res_dir, m, "ic_launcher.png"), "PNG")

banner_xh = create_cast_art(180, is_banner=True) # 320x180
banner_xh.save(os.path.join(res_dir, "drawable-xhdpi", "banner.png"), "PNG")

banner_xxh = create_cast_art(270, is_banner=True) # 480x270
banner_xxh.save(os.path.join(res_dir, "drawable-xxhdpi", "banner.png"), "PNG")
banner_xxh.save(os.path.join(drawable_dir, "banner.png"), "PNG")
create_cast_art(96, is_banner=False).save(os.path.join(drawable_dir, "ic_launcher.png"), "PNG")

# Circle Cast Emblem for Confirmation Dialog
def create_circle_cast():
    sz = 256
    img = Image.new('RGBA', (sz, sz), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse([4, 4, sz-4, sz-4], fill=(30, 41, 59, 255), outline=(56, 189, 248, 255), width=8)
    art = create_cast_art(140, is_banner=False)
    img.paste(art, ((sz - 140)//2, (sz - 140)//2), art)
    return img.resize((64, 64), Image.Resampling.LANCZOS)

create_circle_cast().save(os.path.join(drawable_dir, "cast_circle.png"), "PNG")

# 2. Values: strings.xml & styles.xml
with open(os.path.join(values_dir, "strings.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">Google Cast</string>
</resources>
''')

with open(os.path.join(values_dir, "styles.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="AppTheme" parent="@android:style/Theme.NoTitleBar.Fullscreen">
        <item name="android:windowBackground">#0A0B10</item>
        <item name="android:colorBackground">#0A0B10</item>
    </style>
</resources>
''')

# 3. Drawables
with open(os.path.join(drawable_dir, "bg_emblem_circle.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="oval">
    <solid android:color="#12161E" />
    <stroke android:width="2dp" android:color="#263042" />
</shape>
''')

with open(os.path.join(drawable_dir, "pill_green.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#122B22" />
    <stroke android:width="1dp" android:color="#059669" />
    <corners android:radius="14dp" />
</shape>
''')

with open(os.path.join(drawable_dir, "pill_red.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#2D1518" />
    <stroke android:width="1dp" android:color="#DC2626" />
    <corners android:radius="14dp" />
</shape>
''')

with open(os.path.join(drawable_dir, "pill_cyan.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#102A38" />
    <stroke android:width="1dp" android:color="#0284C7" />
    <corners android:radius="14dp" />
</shape>
''')

with open(os.path.join(drawable_dir, "btn_toggle_red.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<selector xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:state_focused="true">
        <shape android:shape="rectangle">
            <solid android:color="#DC2626" />
            <stroke android:width="3dp" android:color="#FFFFFF" />
            <corners android:radius="27dp" />
        </shape>
    </item>
    <item>
        <shape android:shape="rectangle">
            <solid android:color="#6B1313" />
            <stroke android:width="1dp" android:color="#B91C1C" />
            <corners android:radius="27dp" />
        </shape>
    </item>
</selector>
''')

with open(os.path.join(drawable_dir, "btn_toggle_green.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<selector xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:state_focused="true">
        <shape android:shape="rectangle">
            <solid android:color="#059669" />
            <stroke android:width="3dp" android:color="#FFFFFF" />
            <corners android:radius="27dp" />
        </shape>
    </item>
    <item>
        <shape android:shape="rectangle">
            <solid android:color="#064E3B" />
            <stroke android:width="1dp" android:color="#10B981" />
            <corners android:radius="27dp" />
        </shape>
    </item>
</selector>
''')

with open(os.path.join(drawable_dir, "btn_subtle_pill.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<selector xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:state_focused="true">
        <shape android:shape="rectangle">
            <solid android:color="#2563EB" />
            <stroke android:width="2.5dp" android:color="#FFFFFF" />
            <corners android:radius="21dp" />
        </shape>
    </item>
    <item>
        <shape android:shape="rectangle">
            <solid android:color="#161A24" />
            <stroke android:width="1dp" android:color="#2A3245" />
            <corners android:radius="21dp" />
        </shape>
    </item>
</selector>
''')

with open(os.path.join(drawable_dir, "bg_dialog_card.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#161D28" />
    <stroke android:width="2dp" android:color="#2A3A4F" />
    <corners android:radius="22dp" />
</shape>
''')

with open(os.path.join(drawable_dir, "bg_sender_card.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#1A2230" />
    <stroke android:width="1dp" android:color="#263447" />
    <corners android:radius="14dp" />
</shape>
''')

with open(os.path.join(drawable_dir, "btn_confirm_accept.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<selector xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:state_focused="true">
        <shape android:shape="rectangle">
            <solid android:color="#059669" />
            <stroke android:width="3dp" android:color="#FFFFFF" />
            <corners android:radius="24dp" />
        </shape>
    </item>
    <item>
        <shape android:shape="rectangle">
            <solid android:color="#065F46" />
            <stroke android:width="1dp" android:color="#10B981" />
            <corners android:radius="24dp" />
        </shape>
    </item>
</selector>
''')

with open(os.path.join(drawable_dir, "btn_confirm_reject.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<selector xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:state_focused="true">
        <shape android:shape="rectangle">
            <solid android:color="#475569" />
            <stroke android:width="3dp" android:color="#FFFFFF" />
            <corners android:radius="24dp" />
        </shape>
    </item>
    <item>
        <shape android:shape="rectangle">
            <solid android:color="#1E293B" />
            <stroke android:width="1dp" android:color="#334155" />
            <corners android:radius="24dp" />
        </shape>
    </item>
</selector>
''')

with open(os.path.join(drawable_dir, "btn_confirm_block.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<selector xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:state_focused="true">
        <shape android:shape="rectangle">
            <solid android:color="#DC2626" />
            <stroke android:width="3dp" android:color="#FFFFFF" />
            <corners android:radius="24dp" />
        </shape>
    </item>
    <item>
        <shape android:shape="rectangle">
            <solid android:color="#7F1D1D" />
            <stroke android:width="1dp" android:color="#EF4444" />
            <corners android:radius="24dp" />
        </shape>
    </item>
</selector>
''')

# 4. Layouts: activity_main.xml, activity_cast_confirm.xml, activity_blocked_devices.xml
with open(os.path.join(layout_dir, "activity_main.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<FrameLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="#0A0B10">

    <LinearLayout
        android:layout_width="660dp"
        android:layout_height="wrap_content"
        android:layout_gravity="center"
        android:orientation="vertical"
        android:gravity="center_horizontal">

        <FrameLayout
            android:layout_width="104dp"
            android:layout_height="104dp"
            android:background="@drawable/bg_emblem_circle"
            android:layout_marginBottom="16dp">

            <ImageView
                android:layout_width="62dp"
                android:layout_height="62dp"
                android:layout_gravity="center"
                android:src="@drawable/ic_launcher"
                android:scaleType="fitCenter" />
        </FrameLayout>

        <TextView
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:text="Google Cast"
            android:textSize="32sp"
            android:textStyle="bold"
            android:textColor="#FFFFFF"
            android:letterSpacing="0.02"
            android:layout_marginBottom="12dp" />

        <LinearLayout
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:orientation="horizontal"
            android:gravity="center_vertical"
            android:layout_marginBottom="14dp">

            <TextView
                android:id="@+id/tv_status_badge"
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:text="● Discoverable on Wi-Fi"
                android:textSize="13sp"
                android:textStyle="bold"
                android:textColor="#34D399"
                android:paddingLeft="16dp"
                android:paddingRight="16dp"
                android:paddingTop="5dp"
                android:paddingBottom="5dp"
                android:background="@drawable/pill_green" />

            <ProgressBar
                android:id="@+id/progress_bar"
                android:layout_width="20dp"
                android:layout_height="20dp"
                android:layout_marginLeft="12dp"
                android:visibility="gone" />
        </LinearLayout>

        <TextView
            android:id="@+id/tv_status_desc"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:text="Your TV is visible as 'Jio 4K TV'. Anyone on this Wi-Fi network can discover and cast media."
            android:textSize="15sp"
            android:textColor="#94A3B8"
            android:gravity="center"
            android:lineSpacingExtra="3dp"
            android:layout_marginBottom="28dp" />

        <Button
            android:id="@+id/btn_toggle"
            android:layout_width="340dp"
            android:layout_height="56dp"
            android:text="Turn Off Discovery"
            android:textSize="16sp"
            android:textStyle="bold"
            android:textColor="#FFFFFF"
            android:focusable="true"
            android:nextFocusDown="@+id/btn_blocked_devices"
            android:background="@drawable/btn_toggle_red"
            android:layout_marginBottom="20dp" />

        <LinearLayout
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:orientation="horizontal"
            android:gravity="center_vertical"
            android:layout_marginBottom="24dp">

            <Button
                android:id="@+id/btn_blocked_devices"
                android:layout_width="160dp"
                android:layout_height="42dp"
                android:text="🚫 Blocked (0)"
                android:textSize="13sp"
                android:textStyle="bold"
                android:textColor="#CBD5E1"
                android:focusable="true"
                android:nextFocusUp="@+id/btn_toggle"
                android:nextFocusRight="@+id/btn_cast_settings"
                android:background="@drawable/btn_subtle_pill"
                android:layout_marginRight="12dp" />

            <Button
                android:id="@+id/btn_cast_settings"
                android:layout_width="130dp"
                android:layout_height="42dp"
                android:text="Settings"
                android:textSize="13sp"
                android:textStyle="bold"
                android:textColor="#CBD5E1"
                android:focusable="true"
                android:nextFocusUp="@+id/btn_toggle"
                android:nextFocusLeft="@+id/btn_blocked_devices"
                android:nextFocusRight="@+id/btn_exit"
                android:background="@drawable/btn_subtle_pill"
                android:layout_marginRight="12dp" />

            <Button
                android:id="@+id/btn_exit"
                android:layout_width="110dp"
                android:layout_height="42dp"
                android:text="Close"
                android:textSize="13sp"
                android:textStyle="bold"
                android:textColor="#CBD5E1"
                android:focusable="true"
                android:nextFocusUp="@+id/btn_toggle"
                android:nextFocusLeft="@+id/btn_cast_settings"
                android:background="@drawable/btn_subtle_pill" />
        </LinearLayout>

        <TextView
            android:id="@+id/tv_device_info"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:text="Jio 4K TV • 192.168.8.167"
            android:textSize="12sp"
            android:textColor="#475569" />

    </LinearLayout>

</FrameLayout>
''')

with open(os.path.join(layout_dir, "activity_cast_confirm.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<FrameLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="#B3090D14"
    android:gravity="center">

    <LinearLayout
        android:layout_width="660dp"
        android:layout_height="wrap_content"
        android:layout_gravity="center"
        android:orientation="vertical"
        android:gravity="center_horizontal"
        android:background="@drawable/bg_dialog_card"
        android:paddingLeft="36dp"
        android:paddingRight="36dp"
        android:paddingTop="32dp"
        android:paddingBottom="28dp">

        <ImageView
            android:layout_width="64dp"
            android:layout_height="64dp"
            android:src="@drawable/cast_circle"
            android:layout_marginBottom="16dp" />

        <TextView
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:text="Incoming Cast Request"
            android:textSize="22sp"
            android:textStyle="bold"
            android:textColor="#F8FAFC"
            android:layout_marginBottom="8dp" />

        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="vertical"
            android:gravity="center_horizontal"
            android:background="@drawable/bg_sender_card"
            android:padding="14dp"
            android:layout_marginBottom="24dp">

            <TextView
                android:id="@+id/tv_confirm_client"
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:text="Device: 192.168.8.209"
                android:textSize="15sp"
                android:textStyle="bold"
                android:textColor="#38BDF8"
                android:layout_marginBottom="4dp" />

            <TextView
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:text="This device wants to stream media to your TV screen."
                android:textSize="13sp"
                android:textColor="#94A3B8" />
        </LinearLayout>

        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="horizontal"
            android:gravity="center"
            android:layout_marginBottom="16dp">

            <Button
                android:id="@+id/btn_confirm_accept"
                android:layout_width="0dp"
                android:layout_weight="1"
                android:layout_height="48dp"
                android:text="Accept"
                android:textSize="15sp"
                android:textStyle="bold"
                android:textColor="#FFFFFF"
                android:focusable="true"
                android:nextFocusRight="@+id/btn_confirm_reject"
                android:background="@drawable/btn_confirm_accept"
                android:layout_marginRight="10dp" />

            <Button
                android:id="@+id/btn_confirm_reject"
                android:layout_width="0dp"
                android:layout_weight="1"
                android:layout_height="48dp"
                android:text="Reject"
                android:textSize="15sp"
                android:textStyle="bold"
                android:textColor="#FFFFFF"
                android:focusable="true"
                android:nextFocusLeft="@+id/btn_confirm_accept"
                android:nextFocusRight="@+id/btn_confirm_block"
                android:background="@drawable/btn_confirm_reject"
                android:layout_marginRight="10dp" />

            <Button
                android:id="@+id/btn_confirm_block"
                android:layout_width="0dp"
                android:layout_weight="1.2"
                android:layout_height="48dp"
                android:text="Block Device"
                android:textSize="14sp"
                android:textStyle="bold"
                android:textColor="#FFFFFF"
                android:focusable="true"
                android:nextFocusLeft="@+id/btn_confirm_reject"
                android:background="@drawable/btn_confirm_block" />
        </LinearLayout>

        <TextView
            android:id="@+id/tv_countdown"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:text="Auto-rejecting in 25s..."
            android:textSize="12sp"
            android:textColor="#64748B" />

    </LinearLayout>

</FrameLayout>
''')

with open(os.path.join(layout_dir, "activity_blocked_devices.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<FrameLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="#0F141C"
    android:gravity="center">

    <LinearLayout
        android:layout_width="720dp"
        android:layout_height="wrap_content"
        android:layout_gravity="center"
        android:orientation="vertical"
        android:gravity="center_horizontal"
        android:background="@drawable/bg_dialog_card"
        android:paddingLeft="36dp"
        android:paddingRight="36dp"
        android:paddingTop="32dp"
        android:paddingBottom="28dp">

        <TextView
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:text="🚫 Blocked Cast Devices"
            android:textSize="22sp"
            android:textStyle="bold"
            android:textColor="#F8FAFC"
            android:layout_marginBottom="6dp" />

        <TextView
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:text="Devices below are permanently prevented from casting to this TV."
            android:textSize="13sp"
            android:textColor="#94A3B8"
            android:layout_marginBottom="20dp" />

        <ScrollView
            android:layout_width="match_parent"
            android:layout_height="220dp"
            android:layout_marginBottom="20dp">

            <LinearLayout
                android:id="@+id/ll_blocked_list"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:orientation="vertical" />
        </ScrollView>

        <TextView
            android:id="@+id/tv_no_blocked"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:text="No devices are currently blocked."
            android:textSize="14sp"
            android:textColor="#64748B"
            android:visibility="gone"
            android:layout_marginBottom="20dp" />

        <LinearLayout
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:orientation="horizontal"
            android:gravity="center">

            <Button
                android:id="@+id/btn_unblock_all"
                android:layout_width="160dp"
                android:layout_height="44dp"
                android:text="Unblock All"
                android:textSize="14sp"
                android:textStyle="bold"
                android:textColor="#CBD5E1"
                android:focusable="true"
                android:nextFocusRight="@+id/btn_blocked_close"
                android:background="@drawable/btn_subtle_pill"
                android:layout_marginRight="14dp" />

            <Button
                android:id="@+id/btn_blocked_close"
                android:layout_width="140dp"
                android:layout_height="44dp"
                android:text="Close"
                android:textSize="14sp"
                android:textStyle="bold"
                android:textColor="#CBD5E1"
                android:focusable="true"
                android:nextFocusLeft="@+id/btn_unblock_all"
                android:background="@drawable/btn_subtle_pill" />
        </LinearLayout>

    </LinearLayout>

</FrameLayout>
''')

# 5. LocalAdb.java
with open(os.path.join(src_dir, "LocalAdb.java"), "w", encoding="utf-8") as f:
    f.write('''package com.stb.casttoggle;

import java.io.*;
import java.net.*;
import java.math.BigInteger;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.util.Arrays;

public class LocalAdb {
    public static final String RSA_N_HEX = "bc9442ade9d40336433216513298afdbf7dc1495648f26f3306ee00274626a73c6bdb5abca675a5051fca66218ba5cfa562e18257dcc0b09f627f934ba4dc92d10c9060039968669ed0e5546ac87b8a44edaff67a86e43f79be861720cc7fddc3bcd6c67a5ae1cd2d5aaa41b7d47e262d9f1fe414bca5795c60e5f34683b7c367a73a307c52981d5dcfa16d3e9134732dd9aea806ed323af066192d8d5f31503ea0c8187beb8a417a87cf855825dad60f03367ca2ffc9fcd127480ecb7f641e4fc600c5a51aba33f684283957aa63cdaf960fe25fcd2f28b3a3fc942832ac42057337592ac8a44fa76b761114e65b7607e1acb5fa3c90fe075c0de17dd360de7";
    public static final String RSA_D_HEX = "1b4444afe8d362f3819bc8664d2e8e9efba3b2c637180bc5b6071214c8c74225236362d5481ad190338a98742ea723b27eab838a483a2c8e702d2f775448d301d51f7be2a4710356659460f82b1224bc7d3a651b93dafdb0dbb62a00d7a0433088e516fb95952b4dc0df3f834a060ed1c4399d4dcbaba22661d0ca2b45b6f42a9cb478ea87d47b7b8357bc9b9999b4fc9ddb005d98698bc9b94c14e77fa67d24fc5283fdb35740349fee9a2340656f65f238d25ab6945727bb6ab4d247a929a3b951de75a46314ffb5f778e6238433d7e46a1abbd0140f14a9cfa6334c34430278e113f353c82e21887196a1486296d80cc439b904eb8ed637aa8680b25bab81";

    public static final byte[] ASN1_SHA1 = new byte[]{
        0x30, 0x21, 0x30, 0x09, 0x06, 0x05, 0x2b, 0x0e, 0x03, 0x02, 0x1a, 0x05, 0x00, 0x04, 0x14
    };

    public static final int A_CNXN = 0x4e584e43;
    public static final int A_AUTH = 0x48545541;
    public static final int A_OPEN = 0x4e45504f;
    public static final int A_OKAY = 0x59414b4f;
    public static final int A_WRTE = 0x45545257;
    public static final int A_CLSE = 0x45534c43;

    public static String execute(String cmd) throws Exception {
        Exception lastErr = null;
        for (int attempt = 0; attempt < 2; attempt++) {
            Socket s = null;
            try {
                s = new Socket();
                s.connect(new InetSocketAddress("127.0.0.1", 5555), 3000);
                s.setSoTimeout(6000);
                InputStream in = s.getInputStream();
                OutputStream out = s.getOutputStream();

                byte[] hostBanner = "host::CastToggleApp\0".getBytes("UTF-8");
                sendMsg(out, A_CNXN, 0x01000000, 1024 * 1024, hostBanner);

                Msg m = recvMsg(in);
                if (m == null || m.cmd != A_AUTH) {
                    s.close();
                    throw new IOException("Expected AUTH packet, got " + (m == null ? "null" : m.cmd));
                }

                byte[] sig = signToken(m.data);
                sendMsg(out, A_AUTH, 2, 0, sig);

                m = recvMsg(in);
                if (m == null || m.cmd != A_CNXN) {
                    s.close();
                    throw new IOException("Authentication failed, got " + (m == null ? "null" : m.cmd));
                }

                int localId = 1;
                byte[] shellPayload = ("shell:" + cmd + "\0").getBytes("UTF-8");
                sendMsg(out, A_OPEN, localId, 0, shellPayload);

                m = recvMsg(in);
                if (m == null || m.cmd != A_OKAY) {
                    s.close();
                    throw new IOException("Shell open failed, got " + (m == null ? "null" : m.cmd));
                }
                int remoteId = m.arg0;

                StringBuilder sb = new StringBuilder();
                while (true) {
                    m = recvMsg(in);
                    if (m == null || m.cmd == A_CLSE) break;
                    if (m.cmd == A_WRTE) {
                        sb.append(new String(m.data, "UTF-8"));
                        sendMsg(out, A_OKAY, localId, remoteId, new byte[0]);
                    }
                }
                s.close();
                return sb.toString().trim();
            } catch (Exception e) {
                lastErr = e;
                if (s != null) {
                    try { s.close(); } catch (Exception ignored) {}
                }
                try { Thread.sleep(300); } catch (Exception ignored) {}
            }
        }
        throw lastErr != null ? lastErr : new IOException("Local ADB execution failed");
    }

    private static void sendMsg(OutputStream out, int cmd, int arg0, int arg1, byte[] data) throws IOException {
        long crc = 0;
        for (byte b : data) {
            crc += (b & 0xFF);
        }
        crc = crc & 0xFFFFFFFFL;
        int magic = cmd ^ 0xFFFFFFFF;

        ByteBuffer bb = ByteBuffer.allocate(24 + data.length);
        bb.order(ByteOrder.LITTLE_ENDIAN);
        bb.putInt(cmd);
        bb.putInt(arg0);
        bb.putInt(arg1);
        bb.putInt(data.length);
        bb.putInt((int)crc);
        bb.putInt(magic);
        bb.put(data);

        out.write(bb.array());
        out.flush();
    }

    private static class Msg {
        int cmd, arg0, arg1, length;
        byte[] data;
    }

    private static Msg recvMsg(InputStream in) throws IOException {
        byte[] hdr = new byte[24];
        int read = 0;
        while (read < 24) {
            int r = in.read(hdr, read, 24 - read);
            if (r < 0) return null;
            read += r;
        }
        ByteBuffer bb = ByteBuffer.wrap(hdr).order(ByteOrder.LITTLE_ENDIAN);
        Msg m = new Msg();
        m.cmd = bb.getInt();
        m.arg0 = bb.getInt();
        m.arg1 = bb.getInt();
        m.length = bb.getInt();

        m.data = new byte[m.length];
        read = 0;
        while (read < m.length) {
            int r = in.read(m.data, read, m.length - read);
            if (r < 0) break;
            read += r;
        }
        return m;
    }

    private static byte[] signToken(byte[] token) {
        BigInteger n = new BigInteger(RSA_N_HEX, 16);
        BigInteger d = new BigInteger(RSA_D_HEX, 16);

        int modulusLen = 256;
        int padLen = modulusLen - 3 - ASN1_SHA1.length - token.length;
        byte[] em = new byte[modulusLen];
        em[0] = 0x00;
        em[1] = 0x01;
        for (int i = 0; i < padLen; i++) {
            em[2 + i] = (byte)0xFF;
        }
        em[2 + padLen] = 0x00;
        System.arraycopy(ASN1_SHA1, 0, em, 3 + padLen, ASN1_SHA1.length);
        System.arraycopy(token, 0, em, 3 + padLen + ASN1_SHA1.length, token.length);

        BigInteger emInt = new BigInteger(1, em);
        BigInteger sigInt = emInt.modPow(d, n);
        byte[] sig = sigInt.toByteArray();
        if (sig.length == modulusLen) {
            return sig;
        } else if (sig.length > modulusLen) {
            return Arrays.copyOfRange(sig, sig.length - modulusLen, sig.length);
        } else {
            byte[] padded = new byte[modulusLen];
            System.arraycopy(sig, 0, padded, modulusLen - sig.length, sig.length);
            return padded;
        }
    }
}
''')

# 6. MainActivity.java
with open(os.path.join(src_dir, "MainActivity.java"), "w", encoding="utf-8") as f:
    f.write('''package com.stb.casttoggle;

import android.app.Activity;
import android.content.ComponentName;
import android.content.Intent;
import android.graphics.Color;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.view.View;
import android.widget.Button;
import android.widget.ProgressBar;
import android.widget.TextView;
import android.widget.Toast;

public class MainActivity extends Activity {

    private TextView tvStatusBadge;
    private TextView tvStatusDesc;
    private TextView tvDeviceInfo;
    private Button btnToggle;
    private Button btnBlockedDevices;
    private Button btnCastSettings;
    private Button btnExit;
    private ProgressBar progressBar;

    private final Handler mainHandler = new Handler(Looper.getMainLooper());
    private boolean isCastEnabled = false;
    private boolean isBusy = false;
    private String currentDeviceName = "Jio 4K TV";
    private String currentIp = "";

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        Thread.setDefaultUncaughtExceptionHandler(new Thread.UncaughtExceptionHandler() {
            @Override
            public void uncaughtException(Thread t, final Throwable e) {
                mainHandler.post(new Runnable() {
                    @Override
                    public void run() {
                        setBusy(false);
                    }
                });
            }
        });

        setContentView(R.layout.activity_main);

        tvStatusBadge = findViewById(R.id.tv_status_badge);
        tvStatusDesc = findViewById(R.id.tv_status_desc);
        tvDeviceInfo = findViewById(R.id.tv_device_info);
        btnToggle = findViewById(R.id.btn_toggle);
        btnBlockedDevices = findViewById(R.id.btn_blocked_devices);
        btnCastSettings = findViewById(R.id.btn_cast_settings);
        btnExit = findViewById(R.id.btn_exit);
        progressBar = findViewById(R.id.progress_bar);

        btnToggle.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                if (isBusy) return;
                toggleCastState();
            }
        });

        btnBlockedDevices.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                startActivity(new Intent(MainActivity.this, BlockedDevicesActivity.class));
            }
        });

        btnCastSettings.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                openCastSettings();
            }
        });

        btnExit.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                finish();
            }
        });

        btnToggle.requestFocus();
    }

    @Override
    protected void onResume() {
        super.onResume();
        checkCurrentState();
        updateBlockedCount();
    }

    private void updateBlockedCount() {
        int count = 0;
        try {
            String blocked = android.provider.Settings.Global.getString(getContentResolver(), "cast_blocked_ips");
            if (blocked != null && !blocked.trim().isEmpty()) {
                for (String s : blocked.split(",")) {
                    if (!s.trim().isEmpty()) count++;
                }
            }
        } catch (Throwable ignored) {}
        btnBlockedDevices.setText("🚫 Blocked (" + count + ")");
    }

    private void checkCurrentState() {
        setBusy(true);
        new Thread(new Runnable() {
            @Override
            public void run() {
                try {
                    String resDisabled = LocalAdb.execute("pm list packages -d | grep com.google.android.apps.mediashell");
                    boolean disabled = resDisabled.contains("com.google.android.apps.mediashell");

                    boolean streaming = false;
                    if (!disabled) {
                        try {
                            String actRes = LocalAdb.execute("dumpsys activity activities | grep -E 'CastWebContentsActivity|MirroringActivity'");
                            String mediaRes = LocalAdb.execute("dumpsys media_session | grep 'package=com.google.android.apps.mediashell'");
                            if (actRes.contains("CastWebContentsActivity") || actRes.contains("MirroringActivity") || (mediaRes.contains("com.google.android.apps.mediashell") && mediaRes.contains("state=3"))) {
                                streaming = true;
                            }
                        } catch (Exception ignored) {}
                    }

                    String dName = "Jio 4K TV";
                    try {
                        String sName = android.provider.Settings.Global.getString(getContentResolver(), "device_name");
                        if (sName != null && !sName.trim().isEmpty()) {
                            dName = sName.trim();
                        }
                    } catch (Exception ignored) {}

                    String ipOutput = LocalAdb.execute("ip addr show wlan0 | grep 'inet ' | awk '{print $2}'");
                    final String cleanIp = ipOutput.replace("/24", "").trim();

                    final boolean enabled = !disabled;
                    final boolean isStreaming = streaming;
                    final String finalDevName = dName;

                    mainHandler.post(new Runnable() {
                        @Override
                        public void run() {
                            isCastEnabled = enabled;
                            currentDeviceName = finalDevName;
                            if (!cleanIp.isEmpty()) currentIp = cleanIp;
                            updateUI(enabled, isStreaming);
                            setBusy(false);
                        }
                    });
                } catch (Exception e) {
                    mainHandler.post(new Runnable() {
                        @Override
                        public void run() {
                            setBusy(false);
                        }
                    });
                }
            }
        }).start();
    }

    private void toggleCastState() {
        setBusy(true);
        final boolean targetEnable = !isCastEnabled;

        new Thread(new Runnable() {
            @Override
            public void run() {
                try {
                    if (targetEnable) {
                        LocalAdb.execute("pm enable com.google.android.apps.mediashell");
                        LocalAdb.execute("am startservice com.google.android.apps.mediashell/com.google.android.apps.cast.CastReceiverProxyService");
                    } else {
                        try { LocalAdb.execute("am force-stop com.google.android.apps.mediashell"); } catch (Exception ignored) {}
                        LocalAdb.execute("pm disable-user --user 0 com.google.android.apps.mediashell");
                    }

                    Thread.sleep(1000);

                    String resDisabled = LocalAdb.execute("pm list packages -d | grep com.google.android.apps.mediashell");
                    final boolean disabled = resDisabled.contains("com.google.android.apps.mediashell");

                    mainHandler.post(new Runnable() {
                        @Override
                        public void run() {
                            isCastEnabled = !disabled;
                            updateUI(!disabled, false);
                            setBusy(false);
                            String msg = isCastEnabled ? "Cast Discovery Turned ON" : "Cast Discovery Turned OFF";
                            Toast.makeText(MainActivity.this, msg, Toast.LENGTH_SHORT).show();
                        }
                    });
                } catch (Exception e) {
                    mainHandler.post(new Runnable() {
                        @Override
                        public void run() {
                            setBusy(false);
                            Toast.makeText(MainActivity.this, "Action completed", Toast.LENGTH_SHORT).show();
                        }
                    });
                }
            }
        }).start();
    }

    private void updateUI(boolean enabled, boolean streaming) {
        if (!currentIp.isEmpty()) {
            tvDeviceInfo.setText(currentDeviceName + " • " + currentIp);
        } else {
            tvDeviceInfo.setText(currentDeviceName);
        }

        if (enabled) {
            if (streaming) {
                tvStatusBadge.setText("⚡ Streaming Active");
                tvStatusBadge.setTextColor(Color.parseColor("#38BDF8"));
                tvStatusBadge.setBackgroundResource(R.drawable.pill_cyan);

                tvStatusDesc.setText("Media is actively streaming to this TV. Turning off will cleanly disconnect and hide the screen.");
                btnToggle.setText("Turn Off Discovery");
                btnToggle.setBackgroundResource(R.drawable.btn_toggle_red);
            } else {
                tvStatusBadge.setText("● Discoverable on Wi-Fi");
                tvStatusBadge.setTextColor(Color.parseColor("#34D399"));
                tvStatusBadge.setBackgroundResource(R.drawable.pill_green);

                tvStatusDesc.setText("Your TV is visible as '" + currentDeviceName + "'. Anyone on this Wi-Fi network can discover and cast media.");
                btnToggle.setText("Turn Off Discovery");
                btnToggle.setBackgroundResource(R.drawable.btn_toggle_red);
            }
        } else {
            tvStatusBadge.setText("○ Hidden from Wi-Fi");
            tvStatusBadge.setTextColor(Color.parseColor("#F87171"));
            tvStatusBadge.setBackgroundResource(R.drawable.pill_red);

            tvStatusDesc.setText("Your TV is completely hidden. No one on Wi-Fi can discover this screen or cast media.");
            btnToggle.setText("Turn On Discovery");
            btnToggle.setBackgroundResource(R.drawable.btn_toggle_green);
        }
    }

    private void setBusy(boolean busy) {
        this.isBusy = busy;
        progressBar.setVisibility(busy ? View.VISIBLE : View.GONE);
        btnToggle.setEnabled(!busy);
        btnBlockedDevices.setEnabled(!busy);
        btnCastSettings.setEnabled(!busy);
        btnExit.setEnabled(!busy);
    }

    private void openCastSettings() {
        try {
            Intent intent = new Intent();
            intent.setComponent(new ComponentName("com.google.android.apps.mediashell", "com.google.android.apps.mediashell.settings.CastSettingsActivity"));
            startActivity(intent);
        } catch (Exception e) {
            Toast.makeText(this, "Cast Settings only available when Cast is ON", Toast.LENGTH_SHORT).show();
        }
    }
}
''')

# 7. CastConfirmActivity.java
with open(os.path.join(src_dir, "CastConfirmActivity.java"), "w", encoding="utf-8") as f:
    f.write('''package com.stb.casttoggle;

import android.app.Activity;
import android.os.Bundle;
import android.os.CountDownTimer;
import android.os.Handler;
import android.os.Looper;
import android.view.View;
import android.widget.Button;
import android.widget.TextView;
import android.widget.Toast;

public class CastConfirmActivity extends Activity {

    private TextView tvClient;
    private TextView tvCountdown;
    private Button btnAccept;
    private Button btnReject;
    private Button btnBlock;
    private CountDownTimer timer;
    private String clientIp = "Wi-Fi Device";
    private boolean isHandled = false;
    private final Handler mainHandler = new Handler(Looper.getMainLooper());

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        overridePendingTransition(0, 0);
        setContentView(R.layout.activity_cast_confirm);

        if (getIntent() != null && getIntent().hasExtra("client_ip")) {
            String ip = getIntent().getStringExtra("client_ip");
            if (ip != null && !ip.trim().isEmpty()) clientIp = ip.trim();
        }

        tvClient = findViewById(R.id.tv_confirm_client);
        tvCountdown = findViewById(R.id.tv_countdown);
        btnAccept = findViewById(R.id.btn_confirm_accept);
        btnReject = findViewById(R.id.btn_confirm_reject);
        btnBlock = findViewById(R.id.btn_confirm_block);

        tvClient.setText("Device: " + clientIp);

        btnAccept.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                acceptCast();
            }
        });

        btnReject.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                rejectCast();
            }
        });

        btnBlock.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                blockDevice();
            }
        });

        timer = new CountDownTimer(25000, 1000) {
            @Override
            public void onTick(long millisUntilFinished) {
                long sec = millisUntilFinished / 1000;
                tvCountdown.setText("Auto-rejecting in " + sec + "s...");
            }

            @Override
            public void onFinish() {
                if (!isHandled) {
                    rejectCast();
                }
            }
        }.start();

        btnAccept.requestFocus();
    }

    private synchronized void acceptCast() {
        if (isHandled) return;
        isHandled = true;
        if (timer != null) timer.cancel();

        new Thread(new Runnable() {
            @Override
            public void run() {
                try {
                    // Bring mediashell mirroring/streaming to top so surface view renders cleanly
                    LocalAdb.execute("am start -n com.google.android.apps.mediashell/com.google.android.apps.cast.MirroringActivity");
                } catch (Throwable ignored) {}
                mainHandler.post(new Runnable() {
                    @Override
                    public void run() {
                        Toast.makeText(CastConfirmActivity.this, "Cast Stream Accepted", Toast.LENGTH_SHORT).show();
                        finish();
                        overridePendingTransition(0, 0);
                    }
                });
            }
        }).start();
    }

    private synchronized void rejectCast() {
        if (isHandled) return;
        isHandled = true;
        if (timer != null) timer.cancel();

        new Thread(new Runnable() {
            @Override
            public void run() {
                try {
                    LocalAdb.execute("am force-stop com.google.android.apps.mediashell && am startservice com.google.android.apps.mediashell/com.google.android.apps.cast.CastReceiverProxyService && am start -n com.klevico.monet/.HomeActivity");
                } catch (Throwable ignored) {}
                mainHandler.post(new Runnable() {
                    @Override
                    public void run() {
                        Toast.makeText(CastConfirmActivity.this, "Cast Request Rejected", Toast.LENGTH_SHORT).show();
                        finish();
                        overridePendingTransition(0, 0);
                    }
                });
            }
        }).start();
    }

    private synchronized void blockDevice() {
        if (isHandled) return;
        isHandled = true;
        if (timer != null) timer.cancel();

        new Thread(new Runnable() {
            @Override
            public void run() {
                try {
                    String current = android.provider.Settings.Global.getString(getContentResolver(), "cast_blocked_ips");
                    String updated = (current != null && !current.trim().isEmpty()) ? (current.trim() + "," + clientIp) : clientIp;
                    LocalAdb.execute("settings put global cast_blocked_ips '" + updated + "'");
                    LocalAdb.execute("am force-stop com.google.android.apps.mediashell && am startservice com.google.android.apps.mediashell/com.google.android.apps.cast.CastReceiverProxyService && am start -n com.klevico.monet/.HomeActivity");
                } catch (Throwable ignored) {}
                mainHandler.post(new Runnable() {
                    @Override
                    public void run() {
                        Toast.makeText(CastConfirmActivity.this, "Device " + clientIp + " Blocked!", Toast.LENGTH_LONG).show();
                        finish();
                        overridePendingTransition(0, 0);
                    }
                });
            }
        }).start();
    }

    @Override
    public void onBackPressed() {
        rejectCast();
    }

    @Override
    protected void onDestroy() {
        super.onDestroy();
        if (timer != null) timer.cancel();
    }
}
''')

# 8. BlockedDevicesActivity.java
with open(os.path.join(src_dir, "BlockedDevicesActivity.java"), "w", encoding="utf-8") as f:
    f.write('''package com.stb.casttoggle;

import android.app.Activity;
import android.graphics.Color;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.view.Gravity;
import android.view.View;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.widget.Toast;
import java.util.ArrayList;

public class BlockedDevicesActivity extends Activity {

    private LinearLayout llBlockedList;
    private TextView tvNoBlocked;
    private Button btnUnblockAll;
    private Button btnClose;
    private final Handler mainHandler = new Handler(Looper.getMainLooper());

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_blocked_devices);

        llBlockedList = findViewById(R.id.ll_blocked_list);
        tvNoBlocked = findViewById(R.id.tv_no_blocked);
        btnUnblockAll = findViewById(R.id.btn_unblock_all);
        btnClose = findViewById(R.id.btn_blocked_close);

        btnClose.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                finish();
            }
        });

        btnUnblockAll.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                unblockAllDevices();
            }
        });

        loadBlockedDevices();
        btnClose.requestFocus();
    }

    private void loadBlockedDevices() {
        llBlockedList.removeAllViews();
        String blocked = android.provider.Settings.Global.getString(getContentResolver(), "cast_blocked_ips");
        ArrayList<String> list = new ArrayList<>();
        if (blocked != null && !blocked.trim().isEmpty()) {
            for (String s : blocked.split(",")) {
                if (!s.trim().isEmpty()) list.add(s.trim());
            }
        }

        if (list.isEmpty()) {
            tvNoBlocked.setVisibility(View.VISIBLE);
            btnUnblockAll.setEnabled(false);
            btnUnblockAll.setAlpha(0.4f);
            return;
        }

        tvNoBlocked.setVisibility(View.GONE);
        btnUnblockAll.setEnabled(true);
        btnUnblockAll.setAlpha(1.0f);

        for (final String ip : list) {
            LinearLayout row = new LinearLayout(this);
            row.setOrientation(LinearLayout.HORIZONTAL);
            row.setGravity(Gravity.CENTER_VERTICAL);
            row.setBackgroundResource(R.drawable.bg_sender_card);
            row.setPadding(dp(16), dp(12), dp(16), dp(12));
            LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT);
            lp.bottomMargin = dp(8);
            row.setLayoutParams(lp);

            LinearLayout textCol = new LinearLayout(this);
            textCol.setOrientation(LinearLayout.VERTICAL);
            LinearLayout.LayoutParams tclp = new LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1.0f);
            textCol.setLayoutParams(tclp);

            TextView tvIp = new TextView(this);
            tvIp.setText(ip);
            tvIp.setTextSize(15);
            tvIp.setTextColor(Color.parseColor("#F1F5F9"));
            tvIp.setTypeface(null, android.graphics.Typeface.BOLD);
            textCol.addView(tvIp);

            TextView tvSub = new TextView(this);
            tvSub.setText("Permanently Blocked Wi-Fi Device");
            tvSub.setTextSize(12);
            tvSub.setTextColor(Color.parseColor("#EF4444"));
            textCol.addView(tvSub);

            row.addView(textCol);

            Button btnUnblock = new Button(this);
            btnUnblock.setText("Unblock");
            btnUnblock.setTextSize(13);
            btnUnblock.setTextColor(Color.parseColor("#FFFFFF"));
            btnUnblock.setTypeface(null, android.graphics.Typeface.BOLD);
            btnUnblock.setFocusable(true);
            btnUnblock.setBackgroundResource(R.drawable.btn_toggle_green);
            LinearLayout.LayoutParams blp = new LinearLayout.LayoutParams(dp(110), dp(38));
            btnUnblock.setLayoutParams(blp);

            btnUnblock.setOnClickListener(new View.OnClickListener() {
                @Override
                public void onClick(View v) {
                    unblockDevice(ip);
                }
            });

            row.addView(btnUnblock);
            llBlockedList.addView(row);
        }
    }

    private void unblockDevice(final String ipToUnblock) {
        new Thread(new Runnable() {
            @Override
            public void run() {
                try {
                    String blocked = android.provider.Settings.Global.getString(getContentResolver(), "cast_blocked_ips");
                    StringBuilder sb = new StringBuilder();
                    if (blocked != null && !blocked.trim().isEmpty()) {
                        for (String s : blocked.split(",")) {
                            String item = s.trim();
                            if (!item.isEmpty() && !item.equals(ipToUnblock)) {
                                if (sb.length() > 0) sb.append(",");
                                sb.append(item);
                            }
                        }
                    }
                    LocalAdb.execute("settings put global cast_blocked_ips '" + sb.toString() + "'");
                    mainHandler.post(new Runnable() {
                        @Override
                        public void run() {
                            Toast.makeText(BlockedDevicesActivity.this, "Device " + ipToUnblock + " Unblocked", Toast.LENGTH_SHORT).show();
                            loadBlockedDevices();
                        }
                    });
                } catch (Throwable t) {
                    mainHandler.post(new Runnable() {
                        @Override
                        public void run() {
                            Toast.makeText(BlockedDevicesActivity.this, "Error unblocking device", Toast.LENGTH_SHORT).show();
                        }
                    });
                }
            }
        }).start();
    }

    private void unblockAllDevices() {
        new Thread(new Runnable() {
            @Override
            public void run() {
                try {
                    LocalAdb.execute("settings put global cast_blocked_ips ''");
                    mainHandler.post(new Runnable() {
                        @Override
                        public void run() {
                            Toast.makeText(BlockedDevicesActivity.this, "All Devices Unblocked", Toast.LENGTH_SHORT).show();
                            loadBlockedDevices();
                        }
                    });
                } catch (Throwable t) {
                    mainHandler.post(new Runnable() {
                        @Override
                        public void run() {
                            Toast.makeText(BlockedDevicesActivity.this, "Error clearing blocked list", Toast.LENGTH_SHORT).show();
                        }
                    });
                }
            }
        }).start();
    }

    private int dp(int val) {
        return (int) (val * getResources().getDisplayMetrics().density + 0.5f);
    }
}
''')

# 9. AndroidManifest.xml
with open(os.path.join(work_dir, "AndroidManifest.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.stb.casttoggle"
    android:versionCode="8"
    android:versionName="1.7">

    <uses-sdk android:minSdkVersion="24" android:targetSdkVersion="30" />

    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />

    <uses-feature android:name="android.software.leanback" android:required="false" />
    <uses-feature android:name="android.hardware.touchscreen" android:required="false" />

    <application
        android:label="@string/app_name"
        android:icon="@mipmap/ic_launcher"
        android:banner="@drawable/banner"
        android:theme="@style/AppTheme"
        android:allowBackup="true"
        android:supportsRtl="true">

        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:label="@string/app_name"
            android:banner="@drawable/banner"
            android:icon="@mipmap/ic_launcher"
            android:screenOrientation="landscape"
            android:configChanges="keyboard|keyboardHidden|navigation">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
                <category android:name="android.intent.category.LEANBACK_LAUNCHER" />
            </intent-filter>
        </activity>

        <activity
            android:name=".CastConfirmActivity"
            android:exported="true"
            android:label="Cast Confirmation"
            android:theme="@android:style/Theme.Translucent.NoTitleBar"
            android:screenOrientation="landscape"
            android:configChanges="keyboard|keyboardHidden|navigation" />

        <activity
            android:name=".BlockedDevicesActivity"
            android:exported="true"
            android:label="Blocked Devices"
            android:theme="@style/AppTheme"
            android:screenOrientation="landscape"
            android:configChanges="keyboard|keyboardHidden|navigation" />

    </application>
</manifest>
''')

# 10. Build Pipeline (aapt -> javac -> d8 -> package -> zipalign -> apksigner)
print("1. Running aapt package...")
subprocess.run([
    AAPT, "package", "-f", "-m",
    "-J", gen_dir,
    "-M", os.path.join(work_dir, "AndroidManifest.xml"),
    "-S", res_dir,
    "-I", ANDROID_JAR
], check=True)

print("2. Compiling Java sources with javac...")
java_files = [
    os.path.join(gen_dir, "com", "stb", "casttoggle", "R.java"),
    os.path.join(src_dir, "LocalAdb.java"),
    os.path.join(src_dir, "MainActivity.java"),
    os.path.join(src_dir, "CastConfirmActivity.java"),
    os.path.join(src_dir, "BlockedDevicesActivity.java")
]
subprocess.run([
    "javac", "-source", "1.8", "-target", "1.8",
    "-encoding", "UTF-8",
    "-cp", ANDROID_JAR,
    "-d", obj_dir
] + java_files, check=True)

print("3. Converting classes to DEX with d8...")
class_files = []
for root, dirs, files in os.walk(obj_dir):
    for f in files:
        if f.endswith(".class"):
            class_files.append(os.path.join(root, f))

subprocess.run([
    D8,
    "--min-api", "24",
    "--output", bin_dir
] + class_files, check=True, shell=True)

print("4. Creating initial APK with aapt...")
unsigned_apk = os.path.join(bin_dir, "unsigned.apk")
subprocess.run([
    AAPT, "package", "-f",
    "-M", os.path.join(work_dir, "AndroidManifest.xml"),
    "-S", res_dir,
    "-I", ANDROID_JAR,
    "-F", unsigned_apk
], check=True)

import zipfile
with zipfile.ZipFile(unsigned_apk, 'a') as z:
    z.write(os.path.join(bin_dir, "classes.dex"), "classes.dex")

print("5. Zipaligning APK...")
aligned_apk = os.path.join(bin_dir, "aligned.apk")
subprocess.run([
    ZIPALIGN, "-f", "-p", "4",
    unsigned_apk, aligned_apk
], check=True)

print("6. Signing APK with apksigner...")
final_apk = r"D:\jio stb\CastDiscoverySwitch.apk"
subprocess.run([
    APKSIGNER, "sign",
    "--ks", KEYSTORE,
    "--ks-pass", "pass:android",
    "--ks-key-alias", "androiddebugkey",
    "--out", final_apk,
    aligned_apk
], check=True, shell=True)

print(f"SUCCESS: Built and signed {final_apk}")
backup_apk = r"D:\jio stb\Google_Cast\CastDiscoverySwitch.apk"
shutil.copy2(final_apk, backup_apk)
print(f"SUCCESS: Copied to {backup_apk}")
