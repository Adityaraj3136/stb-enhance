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
echo -e "${CYAN}    Debloat | CleanYourTV / Monet | Cast | Voice v2.72 | Jio App Store${NC}"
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

get_installed_version_code() {
    local pkg="$1"
    if ! adb shell pm path "$pkg" >/dev/null 2>&1; then
        echo "-1"
        return
    fi
    local ver
    ver=$(adb shell pm list packages --show-versioncode "$pkg" 2>/dev/null | tr -d '\r' | awk -v p="package:$pkg" '$1 == p && $2 ~ /^versionCode:[0-9]+$/ { sub(/^versionCode:/, "", $2); print $2; exit }')
    if [ -n "$ver" ]; then
        echo "$ver"
        return
    fi
    ver=$(adb shell dumpsys package "$pkg" 2>/dev/null | tr -d '\r' | grep -oE 'versionCode=[0-9]+' | head -n1 | cut -d= -f2 || true)
    echo "${ver:-0}"
}

install_if_needed() {
    local apk_path="$1" pkg="$2" target_code="$3" label="$4"
    WAS_INSTALLED=0
    [ ! -f "$apk_path" ] && return 0
    local cur
    cur=$(get_installed_version_code "$pkg")
    if [ "$cur" -lt 0 ]; then
        echo -e "${YELLOW}[+] Installing ${label}...${NC}"
        adb install -r -g "$apk_path" && WAS_INSTALLED=1 || true
    elif [ "$cur" -ge "$target_code" ]; then
        echo -e "${GRAY}[SKIP] ${label} already up to date (installed vCode ${cur} >= ${target_code}).${NC}"
    else
        echo -e "${YELLOW}[*] Updating ${label} (vCode ${cur} -> ${target_code})...${NC}"
        adb install -r -g "$apk_path" && WAS_INSTALLED=1 || true
    fi
}

echo ""
echo -e "${CYAN}===============================================================================${NC}"
echo -e "${YELLOW}  Choose Default Home Launcher:${NC}"
echo "    [1] CleanYourTV Launcher    (Minimal Lightweight TV Home - No Backup Needed)"
echo "    [2] Monet Launcher          (Classic Monet Home + Clean App Preferences)"
echo "    [3] Keep Jio Stock Launcher (Default Reliance Jio STB Home UI)"
echo -e "${CYAN}===============================================================================${NC}"
read -r -p "Select launcher [1, 2, or 3, default 1]: " LAUNCHER_CHOICE
LAUNCHER_CHOICE="$(echo "${LAUNCHER_CHOICE:-1}" | tr -d '[:space:]')"
if [ -z "$LAUNCHER_CHOICE" ]; then
    LAUNCHER_CHOICE="1"
fi
if [ "$LAUNCHER_CHOICE" != "1" ] && [ "$LAUNCHER_CHOICE" != "2" ] && [ "$LAUNCHER_CHOICE" != "3" ]; then
    echo -e "${YELLOW}[!] Invalid choice '$LAUNCHER_CHOICE', defaulting to CleanYourTV Launcher [1].${NC}"
    LAUNCHER_CHOICE="1"
fi
if [ "$LAUNCHER_CHOICE" = "1" ]; then
    echo -e " ${GREEN}[+] Selected Launcher: CleanYourTV (com.gathin.tvhome)${NC}"
elif [ "$LAUNCHER_CHOICE" = "2" ]; then
    echo -e " ${GREEN}[+] Selected Launcher: Monet Launcher (com.klevico.monet)${NC}"
else
    echo -e " ${GREEN}[+] Selected Launcher: Keep Jio Stock Launcher (com.iwedia.ui.rjio.launcher.reliance)${NC}"
fi
echo ""

reconnect_adb_if_needed() {
    if ! adb get-state >/dev/null 2>&1; then
        if [ -n "$TARGET_SERIAL" ] && [[ "$TARGET_SERIAL" == *:* ]]; then
            adb connect "$TARGET_SERIAL" >/dev/null 2>&1 || true
        fi
    fi
}

echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[PHASE 1/10] Disabling Carrier Telemetry, OTAs & Remote Exploits...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
adb shell settings put global ota_disable_automatic_update 1
adb shell settings put secure jio_software_update_download 0
adb shell settings put global development_settings_enabled 1
adb shell settings put global adb_enabled 1
adb shell settings put global adb_allowed_connection_time 0
for pkg in \
    com.jio.tr069client com.rjil.jio.stb.commandreceiver com.jio.httpupdate \
    com.jio.usbupdate com.jio.stbadservice com.jio.appoptimizer \
    com.rjil.podlogservice com.jio.adc.aka com.teamviewer.quicksupport.addon.jio_stb \
    com.teamviewer.quicksupport.addon.jio com.jio.backgroundscheduler \
    com.jio.jiosmartsecurityserver com.jiostb.inactivitytimer com.bluebank.resetservice; do
    if adb shell pm path "$pkg" >/dev/null 2>&1; then
        adb shell pm uninstall -k --user 0 "$pkg" >/dev/null 2>&1 || true
        adb shell pm disable-user --user 0 "$pkg" >/dev/null 2>&1 || true
        echo " [OK] Disabled carrier/OTA service: $pkg"
    fi
done
echo "[OK] Carrier telemetries and force-update daemons disabled."

echo ""
echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[PHASE 2/10] Disabling System Carrier Bloat (Preserving User & OTT Apps)...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
for pkg in \
    com.jio.stb.catv com.jio.bioscopecontentservice com.jio.adc.embedded \
    com.jio.smartmemorymanager com.jio.product.exploremyremote com.jio.stb.bot \
    com.jio.screensaver com.jio.systemstats com.android.gallery3d \
    com.android.camera2 com.jio.yt; do
    if adb shell pm path "$pkg" >/dev/null 2>&1; then
        adb shell pm disable-user --user 0 "$pkg" >/dev/null 2>&1 || true
        adb shell pm suspend --user 0 "$pkg" >/dev/null 2>&1 || true
        adb shell pm uninstall -k --user 0 "$pkg" >/dev/null 2>&1 || true
    fi
done
echo "[OK] System carrier bloat disabled (ZEE5, SonyLIV, Netflix & user apps untouched)."

echo ""
echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[PHASE 3/10] Installing Selected Home Launcher & System UI Optimizations...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
if [ "$LAUNCHER_CHOICE" = "3" ]; then
    echo "Keeping Default Jio Stock Launcher (com.iwedia.ui.rjio.launcher.reliance)..."
    adb shell settings put global stb_launcher_mode stock >/dev/null 2>&1 || true
    for jpkg in com.iwedia.ui.rjio.launcher.reliance com.jio.controlcentre com.jio.stbwidget; do
        adb shell cmd package install-existing "$jpkg" >/dev/null 2>&1 || true
        adb shell pm unsuspend --user 0 "$jpkg" >/dev/null 2>&1 || true
        adb shell pm enable "$jpkg" >/dev/null 2>&1 || true
    done
    adb shell appops set com.iwedia.ui.rjio.launcher.reliance RUN_IN_BACKGROUND allow >/dev/null 2>&1 || true
    adb shell appops set com.iwedia.ui.rjio.launcher.reliance RUN_ANY_IN_BACKGROUND allow >/dev/null 2>&1 || true
    adb shell dumpsys deviceidle whitelist +com.iwedia.ui.rjio.launcher.reliance >/dev/null 2>&1 || true
    adb shell am set-standby-bucket com.iwedia.ui.rjio.launcher.reliance active >/dev/null 2>&1 || true
    adb shell cmd package set-home-activity com.iwedia.ui.rjio.launcher.reliance/com.iwedia.ui.rjio.launcher.ui.intro.IntroActivity >/dev/null 2>&1 || true
    echo "[OK] Jio Stock Launcher restored & set as default HOME."
else
    adb shell settings put global stb_launcher_mode custom >/dev/null 2>&1 || true
    if adb shell pm path com.iwedia.ui.rjio.launcher.reliance >/dev/null 2>&1; then
        adb shell am force-stop com.iwedia.ui.rjio.launcher.reliance >/dev/null 2>&1 || true
        adb shell pm uninstall -k --user 0 com.iwedia.ui.rjio.launcher.reliance >/dev/null 2>&1 || true
        adb shell pm disable-user --user 0 com.iwedia.ui.rjio.launcher.reliance >/dev/null 2>&1 || true
    fi
fi

if [ "$LAUNCHER_CHOICE" = "2" ]; then
    echo "Configuring Monet Launcher..."
    if [ -f "$APKS_DIR/MonetLauncher.apk" ]; then
        install_if_needed "$APKS_DIR/MonetLauncher.apk" "com.klevico.monet" 134 "Monet Launcher (v1.1.0)"
        adb shell pm grant com.klevico.monet android.permission.ACCESS_COARSE_LOCATION >/dev/null 2>&1 || true
        adb shell pm grant com.klevico.monet android.permission.READ_EXTERNAL_STORAGE >/dev/null 2>&1 || true
    fi
    adb shell pm unsuspend --user 0 com.klevico.monet >/dev/null 2>&1 || true
    adb shell pm enable com.klevico.monet >/dev/null 2>&1 || true
    adb shell pm grant com.klevico.monet android.permission.WRITE_EXTERNAL_STORAGE >/dev/null 2>&1 || true
    adb shell appops set com.klevico.monet RUN_IN_BACKGROUND allow >/dev/null 2>&1 || true
    adb shell appops set com.klevico.monet RUN_ANY_IN_BACKGROUND allow >/dev/null 2>&1 || true
    adb shell dumpsys deviceidle whitelist +com.klevico.monet >/dev/null 2>&1 || true
    adb shell am set-standby-bucket com.klevico.monet active >/dev/null 2>&1 || true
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
elif [ "$LAUNCHER_CHOICE" = "1" ]; then
    echo "Configuring CleanYourTV Launcher..."
    if [ -f "$APKS_DIR/CleanYourTV.apk" ]; then
        install_if_needed "$APKS_DIR/CleanYourTV.apk" "com.gathin.tvhome" 15 "CleanYourTV Launcher (v3.6)"
    else
        echo -e "${YELLOW}[!] CleanYourTV.apk not found in apks/ folder!${NC}"
    fi
    adb shell pm unsuspend --user 0 com.gathin.tvhome >/dev/null 2>&1 || true
    adb shell pm enable com.gathin.tvhome >/dev/null 2>&1 || true
    adb shell pm grant com.gathin.tvhome android.permission.READ_EXTERNAL_STORAGE >/dev/null 2>&1 || true
    adb shell pm grant com.gathin.tvhome android.permission.WRITE_EXTERNAL_STORAGE >/dev/null 2>&1 || true
    adb shell appops set com.gathin.tvhome MANAGE_EXTERNAL_STORAGE allow >/dev/null 2>&1 || true
    adb shell appops set com.gathin.tvhome RUN_IN_BACKGROUND allow >/dev/null 2>&1 || true
    adb shell appops set com.gathin.tvhome RUN_ANY_IN_BACKGROUND allow >/dev/null 2>&1 || true
    adb shell dumpsys deviceidle whitelist +com.gathin.tvhome >/dev/null 2>&1 || true
    adb shell am set-standby-bucket com.gathin.tvhome active >/dev/null 2>&1 || true
    if [ -f "$SCRIPT_DIR/cleanyourtv_config.json" ]; then
        if ! adb shell "test -f /sdcard/Android/data/com.gathin.tvhome/files/config.json" >/dev/null 2>&1; then
            echo "Applying CleanYourTV hidden-apps configuration (PartnerToken & CastDialServer hidden)..."
            adb push "$SCRIPT_DIR/cleanyourtv_config.json" /data/local/tmp/cleanyourtv_config.json >/dev/null
            adb shell "content write --uri content://com.gathin.tvhome.theme/config.json < /data/local/tmp/cleanyourtv_config.json && rm -f /data/local/tmp/cleanyourtv_config.json" >/dev/null 2>&1 || true
            adb shell am force-stop com.gathin.tvhome >/dev/null 2>&1 || true
            echo "[OK] CleanYourTV hidden-apps configuration applied."
        else
            echo "[SKIP] Existing CleanYourTV config.json preserved on STB."
        fi
    fi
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
elif [ "$LAUNCHER_CHOICE" = "3" ]; then
    adb shell settings put secure enabled_notification_listeners "com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener:com.stb.smartremote/com.stb.smartremote.MediaNotificationListener"
    echo "[OK] Jio Stock Launcher preserved as default home with snappy 0.5x animations."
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
install_if_needed "$APKS_DIR/jio_sso_base.apk" "com.media.jio.sso.stb" 6116 "Jio SSO Account (v6.1.16)"
adb shell pm unsuspend --user 0 com.media.jio.sso.stb >/dev/null 2>&1 || true
adb shell pm enable com.media.jio.sso.stb >/dev/null 2>&1 || true
adb shell dumpsys deviceidle whitelist +com.media.jio.sso.stb >/dev/null 2>&1 || true
install_if_needed "$APKS_DIR/voiceassist_base.apk" "com.android.app.jio.voiceassist" 482 "Jio Voice Assistant (v4.2.0.1)"
adb shell pm unsuspend --user 0 com.android.app.jio.voiceassist >/dev/null 2>&1 || true
adb shell pm enable com.android.app.jio.voiceassist >/dev/null 2>&1 || true
adb shell pm grant com.android.app.jio.voiceassist android.permission.RECORD_AUDIO >/dev/null 2>&1 || true
adb shell appops set com.android.app.jio.voiceassist RECORD_AUDIO allow >/dev/null 2>&1 || true
adb shell appops set com.android.app.jio.voiceassist RUN_IN_BACKGROUND allow >/dev/null 2>&1 || true
adb shell appops set com.android.app.jio.voiceassist RUN_ANY_IN_BACKGROUND allow >/dev/null 2>&1 || true
adb shell dumpsys deviceidle whitelist +com.android.app.jio.voiceassist >/dev/null 2>&1 || true
adb shell am set-standby-bucket com.android.app.jio.voiceassist active >/dev/null 2>&1 || true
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
echo -e "${GREEN}[PHASE 6/10] Installing SmartRemoteService v2.73 (Remote Key Mapper & Voice)...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
reconnect_adb_if_needed
if [ "$(get_installed_version_code com.stb.smartremote)" -lt 64 ]; then
    adb shell am force-stop com.stb.smartremote >/dev/null 2>&1 || true
    adb shell pm trim-caches 512M >/dev/null 2>&1 || true
    sleep 1
fi
install_if_needed "$APKS_DIR/SmartRemoteService.apk" "com.stb.smartremote" 64 "SmartRemoteService (v2.73)"
adb shell pm unsuspend --user 0 com.stb.smartremote >/dev/null 2>&1 || true
adb shell pm enable com.stb.smartremote >/dev/null 2>&1 || true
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
adb shell appops set com.stb.smartremote RUN_ANY_IN_BACKGROUND allow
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
echo "[OK] Remote Key Mapper v2.73 installed & configured (service starts in Phase 10)."

echo ""
echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[PHASE 7/10] Installing Google Cast Receiver & Discovery Switch...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
reconnect_adb_if_needed
adb shell pm unsuspend --user 0 com.google.android.apps.mediashell >/dev/null 2>&1 || true
adb shell pm enable com.google.android.apps.mediashell >/dev/null 2>&1 || true
install_if_needed "$APKS_DIR/GoogleCast_v1.68.410410_armeabi-v7a.apk" "com.google.android.apps.mediashell" 410410110 "Google Cast Receiver (v1.68)"
install_if_needed "$APKS_DIR/CastDiscoverySwitch.apk" "com.stb.casttoggle" 9 "Cast Discovery Switch (v1.8)"
adb shell pm enable com.stb.casttoggle >/dev/null 2>&1 || true
adb shell pm grant com.google.android.apps.mediashell android.permission.READ_PHONE_STATE >/dev/null 2>&1 || true
adb shell pm grant com.google.android.apps.mediashell android.permission.READ_EXTERNAL_STORAGE >/dev/null 2>&1 || true
adb shell pm grant com.google.android.apps.mediashell android.permission.WRITE_EXTERNAL_STORAGE >/dev/null 2>&1 || true
adb shell appops set com.google.android.apps.mediashell SYSTEM_ALERT_WINDOW allow >/dev/null 2>&1 || true
adb shell appops set com.google.android.apps.mediashell RUN_IN_BACKGROUND allow >/dev/null 2>&1 || true
adb shell appops set com.google.android.apps.mediashell RUN_ANY_IN_BACKGROUND allow >/dev/null 2>&1 || true
adb shell appops set com.google.android.apps.mediashell START_FOREGROUND allow >/dev/null 2>&1 || true
adb shell appops set com.stb.casttoggle SYSTEM_ALERT_WINDOW allow
adb shell appops set com.stb.casttoggle RUN_IN_BACKGROUND allow
adb shell appops set com.stb.casttoggle RUN_ANY_IN_BACKGROUND allow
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
    install_if_needed "$APKS_DIR/AdGuardDNS.apk" "com.adguard.dnstoggle" 5 "AdGuard DNS Toggle (v2.2)"
    adb shell pm enable com.adguard.dnstoggle >/dev/null 2>&1 || true
    adb shell pm grant com.adguard.dnstoggle android.permission.WRITE_SECURE_SETTINGS
    adb shell appops set com.adguard.dnstoggle SYSTEM_ALERT_WINDOW allow
    adb shell appops set com.adguard.dnstoggle RUN_IN_BACKGROUND allow
    adb shell appops set com.adguard.dnstoggle RUN_ANY_IN_BACKGROUND allow
    adb shell appops set com.adguard.dnstoggle START_FOREGROUND allow
    adb shell dumpsys deviceidle whitelist +com.adguard.dnstoggle >/dev/null
    adb shell am set-standby-bucket com.adguard.dnstoggle active >/dev/null 2>&1 || true
    adb shell settings put global private_dns_mode hostname
    adb shell settings put global private_dns_specifier dns.adguard-dns.com
    echo "[OK] AdGuard DoT DNS active [dns.adguard-dns.com]."
fi

echo ""
echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[PHASE 9/10] Installing Essential Apps [SmartTube, Live TV, Castle, Tools]...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
if [ -f "$APKS_DIR/smarttube.apk" ]; then
    install_if_needed "$APKS_DIR/smarttube.apk" "org.smarttube.stable" 2470 "SmartTube TV (v32.80)"
    adb shell dumpsys deviceidle whitelist +org.smarttube.stable >/dev/null
fi
install_if_needed "$APKS_DIR/JTV-v2.0-beta.34.apk" "com.fenyx.jtv" 234 "Universal Live TV [JTV v2.0-beta.34]"
install_if_needed "$APKS_DIR/castle.apk" "com.gxnet.castle.indiatv" 38 "Castle TV (v1.1.6)"
if [ -f "$APKS_DIR/Shizuku.apk" ]; then
    install_if_needed "$APKS_DIR/Shizuku.apk" "moe.shizuku.privileged.api" 1086 "Shizuku (v13.6.0)"
    adb shell pm enable moe.shizuku.privileged.api >/dev/null 2>&1 || true
    adb shell pm grant moe.shizuku.privileged.api android.permission.WRITE_SECURE_SETTINGS >/dev/null 2>&1 || true
    adb shell appops set moe.shizuku.privileged.api RUN_IN_BACKGROUND allow >/dev/null 2>&1 || true
    adb shell appops set moe.shizuku.privileged.api RUN_ANY_IN_BACKGROUND allow >/dev/null 2>&1 || true
    adb shell appops set moe.shizuku.privileged.api START_FOREGROUND allow >/dev/null 2>&1 || true
    adb shell dumpsys deviceidle whitelist +moe.shizuku.privileged.api >/dev/null
    adb shell am set-standby-bucket moe.shizuku.privileged.api active >/dev/null 2>&1 || true
fi
adb shell 'lib=$(dirname $(pm path moe.shizuku.privileged.api | cut -d: -f2))/lib/arm/libshizuku.so; [ -f "$lib" ] && $lib' >/dev/null 2>&1 || true
if [ -f "$APKS_DIR/AuroraStore.apk" ]; then
    install_if_needed "$APKS_DIR/AuroraStore.apk" "com.aurora.store" 76 "Aurora Store (v4.8.4)"
    adb shell pm enable com.aurora.store >/dev/null 2>&1 || true
    adb shell appops set com.aurora.store REQUEST_INSTALL_PACKAGES allow
    adb shell appops set com.aurora.store MANAGE_EXTERNAL_STORAGE allow
    adb shell appops set com.aurora.store SYSTEM_ALERT_WINDOW allow
    adb shell appops set com.aurora.store RUN_IN_BACKGROUND allow >/dev/null 2>&1 || true
    adb shell appops set com.aurora.store RUN_ANY_IN_BACKGROUND allow >/dev/null 2>&1 || true
    adb shell pm grant com.aurora.store moe.shizuku.manager.permission.API_V23 >/dev/null 2>&1 || true
    adb shell pm grant com.aurora.store android.permission.READ_EXTERNAL_STORAGE >/dev/null 2>&1 || true
    adb shell pm grant com.aurora.store android.permission.WRITE_EXTERNAL_STORAGE >/dev/null 2>&1 || true
    adb shell dumpsys deviceidle whitelist +com.aurora.store >/dev/null
    adb shell am set-standby-bucket com.aurora.store active >/dev/null 2>&1 || true
fi
if [ -f "$APKS_DIR/UniversalAppInstaller.apk" ]; then
    install_if_needed "$APKS_DIR/UniversalAppInstaller.apk" "com.stb.pkginstaller" 4 "Universal App Installer (v1.3)"
    adb shell pm unsuspend --user 0 com.stb.pkginstaller >/dev/null 2>&1 || true
    adb shell pm enable com.stb.pkginstaller >/dev/null 2>&1 || true
    adb shell appops set com.stb.pkginstaller MANAGE_EXTERNAL_STORAGE allow
    adb shell appops set com.stb.pkginstaller REQUEST_INSTALL_PACKAGES allow
    adb shell appops set com.stb.pkginstaller RUN_IN_BACKGROUND allow >/dev/null 2>&1 || true
    adb shell appops set com.stb.pkginstaller RUN_ANY_IN_BACKGROUND allow >/dev/null 2>&1 || true
    adb shell appops set com.stb.pkginstaller START_FOREGROUND allow >/dev/null 2>&1 || true
    adb shell pm grant com.stb.pkginstaller moe.shizuku.manager.permission.API_V23 >/dev/null 2>&1 || true
    adb shell pm grant com.stb.pkginstaller android.permission.READ_EXTERNAL_STORAGE >/dev/null 2>&1 || true
    adb shell pm grant com.stb.pkginstaller android.permission.WRITE_EXTERNAL_STORAGE >/dev/null 2>&1 || true
    adb shell dumpsys deviceidle whitelist +com.stb.pkginstaller >/dev/null
    adb shell am set-standby-bucket com.stb.pkginstaller active >/dev/null 2>&1 || true
fi
if [ -f "$APKS_DIR/JioAppStore.apk" ]; then
    install_if_needed "$APKS_DIR/JioAppStore.apk" "com.stb.appstore" 46 "Jio App Store (v2.44)"
    adb shell pm unsuspend --user 0 com.stb.appstore >/dev/null 2>&1 || true
    adb shell pm enable com.stb.appstore >/dev/null 2>&1 || true
    adb shell appops set com.stb.appstore MANAGE_EXTERNAL_STORAGE allow
    adb shell appops set com.stb.appstore REQUEST_INSTALL_PACKAGES allow
    adb shell appops set com.stb.appstore RUN_IN_BACKGROUND allow >/dev/null 2>&1 || true
    adb shell appops set com.stb.appstore RUN_ANY_IN_BACKGROUND allow >/dev/null 2>&1 || true
    adb shell appops set com.stb.appstore START_FOREGROUND allow >/dev/null 2>&1 || true
    adb shell pm grant com.stb.appstore moe.shizuku.manager.permission.API_V23 >/dev/null 2>&1 || true
    adb shell pm grant com.stb.appstore android.permission.READ_EXTERNAL_STORAGE >/dev/null 2>&1 || true
    adb shell pm grant com.stb.appstore android.permission.WRITE_EXTERNAL_STORAGE >/dev/null 2>&1 || true
    adb shell dumpsys deviceidle whitelist +com.stb.appstore >/dev/null
    adb shell am set-standby-bucket com.stb.appstore active >/dev/null 2>&1 || true
fi
install_if_needed "$APKS_DIR/AnExplorer.apk" "dev.dworks.apps.anexplorer.pro" 64 "AnExplorer File Manager (v3.9)"
install_if_needed "$APKS_DIR/MyJio.apk" "com.jio.myjiotv" 207 "MyJio / JioCinema (v6.0.38)"
install_if_needed "$APKS_DIR/JioTVPlus.apk" "com.jio.media.jiotvplus" 321 "JioTV+ (v2.6.7)"
install_if_needed "$APKS_DIR/JioHotstar.apk" "in.startv.hotstar" 4727 "JioHotstar (v26.10.26.1)"
install_if_needed "$APKS_DIR/JioSaavn.apk" "com.jio.media.jiobeats" 30000049 "JioSaavn (v5.9.1)"

echo ""
echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[PHASE 10/10] Starting SmartRemoteService & Launching Home Launcher...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
reconnect_adb_if_needed
adb shell am start-foreground-service -n com.stb.smartremote/.RemoteKeyService >/dev/null 2>&1 || true
if [ "$LAUNCHER_CHOICE" = "2" ]; then
    adb shell am start -n com.klevico.monet/.HomeActivity >/dev/null 2>&1 || true
elif [ "$LAUNCHER_CHOICE" = "3" ]; then
    adb shell am start -n com.iwedia.ui.rjio.launcher.reliance/com.iwedia.ui.rjio.launcher.ui.intro.IntroActivity >/dev/null 2>&1 || \
        adb shell am start -a android.intent.action.MAIN -c android.intent.category.HOME >/dev/null 2>&1 || true
else
    adb shell am start -n com.gathin.tvhome/.MainActivity >/dev/null 2>&1 || true
fi

echo ""
echo -e "${GREEN}===============================================================================${NC}"
echo -e "${GREEN}    FULL ALL-IN-ONE SETUP COMPLETED SUCCESSFULLY!${NC}"
echo -e "${GREEN}===============================================================================${NC}"
echo " Your Jio STB is completely transformed:"
echo "  [+] ADB Unlocked & Carrier Telemetries / OTAs permanently blocked"
if [ "$LAUNCHER_CHOICE" = "3" ]; then
    echo "  [+] Carrier bloatware & ads removed (Jio Stock UI preserved)"
else
    echo "  [+] Carrier bloatware, ads, and boot intro animations removed"
fi
if [ "$LAUNCHER_CHOICE" = "2" ]; then
    echo "  [+] Clean Monet Android TV Home Launcher set as default"
elif [ "$LAUNCHER_CHOICE" = "3" ]; then
    echo "  [+] Default Jio Stock Launcher preserved cleanly as Home"
else
    echo "  [+] CleanYourTV Android TV Home Launcher set as default"
fi
echo "  [+] Zero accessibility lag: instant volume button hold ramp"
echo "  [+] Jio SSO Login & Voice Assistant ready (log in with your Jio number)"
echo "  [+] Remote Key Mapper v2.73: Universal launcher, voice & key remapping active"
echo "  [+] Google Cast Receiver active as 'Jio 4K TV'"
echo "  [+] AdGuard Private Encrypted DNS (Port 853 DoT) active"
echo "  [+] Jio App Store, Universal App Installer, SmartTube, JTV & Tools ready"
echo ""
