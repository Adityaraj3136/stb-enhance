import os
import subprocess
import shutil
from PIL import Image, ImageDraw, ImageFont, ImageFilter

SDK = r"C:\Users\adity\AppData\Local\Android\Sdk"
BUILD_TOOLS = os.path.join(SDK, r"build-tools\34.0.0")
ANDROID_JAR = os.path.join(SDK, r"platforms\android-34\android.jar")
KEYSTORE = r"D:\jio stb\AdGuardToggleApp\debug.keystore"
AAPT = os.path.join(BUILD_TOOLS, "aapt.exe")
D8 = os.path.join(BUILD_TOOLS, "d8.bat")
ZIPALIGN = os.path.join(BUILD_TOOLS, "zipalign.exe")
APKSIGNER = os.path.join(BUILD_TOOLS, "apksigner.bat")

OUTPUT_DIR = r"D:\jio stb"
work_dir = os.path.join(OUTPUT_DIR, "build_adguard_tmp")
if os.path.exists(work_dir):
    shutil.rmtree(work_dir)
os.makedirs(work_dir)

src_dir = os.path.join(work_dir, "src", "com", "adguard", "dnstoggle")
os.makedirs(src_dir)
res_dir = os.path.join(work_dir, "res")
drawable_dir = os.path.join(res_dir, "drawable")
layout_dir = os.path.join(res_dir, "layout")
values_dir = os.path.join(res_dir, "values")
os.makedirs(drawable_dir)
os.makedirs(layout_dir)
os.makedirs(values_dir)

print("[1/7] Generating high-resolution App Icon and Leanback Banner...")

def create_adguard_art(size, is_banner=False):
    scale = 4
    w = int(size * (16/9) * scale) if is_banner else size * scale
    h = size * scale
    
    img = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    
    # Background: Same dark titanium/slate as Google Cast card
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
    
    sw = glyph_sz * 0.88
    sh = glyph_sz
    
    top_y = cy - sh * 0.48
    shoulder_y = top_y + sh * 0.16
    waist_y = cy + sh * 0.06
    bottom_y = cy + sh * 0.48
    
    left_x = cx - sw / 2
    right_x = cx + sw / 2
    
    left_poly = [
        (cx, top_y),
        (left_x, shoulder_y),
        (left_x, waist_y),
        (cx, bottom_y)
    ]
    
    right_poly = [
        (cx, top_y),
        (right_x, shoulder_y),
        (right_x, waist_y),
        (cx, bottom_y)
    ]
    
    full_shield = [
        (cx, top_y),
        (left_x, shoulder_y),
        (left_x, waist_y),
        (cx, bottom_y),
        (right_x, waist_y),
        (right_x, shoulder_y)
    ]
    
    glow = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.polygon(full_shield, fill=(16, 185, 129, 90))
    glow = glow.filter(ImageFilter.GaussianBlur(int(glyph_sz * 0.12)))
    img.alpha_composite(glow)
    
    c_left = (16, 185, 129, 255)   # #10B981 Emerald
    c_right = (6, 182, 212, 255)   # #06B6D4 Cyan
    
    d.polygon(left_poly, fill=c_left)
    d.polygon(right_poly, fill=c_right)
    
    d.line([(cx, top_y), (cx, bottom_y)], fill=(255, 255, 255, 140), width=max(2, int(glyph_sz * 0.016)))
    d.polygon(full_shield, outline=(255, 255, 255, 230), width=max(3, int(glyph_sz * 0.024)))
    
    chk_start = (cx - sw * 0.22, cy - sh * 0.02)
    chk_mid = (cx - sw * 0.05, cy + sh * 0.15)
    chk_end = (cx + sw * 0.25, cy - sh * 0.16)
    
    chk_stroke = max(4, int(glyph_sz * 0.092))
    hr = chk_stroke / 2
    
    d.line([chk_start, chk_mid], fill=(255, 255, 255, 255), width=chk_stroke)
    d.line([chk_mid, chk_end], fill=(255, 255, 255, 255), width=chk_stroke)
    
    d.ellipse([chk_start[0]-hr, chk_start[1]-hr, chk_start[0]+hr, chk_start[1]+hr], fill=(255, 255, 255, 255))
    d.ellipse([chk_mid[0]-hr, chk_mid[1]-hr, chk_mid[0]+hr, chk_mid[1]+hr], fill=(255, 255, 255, 255))
    d.ellipse([chk_end[0]-hr, chk_end[1]-hr, chk_end[0]+hr, chk_end[1]+hr], fill=(255, 255, 255, 255))
    
    final_w = int(size * (16/9)) if is_banner else size
    return img.resize((final_w, size), Image.Resampling.LANCZOS)

def generate_icon(path):
    icon = create_adguard_art(512, False)
    icon.save(path, 'PNG')

def generate_banner(path):
    banner = create_adguard_art(360, True)
    banner.save(path, 'PNG')

generate_icon(os.path.join(drawable_dir, "ic_launcher.png"))
generate_banner(os.path.join(drawable_dir, "banner.png"))

shutil.copyfile(os.path.join(drawable_dir, "ic_launcher.png"), os.path.join(OUTPUT_DIR, "AdGuardToggleApp", "res", "drawable", "ic_launcher.png"))
shutil.copyfile(os.path.join(drawable_dir, "banner.png"), os.path.join(OUTPUT_DIR, "AdGuardToggleApp", "res", "drawable", "banner.png"))

print("[2/7] Generating UI XML layouts, cards, and styles...")

# hero_card_bg.xml
with open(os.path.join(drawable_dir, "hero_card_bg.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#10192A" />
    <corners android:radius="16dp" />
    <stroke android:width="2dp" android:color="#26344E" />
</shape>
''')

# hostname_badge_bg.xml
with open(os.path.join(drawable_dir, "hostname_badge_bg.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#0A101D" />
    <corners android:radius="8dp" />
    <stroke android:width="1dp" android:color="#1E2B42" />
</shape>
''')

# badge_active_pill.xml
with open(os.path.join(drawable_dir, "badge_active_pill.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#064E3B" />
    <corners android:radius="6dp" />
    <stroke android:width="1dp" android:color="#10B981" />
</shape>
''')

# Brand pill tags
with open(os.path.join(drawable_dir, "tag_adguard.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#064E3B" />
    <corners android:radius="5dp" />
    <stroke android:width="1dp" android:color="#10B981" />
</shape>
''')

with open(os.path.join(drawable_dir, "tag_family.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#4C1D95" />
    <corners android:radius="5dp" />
    <stroke android:width="1dp" android:color="#A855F7" />
</shape>
''')

with open(os.path.join(drawable_dir, "tag_cloudflare.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#7C2D12" />
    <corners android:radius="5dp" />
    <stroke android:width="1dp" android:color="#F97316" />
</shape>
''')

with open(os.path.join(drawable_dir, "tag_cf_sec.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#164E63" />
    <corners android:radius="5dp" />
    <stroke android:width="1dp" android:color="#06B6D4" />
</shape>
''')

with open(os.path.join(drawable_dir, "tag_google.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#1E3A8A" />
    <corners android:radius="5dp" />
    <stroke android:width="1dp" android:color="#3B82F6" />
</shape>
''')

with open(os.path.join(drawable_dir, "tag_quad9.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#881337" />
    <corners android:radius="5dp" />
    <stroke android:width="1dp" android:color="#F43F5E" />
</shape>
''')

# card_selector.xml (For Leanback provider cards)
with open(os.path.join(drawable_dir, "card_selector.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<selector xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:state_focused="true">
        <shape android:shape="rectangle">
            <solid android:color="#1E3A8A" />
            <corners android:radius="14dp" />
            <stroke android:width="3dp" android:color="#38BDF8" />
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
            <solid android:color="#141E30" />
            <corners android:radius="14dp" />
            <stroke android:width="1.5dp" android:color="#26344B" />
        </shape>
    </item>
</selector>
''')

# card_amber_selector.xml (For Automatic mode card)
with open(os.path.join(drawable_dir, "card_amber_selector.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<selector xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:state_focused="true">
        <shape android:shape="rectangle">
            <solid android:color="#B45309" />
            <corners android:radius="14dp" />
            <stroke android:width="3dp" android:color="#FBBF24" />
        </shape>
    </item>
    <item android:state_pressed="true">
        <shape android:shape="rectangle">
            <solid android:color="#92400E" />
            <corners android:radius="14dp" />
        </shape>
    </item>
    <item>
        <shape android:shape="rectangle">
            <solid android:color="#141E30" />
            <corners android:radius="14dp" />
            <stroke android:width="1.5dp" android:color="#4A3419" />
        </shape>
    </item>
</selector>
''')

# card_red_selector.xml (For Turn OFF card)
with open(os.path.join(drawable_dir, "card_red_selector.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<selector xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:state_focused="true">
        <shape android:shape="rectangle">
            <solid android:color="#B91C1C" />
            <corners android:radius="14dp" />
            <stroke android:width="3dp" android:color="#F87171" />
        </shape>
    </item>
    <item android:state_pressed="true">
        <shape android:shape="rectangle">
            <solid android:color="#991B1B" />
            <corners android:radius="14dp" />
        </shape>
    </item>
    <item>
        <shape android:shape="rectangle">
            <solid android:color="#141E30" />
            <corners android:radius="14dp" />
            <stroke android:width="1.5dp" android:color="#4A1D24" />
        </shape>
    </item>
</selector>
''')

# styles.xml
with open(os.path.join(values_dir, "styles.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="AppTheme" parent="@android:style/Theme.NoTitleBar.Fullscreen">
        <item name="android:windowBackground">#090E1A</item>
    </style>
</resources>
''')

# strings.xml
with open(os.path.join(values_dir, "strings.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">AdGuard DNS</string>
</resources>
''')

# activity_main.xml (Rich Leanback TV Dashboard)
with open(os.path.join(layout_dir, "activity_main.xml"), "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<ScrollView xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:fillViewport="true"
    android:focusable="false"
    android:background="#090E1A">

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:orientation="vertical"
        android:gravity="center_horizontal"
        android:paddingTop="18dp"
        android:paddingBottom="20dp"
        android:paddingLeft="24dp"
        android:paddingRight="24dp">

        <!-- App Header Bar (884dp wide) -->
        <LinearLayout
            android:layout_width="884dp"
            android:layout_height="wrap_content"
            android:orientation="horizontal"
            android:gravity="center_vertical"
            android:layout_marginBottom="12dp">

            <ImageView
                android:layout_width="38dp"
                android:layout_height="38dp"
                android:src="@drawable/ic_launcher"
                android:layout_marginEnd="14dp" />

            <LinearLayout
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_weight="1"
                android:orientation="vertical">

                <TextView
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:text="Private DNS Manager"
                    android:textColor="#FFFFFF"
                    android:textSize="22sp"
                    android:textStyle="bold" />

                <TextView
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:text="System-Wide Encrypted DNS-over-TLS (DoT Port 853) for Android TV"
                    android:textColor="#94A3B8"
                    android:textSize="12sp" />
            </LinearLayout>

            <TextView
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:text="DoT \u2022 Port 853"
                android:textColor="#38BDF8"
                android:textSize="12sp"
                android:textStyle="bold"
                android:background="@drawable/hostname_badge_bg"
                android:paddingLeft="12dp"
                android:paddingRight="12dp"
                android:paddingTop="6dp"
                android:paddingBottom="6dp" />
        </LinearLayout>

        <!-- Hero Status Card (884dp wide, ~102dp high) -->
        <LinearLayout
            android:layout_width="884dp"
            android:layout_height="wrap_content"
            android:orientation="horizontal"
            android:background="@drawable/hero_card_bg"
            android:padding="16dp"
            android:gravity="center_vertical"
            android:layout_marginBottom="14dp">

            <!-- Left Info Block -->
            <LinearLayout
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_weight="1"
                android:orientation="vertical">

                <TextView
                    android:id="@+id/tv_status_title"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:text="STATUS: CHECKING..."
                    android:textColor="#38BDF8"
                    android:textSize="18sp"
                    android:textStyle="bold" />

                <TextView
                    android:id="@+id/tv_status_desc"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:text="Connecting to system Private DNS settings..."
                    android:textColor="#94A3B8"
                    android:textSize="13sp"
                    android:layout_marginTop="3dp" />
            </LinearLayout>

            <!-- Right Hostname Badge -->
            <LinearLayout
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:orientation="vertical"
                android:gravity="end"
                android:layout_marginStart="16dp">

                <TextView
                    android:id="@+id/tv_status_hostname"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:text="dns.adguard-dns.com"
                    android:textColor="#34D399"
                    android:textSize="13sp"
                    android:textStyle="bold"
                    android:background="@drawable/hostname_badge_bg"
                    android:paddingLeft="14dp"
                    android:paddingRight="14dp"
                    android:paddingTop="6dp"
                    android:paddingBottom="6dp" />

                <TextView
                    android:id="@+id/tv_status_lock"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:text="[TLS Encrypted]"
                    android:textColor="#64748B"
                    android:textSize="11sp"
                    android:layout_marginTop="4dp" />
            </LinearLayout>
        </LinearLayout>

        <!-- Provider Cards Container (884dp wide) -->
        <LinearLayout
            android:layout_width="884dp"
            android:layout_height="wrap_content"
            android:orientation="vertical">

            <!-- Row 1: Ad-Blocking & Security (3 Columns, each 284dp) -->
            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:orientation="horizontal">

                <!-- Card 1: AdGuard Standard -->
                <LinearLayout
                    android:id="@+id/card_adguard_std"
                    android:layout_width="284dp"
                    android:layout_height="118dp"
                    android:orientation="vertical"
                    android:background="@drawable/card_selector"
                    android:focusable="true"
                    android:clickable="true"
                    android:descendantFocusability="blocksDescendants"
                    android:padding="14dp"
                    android:nextFocusRight="@+id/card_adguard_fam"
                    android:nextFocusDown="@+id/card_cloudflare_std"
                    android:layout_marginEnd="16dp">

                    <LinearLayout
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:orientation="horizontal"
                        android:gravity="center_vertical">

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="ADGUARD"
                            android:textColor="#34D399"
                            android:textSize="10sp"
                            android:textStyle="bold"
                            android:background="@drawable/tag_adguard"
                            android:paddingLeft="6dp"
                            android:paddingRight="6dp"
                            android:paddingTop="2dp"
                            android:paddingBottom="2dp" />

                        <View
                            android:layout_width="0dp"
                            android:layout_height="1dp"
                            android:layout_weight="1" />

                        <TextView
                            android:id="@+id/badge_adguard_std"
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="\u2714 ACTIVE"
                            android:textColor="#34D399"
                            android:textSize="10sp"
                            android:textStyle="bold"
                            android:background="@drawable/badge_active_pill"
                            android:paddingLeft="6dp"
                            android:paddingRight="6dp"
                            android:paddingTop="2dp"
                            android:paddingBottom="2dp"
                            android:visibility="gone" />
                    </LinearLayout>

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="AdGuard Standard"
                        android:textColor="#FFFFFF"
                        android:textSize="16sp"
                        android:textStyle="bold"
                        android:layout_marginTop="8dp" />

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="Blocks ads, trackers, counters &amp; phishing domains system-wide."
                        android:textColor="#94A3B8"
                        android:textSize="11sp"
                        android:layout_marginTop="3dp" />
                </LinearLayout>

                <!-- Card 2: AdGuard Family -->
                <LinearLayout
                    android:id="@+id/card_adguard_fam"
                    android:layout_width="284dp"
                    android:layout_height="118dp"
                    android:orientation="vertical"
                    android:background="@drawable/card_selector"
                    android:focusable="true"
                    android:clickable="true"
                    android:descendantFocusability="blocksDescendants"
                    android:padding="14dp"
                    android:nextFocusLeft="@+id/card_adguard_std"
                    android:nextFocusRight="@+id/card_quad9"
                    android:nextFocusDown="@+id/card_cloudflare_sec"
                    android:layout_marginEnd="16dp">

                    <LinearLayout
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:orientation="horizontal"
                        android:gravity="center_vertical">

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="FAMILY"
                            android:textColor="#C084FC"
                            android:textSize="10sp"
                            android:textStyle="bold"
                            android:background="@drawable/tag_family"
                            android:paddingLeft="6dp"
                            android:paddingRight="6dp"
                            android:paddingTop="2dp"
                            android:paddingBottom="2dp" />

                        <View
                            android:layout_width="0dp"
                            android:layout_height="1dp"
                            android:layout_weight="1" />

                        <TextView
                            android:id="@+id/badge_adguard_fam"
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="\u2714 ACTIVE"
                            android:textColor="#34D399"
                            android:textSize="10sp"
                            android:textStyle="bold"
                            android:background="@drawable/badge_active_pill"
                            android:paddingLeft="6dp"
                            android:paddingRight="6dp"
                            android:paddingTop="2dp"
                            android:paddingBottom="2dp"
                            android:visibility="gone" />
                    </LinearLayout>

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="AdGuard Family"
                        android:textColor="#FFFFFF"
                        android:textSize="16sp"
                        android:textStyle="bold"
                        android:layout_marginTop="8dp" />

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="Ad-blocking + adult filter with SafeSearch enforcement."
                        android:textColor="#94A3B8"
                        android:textSize="11sp"
                        android:layout_marginTop="3dp" />
                </LinearLayout>

                <!-- Card 3: Quad9 Security -->
                <LinearLayout
                    android:id="@+id/card_quad9"
                    android:layout_width="284dp"
                    android:layout_height="118dp"
                    android:orientation="vertical"
                    android:background="@drawable/card_selector"
                    android:focusable="true"
                    android:clickable="true"
                    android:descendantFocusability="blocksDescendants"
                    android:padding="14dp"
                    android:nextFocusLeft="@+id/card_adguard_fam"
                    android:nextFocusDown="@+id/card_google">

                    <LinearLayout
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:orientation="horizontal"
                        android:gravity="center_vertical">

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="SECURITY"
                            android:textColor="#FB7185"
                            android:textSize="10sp"
                            android:textStyle="bold"
                            android:background="@drawable/tag_quad9"
                            android:paddingLeft="6dp"
                            android:paddingRight="6dp"
                            android:paddingTop="2dp"
                            android:paddingBottom="2dp" />

                        <View
                            android:layout_width="0dp"
                            android:layout_height="1dp"
                            android:layout_weight="1" />

                        <TextView
                            android:id="@+id/badge_quad9"
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="\u2714 ACTIVE"
                            android:textColor="#34D399"
                            android:textSize="10sp"
                            android:textStyle="bold"
                            android:background="@drawable/badge_active_pill"
                            android:paddingLeft="6dp"
                            android:paddingRight="6dp"
                            android:paddingTop="2dp"
                            android:paddingBottom="2dp"
                            android:visibility="gone" />
                    </LinearLayout>

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="Quad9 Threat Defense"
                        android:textColor="#FFFFFF"
                        android:textSize="16sp"
                        android:textStyle="bold"
                        android:layout_marginTop="8dp" />

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="Swiss non-profit shield against malware, botnets &amp; ransomware."
                        android:textColor="#94A3B8"
                        android:textSize="11sp"
                        android:layout_marginTop="3dp" />
                </LinearLayout>
            </LinearLayout>

            <!-- Row 2: Anycast Speed & Reliability (3 Columns, each 284dp) -->
            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:orientation="horizontal"
                android:layout_marginTop="12dp">

                <!-- Card 4: Cloudflare 1.1.1.1 -->
                <LinearLayout
                    android:id="@+id/card_cloudflare_std"
                    android:layout_width="284dp"
                    android:layout_height="118dp"
                    android:orientation="vertical"
                    android:background="@drawable/card_selector"
                    android:focusable="true"
                    android:clickable="true"
                    android:descendantFocusability="blocksDescendants"
                    android:padding="14dp"
                    android:nextFocusUp="@+id/card_adguard_std"
                    android:nextFocusRight="@+id/card_cloudflare_sec"
                    android:nextFocusDown="@+id/card_automatic"
                    android:layout_marginEnd="16dp">

                    <LinearLayout
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:orientation="horizontal"
                        android:gravity="center_vertical">

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="CLOUDFLARE"
                            android:textColor="#FB923C"
                            android:textSize="10sp"
                            android:textStyle="bold"
                            android:background="@drawable/tag_cloudflare"
                            android:paddingLeft="6dp"
                            android:paddingRight="6dp"
                            android:paddingTop="2dp"
                            android:paddingBottom="2dp" />

                        <View
                            android:layout_width="0dp"
                            android:layout_height="1dp"
                            android:layout_weight="1" />

                        <TextView
                            android:id="@+id/badge_cloudflare_std"
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="\u2714 ACTIVE"
                            android:textColor="#34D399"
                            android:textSize="10sp"
                            android:textStyle="bold"
                            android:background="@drawable/badge_active_pill"
                            android:paddingLeft="6dp"
                            android:paddingRight="6dp"
                            android:paddingTop="2dp"
                            android:paddingBottom="2dp"
                            android:visibility="gone" />
                    </LinearLayout>

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="Cloudflare 1.1.1.1"
                        android:textColor="#FFFFFF"
                        android:textSize="16sp"
                        android:textStyle="bold"
                        android:layout_marginTop="8dp" />

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="Internet's fastest DNS resolver. Privacy-first, zero logs, raw speed."
                        android:textColor="#94A3B8"
                        android:textSize="11sp"
                        android:layout_marginTop="3dp" />
                </LinearLayout>

                <!-- Card 5: Cloudflare Security -->
                <LinearLayout
                    android:id="@+id/card_cloudflare_sec"
                    android:layout_width="284dp"
                    android:layout_height="118dp"
                    android:orientation="vertical"
                    android:background="@drawable/card_selector"
                    android:focusable="true"
                    android:clickable="true"
                    android:descendantFocusability="blocksDescendants"
                    android:padding="14dp"
                    android:nextFocusUp="@+id/card_adguard_fam"
                    android:nextFocusLeft="@+id/card_cloudflare_std"
                    android:nextFocusRight="@+id/card_google"
                    android:nextFocusDown="@+id/card_automatic"
                    android:layout_marginEnd="16dp">

                    <LinearLayout
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:orientation="horizontal"
                        android:gravity="center_vertical">

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="MALWARE SHIELD"
                            android:textColor="#22D3EE"
                            android:textSize="10sp"
                            android:textStyle="bold"
                            android:background="@drawable/tag_cf_sec"
                            android:paddingLeft="6dp"
                            android:paddingRight="6dp"
                            android:paddingTop="2dp"
                            android:paddingBottom="2dp" />

                        <View
                            android:layout_width="0dp"
                            android:layout_height="1dp"
                            android:layout_weight="1" />

                        <TextView
                            android:id="@+id/badge_cloudflare_sec"
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="\u2714 ACTIVE"
                            android:textColor="#34D399"
                            android:textSize="10sp"
                            android:textStyle="bold"
                            android:background="@drawable/badge_active_pill"
                            android:paddingLeft="6dp"
                            android:paddingRight="6dp"
                            android:paddingTop="2dp"
                            android:paddingBottom="2dp"
                            android:visibility="gone" />
                    </LinearLayout>

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="Cloudflare Security"
                        android:textColor="#FFFFFF"
                        android:textSize="16sp"
                        android:textStyle="bold"
                        android:layout_marginTop="8dp" />

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="Cloudflare 1.1.1.2 speed with automatic malware &amp; phishing filter."
                        android:textColor="#94A3B8"
                        android:textSize="11sp"
                        android:layout_marginTop="3dp" />
                </LinearLayout>

                <!-- Card 6: Google Public DNS -->
                <LinearLayout
                    android:id="@+id/card_google"
                    android:layout_width="284dp"
                    android:layout_height="118dp"
                    android:orientation="vertical"
                    android:background="@drawable/card_selector"
                    android:focusable="true"
                    android:clickable="true"
                    android:descendantFocusability="blocksDescendants"
                    android:padding="14dp"
                    android:nextFocusUp="@+id/card_quad9"
                    android:nextFocusLeft="@+id/card_cloudflare_sec"
                    android:nextFocusDown="@+id/card_disable">

                    <LinearLayout
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:orientation="horizontal"
                        android:gravity="center_vertical">

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="GOOGLE"
                            android:textColor="#60A5FA"
                            android:textSize="10sp"
                            android:textStyle="bold"
                            android:background="@drawable/tag_google"
                            android:paddingLeft="6dp"
                            android:paddingRight="6dp"
                            android:paddingTop="2dp"
                            android:paddingBottom="2dp" />

                        <View
                            android:layout_width="0dp"
                            android:layout_height="1dp"
                            android:layout_weight="1" />

                        <TextView
                            android:id="@+id/badge_google"
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="\u2714 ACTIVE"
                            android:textColor="#34D399"
                            android:textSize="10sp"
                            android:textStyle="bold"
                            android:background="@drawable/badge_active_pill"
                            android:paddingLeft="6dp"
                            android:paddingRight="6dp"
                            android:paddingTop="2dp"
                            android:paddingBottom="2dp"
                            android:visibility="gone" />
                    </LinearLayout>

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="Google Public DNS"
                        android:textColor="#FFFFFF"
                        android:textSize="16sp"
                        android:textStyle="bold"
                        android:layout_marginTop="8dp" />

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="Google Anycast global infrastructure. Maximum uptime &amp; reliability."
                        android:textColor="#94A3B8"
                        android:textSize="11sp"
                        android:layout_marginTop="3dp" />
                </LinearLayout>
            </LinearLayout>

            <!-- Row 3: System Controls (2 Balanced Cards, each 434dp wide, 62dp high) -->
            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:orientation="horizontal"
                android:layout_marginTop="14dp">

                <!-- Card 7: Automatic DoT -->
                <LinearLayout
                    android:id="@+id/card_automatic"
                    android:layout_width="434dp"
                    android:layout_height="62dp"
                    android:orientation="horizontal"
                    android:background="@drawable/card_amber_selector"
                    android:focusable="true"
                    android:clickable="true"
                    android:descendantFocusability="blocksDescendants"
                    android:gravity="center_vertical"
                    android:paddingLeft="16dp"
                    android:paddingRight="16dp"
                    android:nextFocusUp="@+id/card_cloudflare_std"
                    android:nextFocusRight="@+id/card_disable"
                    android:layout_marginEnd="16dp">

                    <LinearLayout
                        android:layout_width="0dp"
                        android:layout_height="wrap_content"
                        android:layout_weight="1"
                        android:orientation="vertical">

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="Automatic (Opportunistic DoT)"
                            android:textColor="#FFFFFF"
                            android:textSize="14sp"
                            android:textStyle="bold" />

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="Use default network DNS with opportunistic TLS"
                            android:textColor="#94A3B8"
                            android:textSize="11sp" />
                    </LinearLayout>

                    <TextView
                        android:id="@+id/badge_automatic"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="\u2714 ACTIVE"
                        android:textColor="#FBBF24"
                        android:textSize="10sp"
                        android:textStyle="bold"
                        android:background="@drawable/badge_active_pill"
                        android:paddingLeft="6dp"
                        android:paddingRight="6dp"
                        android:paddingTop="2dp"
                        android:paddingBottom="2dp"
                        android:visibility="gone" />
                </LinearLayout>

                <!-- Card 8: Turn OFF -->
                <LinearLayout
                    android:id="@+id/card_disable"
                    android:layout_width="434dp"
                    android:layout_height="62dp"
                    android:orientation="horizontal"
                    android:background="@drawable/card_red_selector"
                    android:focusable="true"
                    android:clickable="true"
                    android:descendantFocusability="blocksDescendants"
                    android:gravity="center_vertical"
                    android:paddingLeft="16dp"
                    android:paddingRight="16dp"
                    android:nextFocusUp="@+id/card_google"
                    android:nextFocusLeft="@+id/card_automatic">

                    <LinearLayout
                        android:layout_width="0dp"
                        android:layout_height="wrap_content"
                        android:layout_weight="1"
                        android:orientation="vertical">

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="Turn OFF Private DNS"
                            android:textColor="#FFFFFF"
                            android:textSize="14sp"
                            android:textStyle="bold" />

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="Revert to standard unencrypted local router / ISP DNS"
                            android:textColor="#94A3B8"
                            android:textSize="11sp" />
                    </LinearLayout>

                    <TextView
                        android:id="@+id/badge_disable"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="\u2714 ACTIVE"
                        android:textColor="#F87171"
                        android:textSize="10sp"
                        android:textStyle="bold"
                        android:background="@drawable/badge_active_pill"
                        android:paddingLeft="6dp"
                        android:paddingRight="6dp"
                        android:paddingTop="2dp"
                        android:paddingBottom="2dp"
                        android:visibility="gone" />
                </LinearLayout>

            </LinearLayout>

        </LinearLayout>

    </LinearLayout>
</ScrollView>
''')

# Copy resources to AdGuardToggleApp source tree for persistence
for root, _, files in os.walk(res_dir):
    for f in files:
        rel = os.path.relpath(os.path.join(root, f), res_dir)
        dest = os.path.join(OUTPUT_DIR, "AdGuardToggleApp", "res", rel)
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        shutil.copyfile(os.path.join(root, f), dest)

print("[3/7] Generating AndroidManifest.xml...")
manifest_content = '''<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.adguard.dnstoggle"
    android:versionCode="5"
    android:versionName="2.2">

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
'''

manifest_path = os.path.join(work_dir, "AndroidManifest.xml")
with open(manifest_path, "w", encoding="utf-8") as f:
    f.write(manifest_content)

with open(os.path.join(OUTPUT_DIR, "AdGuardToggleApp", "AndroidManifest.xml"), "w", encoding="utf-8") as f:
    f.write(manifest_content)

print("[4/7] Generating MainActivity.java...")
java_code = '''package com.adguard.dnstoggle;

import android.app.Activity;
import android.os.Bundle;
import android.provider.Settings;
import android.view.KeyEvent;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.widget.Toast;

public class MainActivity extends Activity {
    private TextView tvStatusTitle;
    private TextView tvStatusDesc;
    private TextView tvStatusHostname;
    private TextView tvStatusLock;

    private LinearLayout cardAdguardStd;
    private LinearLayout cardAdguardFam;
    private LinearLayout cardQuad9;
    private LinearLayout cardCloudflareStd;
    private LinearLayout cardCloudflareSec;
    private LinearLayout cardGoogle;
    private LinearLayout cardAutomatic;
    private LinearLayout cardDisable;

    private TextView badgeAdguardStd;
    private TextView badgeAdguardFam;
    private TextView badgeQuad9;
    private TextView badgeCloudflareStd;
    private TextView badgeCloudflareSec;
    private TextView badgeGoogle;
    private TextView badgeAutomatic;
    private TextView badgeDisable;

    public static final String ADGUARD_STD = "dns.adguard-dns.com";
    public static final String ADGUARD_FAM = "family.adguard-dns.com";
    public static final String CLOUDFLARE_STD = "one.one.one.one";
    public static final String CLOUDFLARE_SEC = "security.cloudflare-dns.com";
    public static final String GOOGLE_DNS = "dns.google";
    public static final String QUAD9_DNS = "dns.quad9.net";

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);

        tvStatusTitle = (TextView) findViewById(R.id.tv_status_title);
        tvStatusDesc = (TextView) findViewById(R.id.tv_status_desc);
        tvStatusHostname = (TextView) findViewById(R.id.tv_status_hostname);
        tvStatusLock = (TextView) findViewById(R.id.tv_status_lock);

        cardAdguardStd = (LinearLayout) findViewById(R.id.card_adguard_std);
        cardAdguardFam = (LinearLayout) findViewById(R.id.card_adguard_fam);
        cardQuad9 = (LinearLayout) findViewById(R.id.card_quad9);
        cardCloudflareStd = (LinearLayout) findViewById(R.id.card_cloudflare_std);
        cardCloudflareSec = (LinearLayout) findViewById(R.id.card_cloudflare_sec);
        cardGoogle = (LinearLayout) findViewById(R.id.card_google);
        cardAutomatic = (LinearLayout) findViewById(R.id.card_automatic);
        cardDisable = (LinearLayout) findViewById(R.id.card_disable);

        badgeAdguardStd = (TextView) findViewById(R.id.badge_adguard_std);
        badgeAdguardFam = (TextView) findViewById(R.id.badge_adguard_fam);
        badgeQuad9 = (TextView) findViewById(R.id.badge_quad9);
        badgeCloudflareStd = (TextView) findViewById(R.id.badge_cloudflare_std);
        badgeCloudflareSec = (TextView) findViewById(R.id.badge_cloudflare_sec);
        badgeGoogle = (TextView) findViewById(R.id.badge_google);
        badgeAutomatic = (TextView) findViewById(R.id.badge_automatic);
        badgeDisable = (TextView) findViewById(R.id.badge_disable);

        setupCard(cardAdguardStd, "hostname", ADGUARD_STD, "AdGuard Standard DNS Enabled!");
        setupCard(cardAdguardFam, "hostname", ADGUARD_FAM, "AdGuard Family DNS Enabled!");
        setupCard(cardQuad9, "hostname", QUAD9_DNS, "Quad9 Threat Defense Enabled!");
        setupCard(cardCloudflareStd, "hostname", CLOUDFLARE_STD, "Cloudflare 1.1.1.1 Enabled!");
        setupCard(cardCloudflareSec, "hostname", CLOUDFLARE_SEC, "Cloudflare Security Enabled!");
        setupCard(cardGoogle, "hostname", GOOGLE_DNS, "Google Public DNS Enabled!");
        setupCard(cardAutomatic, "opportunistic", "", "Automatic Opportunistic DoT Enabled!");
        setupCard(cardDisable, "off", "", "Private DNS Disabled (Default ISP active)");

        updateStatus(true);
    }

    private void setupCard(final View card, final String mode, final String specifier, final String toastMsg) {
        card.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                setDns(mode, specifier, toastMsg);
            }
        });

        card.setOnKeyListener(new View.OnKeyListener() {
            @Override
            public boolean onKey(View v, int keyCode, KeyEvent event) {
                if (event.getAction() == KeyEvent.ACTION_DOWN &&
                    (keyCode == KeyEvent.KEYCODE_DPAD_CENTER || keyCode == KeyEvent.KEYCODE_ENTER)) {
                    card.performClick();
                    return true;
                }
                return false;
            }
        });
    }

    @Override
    protected void onResume() {
        super.onResume();
        updateStatus(false);
    }

    private void updateStatus(boolean requestInitialFocus) {
        try {
            String mode = Settings.Global.getString(getContentResolver(), "private_dns_mode");
            String specifier = Settings.Global.getString(getContentResolver(), "private_dns_specifier");
            if (specifier == null) {
                specifier = "";
            }

            badgeAdguardStd.setVisibility(View.GONE);
            badgeAdguardFam.setVisibility(View.GONE);
            badgeQuad9.setVisibility(View.GONE);
            badgeCloudflareStd.setVisibility(View.GONE);
            badgeCloudflareSec.setVisibility(View.GONE);
            badgeGoogle.setVisibility(View.GONE);
            badgeAutomatic.setVisibility(View.GONE);
            badgeDisable.setVisibility(View.GONE);

            View activeCard = cardAdguardStd;

            if ("hostname".equalsIgnoreCase(mode) && specifier.length() > 0) {
                tvStatusLock.setText("[TLS Encrypted • Port 853]");
                tvStatusLock.setTextColor(0xFF38BDF8);

                if (specifier.equalsIgnoreCase(ADGUARD_STD)) {
                    tvStatusTitle.setText("ACTIVE \\u2022 ADGUARD STANDARD");
                    tvStatusTitle.setTextColor(0xFF22C55E); // Emerald
                    tvStatusDesc.setText("Blocks ads, trackers, video telemetry and known phishing domains system-wide.");
                    tvStatusHostname.setText(specifier);
                    badgeAdguardStd.setVisibility(View.VISIBLE);
                    activeCard = cardAdguardStd;
                } else if (specifier.equalsIgnoreCase(ADGUARD_FAM)) {
                    tvStatusTitle.setText("ACTIVE \\u2022 ADGUARD FAMILY");
                    tvStatusTitle.setTextColor(0xFFA855F7); // Purple
                    tvStatusDesc.setText("Blocks ads, adult websites & enforces SafeSearch on Google, Bing & YouTube.");
                    tvStatusHostname.setText(specifier);
                    badgeAdguardFam.setVisibility(View.VISIBLE);
                    activeCard = cardAdguardFam;
                } else if (specifier.equalsIgnoreCase(CLOUDFLARE_STD)) {
                    tvStatusTitle.setText("ACTIVE \\u2022 CLOUDFLARE 1.1.1.1");
                    tvStatusTitle.setTextColor(0xFFF97316); // Orange
                    tvStatusDesc.setText("Internet's fastest DNS resolver. 100% privacy-first, zero logs, raw speed.");
                    tvStatusHostname.setText(specifier);
                    badgeCloudflareStd.setVisibility(View.VISIBLE);
                    activeCard = cardCloudflareStd;
                } else if (specifier.equalsIgnoreCase(CLOUDFLARE_SEC)) {
                    tvStatusTitle.setText("ACTIVE \\u2022 CLOUDFLARE SECURITY");
                    tvStatusTitle.setTextColor(0xFF06B6D4); // Cyan
                    tvStatusDesc.setText("Cloudflare 1.1.1.2 Anycast speed + automatic malware and phishing protection.");
                    tvStatusHostname.setText(specifier);
                    badgeCloudflareSec.setVisibility(View.VISIBLE);
                    activeCard = cardCloudflareSec;
                } else if (specifier.equalsIgnoreCase(GOOGLE_DNS)) {
                    tvStatusTitle.setText("ACTIVE \\u2022 GOOGLE PUBLIC DNS");
                    tvStatusTitle.setTextColor(0xFF3B82F6); // Blue
                    tvStatusDesc.setText("Google global Anycast infrastructure. High throughput, low latency & reliability.");
                    tvStatusHostname.setText(specifier);
                    badgeGoogle.setVisibility(View.VISIBLE);
                    activeCard = cardGoogle;
                } else if (specifier.equalsIgnoreCase(QUAD9_DNS)) {
                    tvStatusTitle.setText("ACTIVE \\u2022 QUAD9 THREAT DEFENSE");
                    tvStatusTitle.setTextColor(0xFFF43F5E); // Rose
                    tvStatusDesc.setText("Swiss non-profit foundation. Blocks malware, botnets and ransomware attacks.");
                    tvStatusHostname.setText(specifier);
                    badgeQuad9.setVisibility(View.VISIBLE);
                    activeCard = cardQuad9;
                } else {
                    tvStatusTitle.setText("ACTIVE \\u2022 CUSTOM PROVIDER");
                    tvStatusTitle.setTextColor(0xFF38BDF8);
                    tvStatusDesc.setText("Custom Private DNS encrypted via DNS-over-TLS (DoT).");
                    tvStatusHostname.setText(specifier);
                }
            } else if ("opportunistic".equalsIgnoreCase(mode)) {
                tvStatusTitle.setText("ACTIVE \\u2022 AUTOMATIC (OPPORTUNISTIC)");
                tvStatusTitle.setTextColor(0xFFF59E0B); // Amber
                tvStatusDesc.setText("Using default network provider; upgrades to DoT encryption if router/ISP supports it.");
                tvStatusHostname.setText("Default Network DNS");
                tvStatusLock.setText("[Opportunistic TLS]");
                tvStatusLock.setTextColor(0xFFF59E0B);
                badgeAutomatic.setVisibility(View.VISIBLE);
                activeCard = cardAutomatic;
            } else {
                tvStatusTitle.setText("DISABLED \\u2022 UNPROTECTED ISP DNS");
                tvStatusTitle.setTextColor(0xFFEF4444); // Red
                tvStatusDesc.setText("Private DNS is OFF. Using standard ISP/router DNS without ad blocking or encryption.");
                tvStatusHostname.setText("Standard Local DNS");
                tvStatusLock.setText("[Unencrypted UDP]");
                tvStatusLock.setTextColor(0xFFEF4444);
                badgeDisable.setVisibility(View.VISIBLE);
                activeCard = cardDisable;
            }

            if (requestInitialFocus && activeCard != null) {
                activeCard.requestFocus();
            }
        } catch (Exception e) {
            tvStatusTitle.setText("STATUS UNKNOWN");
            tvStatusDesc.setText("Error reading settings: " + e.getMessage());
        }
    }

    private void setDns(String mode, String specifier, String toastMsg) {
        try {
            Settings.Global.putString(getContentResolver(), "private_dns_mode", mode);
            if (specifier != null) {
                Settings.Global.putString(getContentResolver(), "private_dns_specifier", specifier);
            }
            updateStatus(false);
            Toast.makeText(this, toastMsg, Toast.LENGTH_SHORT).show();
        } catch (SecurityException e) {
            Toast.makeText(this, "Permission required! Grant WRITE_SECURE_SETTINGS via ADB.", Toast.LENGTH_LONG).show();
            tvStatusDesc.setText("Permission Required! Run this once via ADB:\\nadb shell pm grant com.adguard.dnstoggle android.permission.WRITE_SECURE_SETTINGS");
        } catch (Exception e) {
            Toast.makeText(this, "Error: " + e.getMessage(), Toast.LENGTH_SHORT).show();
        }
    }
}
'''

with open(os.path.join(src_dir, "MainActivity.java"), "w", encoding="utf-8") as f:
    f.write(java_code)

with open(os.path.join(OUTPUT_DIR, "AdGuardToggleApp", "src", "com", "adguard", "dnstoggle", "MainActivity.java"), "w", encoding="utf-8") as f:
    f.write(java_code)

print("[5/7] Compiling resources and Java bytecode...")
bin_dir = os.path.join(work_dir, "bin")
os.makedirs(bin_dir, exist_ok=True)
unaligned_apk = os.path.join(work_dir, "unaligned.apk")

cmd_aapt = [
    AAPT, "package", "-f", "-m",
    "-J", os.path.join(work_dir, "src"),
    "-M", manifest_path,
    "-S", res_dir,
    "-I", ANDROID_JAR,
    "-F", unaligned_apk
]
subprocess.run(cmd_aapt, check=True)

shutil.copyfile(os.path.join(src_dir, "R.java"), os.path.join(OUTPUT_DIR, "AdGuardToggleApp", "src", "com", "adguard", "dnstoggle", "R.java"))

java_files = []
for root, _, files in os.walk(os.path.join(work_dir, "src")):
    for file in files:
        if file.endswith(".java"):
            java_files.append(os.path.join(root, file))

cmd_javac = [
    "javac", "-source", "1.8", "-target", "1.8",
    "-bootclasspath", ANDROID_JAR,
    "-d", bin_dir
] + java_files
subprocess.run(cmd_javac, check=True)

print("[6/7] Dexing with d8 and adding to package...")
class_files = []
for root, _, files in os.walk(bin_dir):
    for file in files:
        if file.endswith(".class"):
            class_files.append(os.path.join(root, file))

cmd_d8 = [D8, "--output", work_dir, "--lib", ANDROID_JAR] + class_files
subprocess.run(cmd_d8, shell=True, check=True)

cmd_add = [AAPT, "add", "-f", unaligned_apk, "classes.dex"]
subprocess.run(cmd_add, cwd=work_dir, check=True)

print("[7/7] Zipaligning and signing with debug.keystore...")
final_apk = os.path.join(OUTPUT_DIR, "AdGuardDNS.apk")
if os.path.exists(final_apk):
    os.remove(final_apk)

cmd_zipalign = [ZIPALIGN, "-f", "-p", "4", unaligned_apk, final_apk]
subprocess.run(cmd_zipalign, check=True)

cmd_sign = [
    APKSIGNER, "sign",
    "--ks", KEYSTORE,
    "--ks-pass", "pass:android",
    "--key-pass", "pass:android",
    final_apk
]
subprocess.run(cmd_sign, shell=True, check=True)

versioned_apk = os.path.join(OUTPUT_DIR, "AdGuardDNS_v2.2_backup.apk")
shutil.copyfile(final_apk, versioned_apk)

try:
    shutil.rmtree(work_dir)
except Exception:
    pass

print(f"[SUCCESS] Built and signed polished AdGuard DNS v2.2: {final_apk}")
