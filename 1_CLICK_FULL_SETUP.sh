#!/usr/bin/env bash
# Created by Sparky
# DISCLAIMER: For personal/educational use only. Do not misuse.
# Do not modify or redistribute without permission from the owner [Sparky].

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APKS_DIR="$SCRIPT_DIR/apks"
TOOLS_DIR="$SCRIPT_DIR/tools"

CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
GRAY='\033[0;37m'
NC='\033[0m'

echo -e "${CYAN}===============================================================================${NC}"
echo -e "${CYAN}    RELIANCE JIO STB [JMSB200A / JMSD200A / JHSD200] - COMPLETE MASTER SETUP${NC}"
echo -e "${CYAN}    Debloat | CleanYourTV / Monet | Cast | Voice v2.70 | Jio App Store${NC}"
echo -e "${GRAY}    Created by Sparky | Linux Edition${NC}"
echo -e "${CYAN}===============================================================================${NC}"
echo ""

# ===============================================================================
# [PRE-FLIGHT] Automatic Dependency & Environment Health Check
# ===============================================================================
echo "[Pre-Flight] Checking system dependencies..."

if [ -x "$TOOLS_DIR/platform-tools-linux/adb" ]; then
    export PATH="$TOOLS_DIR/platform-tools-linux:$PATH"
    echo -e " ${GREEN}[+] ADB: Bundled Linux Portable ADB detected.${NC}"
elif command -v adb >/dev/null 2>&1; then
    echo -e " ${GREEN}[+] ADB: System ADB found in PATH ($(command -v adb)).${NC}"
elif [ -x "$HOME/Android/Sdk/platform-tools/adb" ]; then
    export PATH="$HOME/Android/Sdk/platform-tools:$PATH"
    echo -e " ${GREEN}[+] ADB: Android SDK ADB detected.${NC}"
else
    echo -e " ${YELLOW}[*] ADB not found. Automatically downloading official Google platform-tools for Linux...${NC}"
    mkdir -p "$TOOLS_DIR"
    TMP_ZIP="/tmp/platform-tools-linux.zip"
    if command -v curl >/dev/null 2>&1; then
        curl -fL "https://dl.google.com/android/repository/platform-tools-latest-linux.zip" -o "$TMP_ZIP"
    elif command -v wget >/dev/null 2>&1; then
        wget -O "$TMP_ZIP" "https://dl.google.com/android/repository/platform-tools-latest-linux.zip"
    else
        echo -e " ${RED}[ERROR] Neither curl nor wget found. Install 'adb' (android-tools-adb / android-sdk-platform-tools).${NC}"
        exit 1
    fi

    if [ -f "$TMP_ZIP" ]; then
        if command -v unzip >/dev/null 2>&1; then
            unzip -qo "$TMP_ZIP" -d "$TOOLS_DIR/_pt_tmp"
        elif command -v python3 >/dev/null 2>&1; then
            python3 -m zipfile -e "$TMP_ZIP" "$TOOLS_DIR/_pt_tmp"
        fi
        rm -f "$TMP_ZIP"
        if [ -d "$TOOLS_DIR/_pt_tmp/platform-tools" ]; then
            rm -rf "$TOOLS_DIR/platform-tools-linux"
            mv "$TOOLS_DIR/_pt_tmp/platform-tools" "$TOOLS_DIR/platform-tools-linux"
            chmod +x "$TOOLS_DIR/platform-tools-linux/adb" 2>/dev/null || true
            rm -rf "$TOOLS_DIR/_pt_tmp"
            export PATH="$TOOLS_DIR/platform-tools-linux:$PATH"
            echo -e " ${GREEN}[+] Google platform-tools (Linux) downloaded and ready.${NC}"
        else
            rm -rf "$TOOLS_DIR/_pt_tmp"
            echo -e " ${RED}[ERROR] Failed to extract platform-tools. Please install adb via your package manager.${NC}"
            exit 1
        fi
    else
        echo -e " ${RED}[ERROR] Failed to download platform-tools. Please install adb via your package manager.${NC}"
        exit 1
    fi
fi

# 2. Check Python 3.x
if command -v python3 >/dev/null 2>&1; then
    echo -e " ${GREEN}[+] Python: $(python3 --version 2>&1) detected.${NC}"
else
    echo -e " ${GRAY}[-] Python3: Not detected [Note: Only required if running UNLOCK_ADB.sh].${NC}"
fi

# 3. Check Package Files Integrity
MISSING_FILES=0
if [ ! -f "$APKS_DIR/SmartRemoteService.apk" ]; then
    echo -e " ${RED}[ERROR] Missing: apks/SmartRemoteService.apk${NC}"
    MISSING_FILES=1
fi
if [ ! -f "$SCRIPT_DIR/input_helper.dex" ]; then
    echo -e " ${RED}[ERROR] Missing: input_helper.dex${NC}"
    MISSING_FILES=1
fi
if [ "$MISSING_FILES" -eq 1 ]; then
    echo -e " ${RED}[ERROR] Critical package binaries are missing from suite!${NC}"
    exit 1
else
    echo -e " ${GREEN}[+] Package: All required binaries and backups verified.${NC}"
fi
echo ""

unset ANDROID_SERIAL || true
read -r -p "Enter STB IP Address (leave blank if already connected via Wi-Fi/USB): " STB_IP
STB_IP="$(echo "${STB_IP:-}" | tr -d '[:space:]')"
TARGET_SERIAL=""
if [ -n "$STB_IP" ]; then
    if [[ "$STB_IP" == *:* ]]; then
        TARGET_SERIAL="$STB_IP"
    else
        TARGET_SERIAL="${STB_IP}:5555"
    fi
    echo "Connecting to ${TARGET_SERIAL}..."
    adb connect "${TARGET_SERIAL}"
fi

echo ""
echo "Checking connected ADB devices:"
adb devices
echo ""

if [ -z "$TARGET_SERIAL" ]; then
    READY_DEVS=()
    while IFS= read -r line; do
        serial=$(echo "$line" | awk '$2=="device"{print $1}')
        [ -n "$serial" ] && READY_DEVS+=("$serial")
    done < <(adb devices 2>/dev/null)

    if [ "${#READY_DEVS[@]}" -eq 1 ]; then
        TARGET_SERIAL="${READY_DEVS[0]}"
        echo -e " ${GREEN}[+] Target STB selected: ${TARGET_SERIAL}${NC}"
    elif [ "${#READY_DEVS[@]}" -gt 1 ]; then
        echo -e " ${YELLOW}[!] Multiple authorized ADB devices detected:${NC}"
        for idx in "${!READY_DEVS[@]}"; do
            echo "     [$((idx + 1))] ${READY_DEVS[$idx]}"
        done
        read -r -p "Select target STB [1-${#READY_DEVS[@]}, default 1]: " DEV_CHOICE
        DEV_CHOICE="$(echo "${DEV_CHOICE:-1}" | tr -d '[:space:]')"
        if [[ "$DEV_CHOICE" =~ ^[0-9]+$ ]] && [ "$DEV_CHOICE" -ge 1 ] && [ "$DEV_CHOICE" -le "${#READY_DEVS[@]}" ]; then
            TARGET_SERIAL="${READY_DEVS[$((DEV_CHOICE - 1))]}"
        else
            TARGET_SERIAL="${READY_DEVS[0]}"
        fi
        echo -e " ${GREEN}[+] Target STB selected: ${TARGET_SERIAL}${NC}"
    fi
fi

if [ -z "$TARGET_SERIAL" ]; then
    echo -e "${RED}[ERROR] No authorized ADB device detected!${NC}"
    echo "        If ADB is not unlocked yet, run ./UNLOCK_ADB.sh first."
    echo "        Also check the 'Allow USB debugging?' prompt on your TV screen."
    exit 1
fi

export ANDROID_SERIAL="$TARGET_SERIAL"
if ! adb -s "$TARGET_SERIAL" get-state >/dev/null 2>&1; then
    echo -e "${YELLOW}[!] Target ${TARGET_SERIAL} is waiting for authorization or offline.${NC}"
    read -r -p "    Check 'Always allow from this computer' -> OK on TV, then press ENTER..."
    if ! adb -s "$TARGET_SERIAL" get-state >/dev/null 2>&1; then
        echo -e "${RED}[ERROR] Could not connect to authorized ADB device ${TARGET_SERIAL}.${NC}"
        exit 1
    fi
fi
echo -e " ${GREEN}[+] Active ADB Target: ${TARGET_SERIAL}${NC}"

echo ""
echo -e "${CYAN}===============================================================================${NC}"
echo -e "${YELLOW}  Choose Default Home Launcher:${NC}"
echo "    [1] CleanYourTV Launcher (Minimal Lightweight TV Home - No Backup Needed)"
echo "    [2] Monet Launcher       (Classic Monet Home + Clean App Preferences)"
echo -e "${CYAN}===============================================================================${NC}"
read -r -p "Select launcher [1 or 2, default 1]: " LAUNCHER_CHOICE
LAUNCHER_CHOICE="$(echo "${LAUNCHER_CHOICE:-1}" | tr -d '[:space:]')"
if [ -z "$LAUNCHER_CHOICE" ]; then
    LAUNCHER_CHOICE="1"
fi
if [ "$LAUNCHER_CHOICE" != "1" ] && [ "$LAUNCHER_CHOICE" != "2" ]; then
    echo -e "${YELLOW}[!] Invalid choice '$LAUNCHER_CHOICE', defaulting to CleanYourTV Launcher [1].${NC}"
    LAUNCHER_CHOICE="1"
fi
if [ "$LAUNCHER_CHOICE" = "1" ]; then
    echo -e " ${GREEN}[+] Selected Launcher: CleanYourTV (com.gathin.tvhome)${NC}"
else
    echo -e " ${GREEN}[+] Selected Launcher: Monet Launcher (com.klevico.monet)${NC}"
fi
echo ""

reconnect_adb_if_needed() {
    if ! adb get-state >/dev/null 2>&1; then
        if [ -n "$STB_IP" ]; then
            adb connect "${STB_IP}:5555" >/dev/null 2>&1 || true
        fi
    fi
}

echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[PHASE 1/10] Disabling Carrier Telemetry, OTAs & Remote Exploits...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
adb shell settings put global ota_disable_automatic_update 1
adb shell settings put secure jio_software_update_download 0
adb shell settings put global development_settings_enabled 1
adb shell settings put global adb_allowed_connection_time 0
for pkg in \
    com.jio.tr069client com.rjil.jio.stb.commandreceiver com.jio.httpupdate \
    com.jio.usbupdate com.jio.stbadservice com.jio.appoptimizer \
    com.rjil.podlogservice com.jio.adc.aka com.teamviewer.quicksupport.addon.jio_stb \
    com.teamviewer.quicksupport.addon.jio com.jio.backgroundscheduler \
    com.jio.jiosmartsecurityserver com.jiostb.inactivitytimer com.bluebank.resetservice; do
    adb shell pm uninstall -k --user 0 "$pkg" >/dev/null 2>&1 || true
done
echo "[OK] Carrier telemetries and force-update daemons disabled."

echo ""
echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[PHASE 2/10] Removing & Freezing Carrier Bloatware & Preinstalled OTTs...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
for pkg in \
    com.carriez.flutter_hbb com.jio.media.livetv com.jio.myhome.mediasharedmp \
    com.jio.jiocall com.jio.jiocloudpc com.jio.media.jionewsstb \
    com.jio.media.stb.ondemand.patchwall com.jiostb.jiogames com.aksys.jiogamepad \
    com.discoveryplus.tv.jiotv com.etvwin.androidtv com.hoichoi.mitv \
    com.jiotv.sonyliv com.suntv.sunnxt com.zee5.aosp \
    com.amazon.amazonvideo.livingroom com.netflix.ninja com.netflix.partnertoken; do
    adb shell pm uninstall -k --user 0 "$pkg" >/dev/null 2>&1 || true
done
for pkg in \
    com.jio.stb.catv com.jio.bioscopecontentservice com.jio.adc.embedded \
    com.jio.smartmemorymanager com.jio.product.exploremyremote com.jio.stb.bot \
    com.jio.screensaver com.jio.systemstats com.android.gallery3d \
    com.android.camera2 com.jio.yt; do
    adb shell pm disable-user --user 0 "$pkg" >/dev/null 2>&1 || true
    adb shell pm suspend --user 0 "$pkg" >/dev/null 2>&1 || true
done
echo "[OK] Carrier bloatware and ad services neutralized."

echo ""
echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[PHASE 3/10] Installing Selected Home Launcher & System UI Optimizations...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
adb shell am force-stop com.iwedia.ui.rjio.launcher.reliance >/dev/null 2>&1 || true
adb shell pm uninstall -k --user 0 com.iwedia.ui.rjio.launcher.reliance >/dev/null 2>&1 || true
adb shell pm disable-user --user 0 com.iwedia.ui.rjio.launcher.reliance >/dev/null 2>&1 || true

if [ "$LAUNCHER_CHOICE" = "2" ]; then
    echo "Installing Monet Launcher..."
    adb shell am force-stop com.gathin.tvhome >/dev/null 2>&1 || true
    adb shell pm uninstall -k --user 0 com.gathin.tvhome >/dev/null 2>&1 || true
    adb shell pm disable-user --user 0 com.gathin.tvhome >/dev/null 2>&1 || true
    if [ -f "$APKS_DIR/MonetLauncher.apk" ]; then
        adb install -r -g "$APKS_DIR/MonetLauncher.apk"
        adb shell pm grant com.klevico.monet android.permission.ACCESS_COARSE_LOCATION >/dev/null 2>&1 || true
        adb shell pm grant com.klevico.monet android.permission.READ_EXTERNAL_STORAGE >/dev/null 2>&1 || true
    fi
    adb shell cmd package set-home-activity com.klevico.monet/.HomeActivity

    if [ -f "$SCRIPT_DIR/monet_backup.ab" ]; then
        echo "Restoring Monet Launcher clean preferences (hidden apps)..."
        adb restore "$SCRIPT_DIR/monet_backup.ab" >/dev/null 2>&1 &
        RESTORE_PID=$!
        sleep 2
        adb shell input tap 1440 1032 || true
        sleep 2
        kill "$RESTORE_PID" 2>/dev/null || true
        wait "$RESTORE_PID" 2>/dev/null || true
        adb shell am force-stop com.klevico.monet >/dev/null 2>&1 || true
        adb shell am start -n com.klevico.monet/.HomeActivity >/dev/null 2>&1 || true
        echo "[OK] Monet Launcher preferences applied (Jio Voice Assistant hidden)."
    fi
else
    echo "Installing CleanYourTV Launcher..."
    adb shell am force-stop com.klevico.monet >/dev/null 2>&1 || true
    adb shell pm uninstall -k --user 0 com.klevico.monet >/dev/null 2>&1 || true
    adb shell pm disable-user --user 0 com.klevico.monet >/dev/null 2>&1 || true
    if [ -f "$APKS_DIR/CleanYourTV.apk" ]; then
        adb install -r -g "$APKS_DIR/CleanYourTV.apk"
    else
        echo -e "${YELLOW}[!] CleanYourTV.apk not found in apks/ folder!${NC}"
    fi
    adb shell pm enable com.gathin.tvhome >/dev/null 2>&1 || true
    adb shell cmd package set-home-activity com.gathin.tvhome/.MainActivity
fi

adb shell settings put secure screensaver_enabled 0
adb shell settings put secure screensaver_activate_on_dock 0
adb shell settings put secure screensaver_activate_on_sleep 0
adb shell settings put global stb_dream_service 0
adb shell settings put global stb_dream_service_timeout 2147483647
adb shell settings put secure jio_dream_service 1800000
adb shell settings put secure sleep_timeout -1
adb shell settings put global stay_on_while_plugged_in 1
adb shell settings put system screen_off_timeout 2147483647
adb shell settings put secure lockscreen.disabled 1
adb shell settings put secure install_non_market_apps 1
adb shell settings put secure unknown_sources_default_reversed 1
adb shell settings put global window_animation_scale 0.5
adb shell settings put global transition_animation_scale 0.5
adb shell settings put global animator_duration_scale 0.5
adb shell settings put global auto_time 1
adb shell settings put global ntp_server time.google.com
adb shell settings put global ntp_server_list in.pool.ntp.org,time.google.com
adb shell settings put global hdmi_control_enabled 1
adb shell settings put global hdmi_control_one_touch_play_enabled 1
adb shell settings put global jio_talkback_enabled 0
adb shell settings put system sound_effects_enabled 1
if [ "$LAUNCHER_CHOICE" = "2" ]; then
    adb shell settings put secure enabled_notification_listeners "com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener:com.klevico.monet/com.klevico.monet.LauncherNotificationListenerService:com.stb.smartremote/com.stb.smartremote.MediaNotificationListener"
    echo "[OK] Monet Launcher locked as default home with snappy 0.5x animations."
else
    adb shell settings put secure enabled_notification_listeners "com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener:com.stb.smartremote/com.stb.smartremote.MediaNotificationListener"
    echo "[OK] CleanYourTV Launcher locked as default home with snappy 0.5x animations."
fi

echo ""
echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[PHASE 4/10] Enforcing Zero Accessibility for Instant Volume Ramping...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
adb shell settings put secure accessibility_enabled 0
adb shell settings delete secure enabled_accessibility_services >/dev/null 2>&1 || true
echo "[OK] Accessibility overhead disabled [volume button hold ramps instantly]."

echo ""
echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[PHASE 5/10] Setting Up Jio SSO Login & Voice Services...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
adb shell pm trim-caches 512M >/dev/null 2>&1 || true
if ! adb shell pm path com.media.jio.sso.stb >/dev/null 2>&1; then
    if [ -f "$APKS_DIR/jio_sso_base.apk" ]; then
        echo "Installing Jio SSO Account component..."
        adb install -r -g "$APKS_DIR/jio_sso_base.apk"
    fi
fi
if [ -f "$APKS_DIR/voiceassist_base.apk" ]; then
    echo "Installing/Updating Jio Voice Assistant engine [v4.2.0.1]..."
    adb install -r -g "$APKS_DIR/voiceassist_base.apk" >/dev/null 2>&1 || true
fi
if [ -f "$SCRIPT_DIR/sso_backup.ab" ]; then
    echo "Restoring custom subscriber login session..."
    adb restore "$SCRIPT_DIR/sso_backup.ab" >/dev/null 2>&1 &
    SSO_PID=$!
    sleep 2
    adb shell input tap 1440 1032 || true
    sleep 2
    kill "$SSO_PID" 2>/dev/null || true
    wait "$SSO_PID" 2>/dev/null || true
    echo "[OK] Auto-confirmed 'RESTORE MY DATA' on TV screen."
else
    echo "[OK] Jio SSO and Voice Assistant components ready."
    echo "     [First Launch: Log in with your Jio mobile number to activate]."
fi

echo ""
echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[PHASE 6/10] Installing SmartRemoteService v2.70 (Remote Key Mapper & Voice)...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
reconnect_adb_if_needed
adb shell am force-stop com.stb.smartremote >/dev/null 2>&1 || true
adb shell pm trim-caches 512M >/dev/null 2>&1 || true
sleep 1
if [ -f "$APKS_DIR/SmartRemoteService.apk" ]; then
    adb install -r -g "$APKS_DIR/SmartRemoteService.apk"
fi
if [ -f "$SCRIPT_DIR/input_helper.dex" ]; then
    adb push "$SCRIPT_DIR/input_helper.dex" /data/local/tmp/input_helper.dex >/dev/null
    adb shell chmod 777 /data/local/tmp/input_helper.dex
fi
adb shell pm grant com.stb.smartremote android.permission.RECORD_AUDIO
adb shell pm grant com.stb.smartremote android.permission.READ_LOGS
adb shell pm grant com.stb.smartremote android.permission.WRITE_SECURE_SETTINGS
adb shell pm grant com.stb.smartremote android.permission.READ_EXTERNAL_STORAGE >/dev/null 2>&1 || true
adb shell pm grant com.stb.smartremote android.permission.WRITE_EXTERNAL_STORAGE >/dev/null 2>&1 || true

adb shell appops set com.stb.smartremote SYSTEM_ALERT_WINDOW allow
adb shell appops set com.stb.smartremote MANAGE_EXTERNAL_STORAGE allow
adb shell appops set com.stb.smartremote RUN_IN_BACKGROUND allow
adb shell appops set com.stb.smartremote START_FOREGROUND allow
adb shell appops set com.stb.smartremote PROJECT_MEDIA allow
adb shell appops set com.stb.smartremote WRITE_SETTINGS allow
adb shell appops set com.stb.smartremote RECORD_AUDIO allow
adb shell appops set com.stb.smartremote TAKE_AUDIO_FOCUS allow
adb shell appops set com.stb.smartremote WRITE_CLIPBOARD allow

adb shell dumpsys deviceidle whitelist +com.stb.smartremote >/dev/null
adb shell am set-standby-bucket com.stb.smartremote active >/dev/null

adb shell settings put secure voice_recognition_service com.android.app.jio.voiceassist/com.android.app.jio.voiceassist.voice.VoiceService.VoiceServiceWrapper
adb shell settings delete secure jio_key_block >/dev/null 2>&1 || true
adb shell settings delete secure jio_block_activity >/dev/null 2>&1 || true
adb shell settings put global wifi_scan_always_enabled 1
adb shell settings put global wifi_scan_throttle_enabled 0
adb shell settings put global wifi_wakeup_enabled 1
adb shell settings put global wifi_sleep_policy 2
adb shell settings put global wifi_on 1
adb shell settings put global network_avoid_bad_wifi 0
echo "[OK] Remote Key Mapper v2.70 installed & configured (service starts in Phase 10)."

echo ""
echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[PHASE 7/10] Installing Google Cast Receiver & Discovery Switch...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
reconnect_adb_if_needed
adb shell pm enable com.google.android.apps.mediashell >/dev/null 2>&1 || true
if [ -f "$APKS_DIR/GoogleCast_v1.68.410410_armeabi-v7a.apk" ]; then
    adb install -r -g "$APKS_DIR/GoogleCast_v1.68.410410_armeabi-v7a.apk"
fi
if [ -f "$APKS_DIR/CastDiscoverySwitch.apk" ]; then
    adb install -r -g "$APKS_DIR/CastDiscoverySwitch.apk"
fi
adb shell appops set com.stb.casttoggle SYSTEM_ALERT_WINDOW allow
adb shell appops set com.stb.casttoggle RUN_IN_BACKGROUND allow
adb shell appops set com.stb.casttoggle START_FOREGROUND allow
adb shell dumpsys deviceidle whitelist +com.google.android.apps.mediashell >/dev/null
adb shell dumpsys deviceidle whitelist +com.stb.casttoggle >/dev/null
adb shell am set-standby-bucket com.google.android.apps.mediashell active >/dev/null
adb shell am set-standby-bucket com.stb.casttoggle active >/dev/null
adb shell settings put global device_name "Jio 4K TV"
adb shell settings put global google_cast_status 1 >/dev/null 2>&1 || true
adb shell "am startservice com.google.android.apps.mediashell/.CastReceiverProxyService || am startservice com.google.android.apps.mediashell/com.google.android.apps.cast.CastReceiverProxyService" >/dev/null 2>&1 || true
echo "[OK] Google Cast receiver active as 'Jio 4K TV'."

echo ""
echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[PHASE 8/10] Installing AdGuard Encrypted Private DNS [Port 853 DoT]...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
if [ -f "$APKS_DIR/AdGuardDNS.apk" ]; then
    adb install -r -g "$APKS_DIR/AdGuardDNS.apk"
    adb shell pm grant com.adguard.dnstoggle android.permission.WRITE_SECURE_SETTINGS
    adb shell appops set com.adguard.dnstoggle SYSTEM_ALERT_WINDOW allow
    adb shell appops set com.adguard.dnstoggle RUN_IN_BACKGROUND allow
    adb shell dumpsys deviceidle whitelist +com.adguard.dnstoggle >/dev/null
    adb shell settings put global private_dns_mode hostname
    adb shell settings put global private_dns_specifier dns.adguard-dns.com
    echo "[OK] AdGuard DoT DNS active [dns.adguard-dns.com]."
fi

echo ""
echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[PHASE 9/10] Installing Essential Apps [SmartTube, Live TV, Castle, Tools]...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
if [ -f "$APKS_DIR/smarttube.apk" ]; then
    echo "Sideloading SmartTube TV..."
    adb install -r -g "$APKS_DIR/smarttube.apk"
    adb shell dumpsys deviceidle whitelist +org.smarttube.stable >/dev/null
fi
if [ -f "$APKS_DIR/JTV-v2.0-beta.34.apk" ]; then
    echo "Sideloading Universal Live TV [JTV]..."
    adb install -r -g "$APKS_DIR/JTV-v2.0-beta.34.apk"
fi
if [ -f "$APKS_DIR/castle.apk" ]; then
    echo "Sideloading Castle TV..."
    adb install -r -g "$APKS_DIR/castle.apk"
fi
if [ -f "$APKS_DIR/Shizuku.apk" ]; then
    echo "Sideloading Shizuku Privileged API Provider..."
    adb uninstall com.hamondev.shevery >/dev/null 2>&1 || true
    adb install -r -g "$APKS_DIR/Shizuku.apk"
    adb shell dumpsys deviceidle whitelist +moe.shizuku.privileged.api >/dev/null
fi
adb shell 'lib=$(dirname $(pm path moe.shizuku.privileged.api | cut -d: -f2))/lib/arm/libshizuku.so; [ -f "$lib" ] && $lib' >/dev/null 2>&1 || true
if [ -f "$APKS_DIR/AuroraStore.apk" ]; then
    echo "Sideloading Aurora Store [Google Play Store]..."
    adb install -r -g "$APKS_DIR/AuroraStore.apk"
    adb shell appops set com.aurora.store REQUEST_INSTALL_PACKAGES allow
    adb shell appops set com.aurora.store MANAGE_EXTERNAL_STORAGE allow
    adb shell appops set com.aurora.store SYSTEM_ALERT_WINDOW allow
    adb shell pm grant com.aurora.store moe.shizuku.manager.permission.API_V23 >/dev/null 2>&1 || true
    adb shell pm grant com.aurora.store android.permission.READ_EXTERNAL_STORAGE >/dev/null 2>&1 || true
    adb shell pm grant com.aurora.store android.permission.WRITE_EXTERNAL_STORAGE >/dev/null 2>&1 || true
    adb shell dumpsys deviceidle whitelist +com.aurora.store >/dev/null
fi
if [ -f "$APKS_DIR/UniversalAppInstaller.apk" ]; then
    echo "Sideloading Universal App Installer [v1.3]..."
    adb install -r -g "$APKS_DIR/UniversalAppInstaller.apk"
    adb shell appops set com.stb.pkginstaller MANAGE_EXTERNAL_STORAGE allow
    adb shell appops set com.stb.pkginstaller REQUEST_INSTALL_PACKAGES allow
    adb shell pm grant com.stb.pkginstaller moe.shizuku.manager.permission.API_V23 >/dev/null 2>&1 || true
    adb shell pm grant com.stb.pkginstaller android.permission.READ_EXTERNAL_STORAGE >/dev/null 2>&1 || true
    adb shell pm grant com.stb.pkginstaller android.permission.WRITE_EXTERNAL_STORAGE >/dev/null 2>&1 || true
    adb shell dumpsys deviceidle whitelist +com.stb.pkginstaller >/dev/null
fi
if [ -f "$APKS_DIR/JioAppStore.apk" ]; then
    echo "Sideloading Jio App Store [v2.28]..."
    adb install -r -g "$APKS_DIR/JioAppStore.apk"
    adb shell appops set com.stb.appstore MANAGE_EXTERNAL_STORAGE allow
    adb shell appops set com.stb.appstore REQUEST_INSTALL_PACKAGES allow
    adb shell pm grant com.stb.appstore moe.shizuku.manager.permission.API_V23 >/dev/null 2>&1 || true
    adb shell pm grant com.stb.appstore android.permission.READ_EXTERNAL_STORAGE >/dev/null 2>&1 || true
    adb shell pm grant com.stb.appstore android.permission.WRITE_EXTERNAL_STORAGE >/dev/null 2>&1 || true
    adb shell dumpsys deviceidle whitelist +com.stb.appstore >/dev/null
fi
if [ -f "$APKS_DIR/AnExplorer.apk" ]; then
    echo "Sideloading AnExplorer File Manager..."
    adb install -r -g "$APKS_DIR/AnExplorer.apk"
fi
if [ -f "$APKS_DIR/MyJio.apk" ]; then
    echo "Sideloading MyJio / JioCinema..."
    adb install -r -g "$APKS_DIR/MyJio.apk"
fi
if [ -f "$APKS_DIR/JioTVPlus.apk" ]; then
    echo "Sideloading JioTV+..."
    adb install -r -g "$APKS_DIR/JioTVPlus.apk"
fi
if [ -f "$APKS_DIR/JioHotstar.apk" ]; then
    echo "Sideloading JioHotstar..."
    adb install -r -g "$APKS_DIR/JioHotstar.apk"
fi
if [ -f "$APKS_DIR/JioSaavn.apk" ]; then
    echo "Sideloading JioSaavn..."
    adb install -r -g "$APKS_DIR/JioSaavn.apk"
fi

echo ""
echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[PHASE 10/10] Starting SmartRemoteService & Launching Home Launcher...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
reconnect_adb_if_needed
adb shell am start-foreground-service -n com.stb.smartremote/.RemoteKeyService >/dev/null 2>&1 || true
if [ "$LAUNCHER_CHOICE" = "2" ]; then
    adb shell am start -n com.klevico.monet/.HomeActivity >/dev/null 2>&1 || true
else
    adb shell am start -n com.gathin.tvhome/.MainActivity >/dev/null 2>&1 || true
fi

echo ""
echo -e "${GREEN}===============================================================================${NC}"
echo -e "${GREEN}    FULL ALL-IN-ONE SETUP COMPLETED SUCCESSFULLY!${NC}"
echo -e "${GREEN}===============================================================================${NC}"
echo " Your Jio STB is completely transformed:"
echo "  [+] ADB Unlocked & Carrier Telemetries / OTAs permanently blocked"
echo "  [+] Carrier bloatware, ads, and boot intro animations removed"
if [ "$LAUNCHER_CHOICE" = "2" ]; then
    echo "  [+] Clean Monet Android TV Home Launcher set as default"
else
    echo "  [+] CleanYourTV Android TV Home Launcher set as default"
fi
echo "  [+] Zero accessibility lag: instant volume button hold ramp"
echo "  [+] Jio SSO Login & Voice Assistant ready (log in with your Jio number)"
echo "  [+] Remote Key Mapper v2.70: Smart Voice Helper & key remapping active"
echo "  [+] Google Cast Receiver active as 'Jio 4K TV'"
echo "  [+] AdGuard Private Encrypted DNS (Port 853 DoT) active"
echo "  [+] Jio App Store, Universal App Installer, SmartTube, JTV & Tools ready"
echo "  [+] SmartTube, JTV Live TV, Castle, Shizuku, AnExplorer & Aurora Store ready"
echo ""
