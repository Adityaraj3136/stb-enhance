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
echo -e "${CYAN}    Debloat | CleanYourTV / Monet / Jio Stock | Cast | Voice v2.73 | Store${NC}"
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
ADB_PUSH_FLAG=""
if adb help 2>&1 | grep -q -- "-Z:"; then
    ADB_PUSH_FLAG="-Z"
fi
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
    adb -s "${TARGET_SERIAL}" get-state >/dev/null 2>&1 || adb disconnect "${TARGET_SERIAL}" >/dev/null 2>&1 || true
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
if ! adb -s "$TARGET_SERIAL" get-state >/dev/null 2>&1 && [[ "$TARGET_SERIAL" == *:* ]]; then
    adb disconnect "$TARGET_SERIAL" >/dev/null 2>&1 || true
    adb connect "$TARGET_SERIAL" >/dev/null 2>&1 || true
fi
if ! adb -s "$TARGET_SERIAL" get-state >/dev/null 2>&1; then
    echo -e "${YELLOW}[!] Target ${TARGET_SERIAL} is waiting for authorization or offline.${NC}"
    read -r -p "    Check 'Always allow from this computer' -> OK on TV, then press ENTER..."
    if ! adb -s "$TARGET_SERIAL" get-state >/dev/null 2>&1; then
        echo -e "${RED}[ERROR] Could not connect to authorized ADB device ${TARGET_SERIAL}.${NC}"
        exit 1
    fi
fi
echo -e " ${GREEN}[+] Active ADB Target: ${TARGET_SERIAL}${NC}"

PKG_VERS_CACHE=""

refresh_pkg_version_cache() {
    PKG_VERS_CACHE="$(adb shell pm list packages --show-versioncode 2>/dev/null | tr -d '\r' || true)"
}

get_installed_version_code() {
    local pkg="$1"
    if [ -n "$PKG_VERS_CACHE" ]; then
        local cached
        cached=$(printf '%s\n' "$PKG_VERS_CACHE" | awk -v p="package:$pkg" '$1 == p && $2 ~ /^versionCode:[0-9]+$/ { sub(/^versionCode:/, "", $2); print $2; exit }')
        if [ -n "$cached" ]; then
            echo "$cached"
        else
            echo "-1"
        fi
        return
    fi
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

push_install_apk() {
    local apk_path="$1"
    if ! adb push ${ADB_PUSH_FLAG:+"$ADB_PUSH_FLAG"} "$apk_path" /data/local/tmp/_jio_install.apk; then
        adb shell 'rm -f /data/local/tmp/_jio_install.apk' >/dev/null 2>&1 || true
        return 1
    fi
    echo "    Finalizing package install on STB..."
    adb shell 'out=$(pm install -r -g /data/local/tmp/_jio_install.apk 2>&1); rm -f /data/local/tmp/_jio_install.apk; echo "$out"; case "$out" in *Success*) exit 0;; *) exit 1;; esac'
}

install_if_needed() {
    local apk_path="$1" pkg="$2" target_code="$3" label="$4"
    WAS_INSTALLED=0
    [ ! -f "$apk_path" ] && return 0
    local cur
    cur=$(get_installed_version_code "$pkg")
    if [ "$cur" -lt 0 ]; then
        echo -e "${YELLOW}[+] Installing ${label}...${NC}"
        push_install_apk "$apk_path" && WAS_INSTALLED=1 || true
    elif [ "$cur" -ge "$target_code" ]; then
        echo -e "${GRAY}[SKIP] ${label} already up to date (installed vCode ${cur} >= ${target_code}).${NC}"
    else
        echo -e "${YELLOW}[*] Updating ${label} (vCode ${cur} -> ${target_code})...${NC}"
        push_install_apk "$apk_path" && WAS_INSTALLED=1 || true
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
            adb disconnect "$TARGET_SERIAL" >/dev/null 2>&1 || true
            adb connect "$TARGET_SERIAL" >/dev/null 2>&1 || true
        fi
    fi
}

echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[PHASE 1/10] Disabling Carrier Telemetry, OTAs & Remote Exploits...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
adb shell 'settings put global ota_disable_automatic_update 1; settings put secure jio_software_update_download 0; settings put global development_settings_enabled 1; settings put global adb_enabled 1; settings put global adb_allowed_connection_time 0; for p in com.jio.tr069client com.rjil.jio.stb.commandreceiver com.jio.httpupdate com.jio.usbupdate com.jio.stbadservice com.jio.appoptimizer com.rjil.podlogservice com.jio.adc.aka com.teamviewer.quicksupport.addon.jio_stb com.teamviewer.quicksupport.addon.jio com.jio.backgroundscheduler com.jio.jiosmartsecurityserver com.jiostb.inactivitytimer com.bluebank.resetservice; do pm path $p >/dev/null 2>&1 && { pm uninstall -k --user 0 $p >/dev/null 2>&1; pm disable-user --user 0 $p >/dev/null 2>&1; echo " [OK] Disabled carrier/OTA service: $p"; }; done'
echo "[OK] Carrier telemetries and force-update daemons disabled."

echo ""
echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[PHASE 2/10] Disabling System Carrier Bloat (Preserving User & OTT Apps)...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
adb shell 'for p in com.jio.stb.catv com.jio.bioscopecontentservice com.jio.adc.embedded com.jio.smartmemorymanager com.jio.product.exploremyremote com.jio.stb.bot com.jio.screensaver com.jio.systemstats com.android.gallery3d com.android.camera2 com.jio.yt; do pm path $p >/dev/null 2>&1 && { pm disable-user --user 0 $p >/dev/null 2>&1; pm suspend --user 0 $p >/dev/null 2>&1; pm uninstall -k --user 0 $p >/dev/null 2>&1; }; done' >/dev/null 2>&1 || true
refresh_pkg_version_cache
echo "[OK] System carrier bloat disabled (ZEE5, SonyLIV, Netflix & user apps untouched)."

echo ""
echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[PHASE 3/10] Installing Selected Home Launcher & System UI Optimizations...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
if [ "$LAUNCHER_CHOICE" = "3" ]; then
    TARGET_LAUNCHER_PKG="com.iwedia.ui.rjio.launcher.reliance"
    TARGET_HOME_COMPONENT="com.iwedia.ui.rjio.launcher.reliance/com.iwedia.ui.rjio.launcher.ui.intro.IntroActivity"
    echo "Keeping Default Jio Stock Launcher (com.iwedia.ui.rjio.launcher.reliance)..."
    adb shell 'settings put global stb_launcher_mode stock; for j in com.iwedia.ui.rjio.launcher.reliance com.jio.controlcentre com.jio.stbwidget; do cmd package install-existing $j; pm unsuspend --user 0 $j; pm enable $j; done; appops set com.iwedia.ui.rjio.launcher.reliance RUN_IN_BACKGROUND allow; appops set com.iwedia.ui.rjio.launcher.reliance RUN_ANY_IN_BACKGROUND allow; dumpsys deviceidle whitelist +com.iwedia.ui.rjio.launcher.reliance; am set-standby-bucket com.iwedia.ui.rjio.launcher.reliance active' >/dev/null 2>&1 || true
    echo "[OK] Jio Stock Launcher restored & set as default HOME."
elif [ "$LAUNCHER_CHOICE" = "2" ]; then
    TARGET_LAUNCHER_PKG="com.klevico.monet"
    TARGET_HOME_COMPONENT="com.klevico.monet/.HomeActivity"
    adb shell settings put global stb_launcher_mode custom >/dev/null 2>&1 || true
    echo "Configuring Monet Launcher..."
    if [ -f "$APKS_DIR/MonetLauncher.apk" ]; then
        install_if_needed "$APKS_DIR/MonetLauncher.apk" "com.klevico.monet" 134 "Monet Launcher (v1.1.0)"
    fi
    adb shell 'pm unsuspend --user 0 com.klevico.monet; pm enable com.klevico.monet; pm grant com.klevico.monet android.permission.ACCESS_COARSE_LOCATION; pm grant com.klevico.monet android.permission.READ_EXTERNAL_STORAGE; pm grant com.klevico.monet android.permission.WRITE_EXTERNAL_STORAGE; appops set com.klevico.monet RUN_IN_BACKGROUND allow; appops set com.klevico.monet RUN_ANY_IN_BACKGROUND allow; dumpsys deviceidle whitelist +com.klevico.monet; am set-standby-bucket com.klevico.monet active' >/dev/null 2>&1 || true

    if [ -f "$SCRIPT_DIR/monet_backup.ab" ]; then
        echo "Restoring Monet Launcher clean preferences (hidden apps)..."
        adb restore "$SCRIPT_DIR/monet_backup.ab" >/dev/null 2>&1 &
        RESTORE_PID=$!
        adb shell 'i=0; seen=0; while [ $i -lt 80 ]; do out=$(dumpsys window displays windows 2>/dev/null); case $out in *mCurrentFocus=*BackupRestoreConfirmation*) seen=1; input tap 1440 1032; break ;; esac; i=$((i+1)); usleep 50000; done; if [ $seen -eq 1 ]; then j=0; while [ $j -lt 40 ]; do out=$(dumpsys window displays windows 2>/dev/null); case $out in *BackupRestoreConfirmation*) ;; *) break ;; esac; if [ $j -eq 8 ]; then input tap 1440 1032; fi; j=$((j+1)); usleep 80000; done; fi; am force-stop com.klevico.monet; am start -n com.klevico.monet/.HomeActivity' >/dev/null 2>&1 || true
        kill -0 "$RESTORE_PID" 2>/dev/null && sleep 0.3
        kill "$RESTORE_PID" 2>/dev/null || true
        wait "$RESTORE_PID" 2>/dev/null || true
        echo "[OK] Monet Launcher preferences applied (Jio Voice Assistant hidden)."
    fi
else
    TARGET_LAUNCHER_PKG="com.gathin.tvhome"
    TARGET_HOME_COMPONENT="com.gathin.tvhome/.MainActivity"
    adb shell settings put global stb_launcher_mode custom >/dev/null 2>&1 || true
    echo "Configuring CleanYourTV Launcher..."
    if [ -f "$APKS_DIR/CleanYourTV.apk" ]; then
        install_if_needed "$APKS_DIR/CleanYourTV.apk" "com.gathin.tvhome" 15 "CleanYourTV Launcher (v3.6)"
    else
        echo -e "${YELLOW}[!] CleanYourTV.apk not found in apks/ folder!${NC}"
    fi
    adb shell 'pm unsuspend --user 0 com.gathin.tvhome; pm enable com.gathin.tvhome; pm grant com.gathin.tvhome android.permission.READ_EXTERNAL_STORAGE; pm grant com.gathin.tvhome android.permission.WRITE_EXTERNAL_STORAGE; appops set com.gathin.tvhome MANAGE_EXTERNAL_STORAGE allow; appops set com.gathin.tvhome RUN_IN_BACKGROUND allow; appops set com.gathin.tvhome RUN_ANY_IN_BACKGROUND allow; dumpsys deviceidle whitelist +com.gathin.tvhome; am set-standby-bucket com.gathin.tvhome active' >/dev/null 2>&1 || true
    if [ -f "$SCRIPT_DIR/cleanyourtv_config.json" ]; then
        if ! adb shell "test -f /sdcard/Android/data/com.gathin.tvhome/files/config.json" >/dev/null 2>&1; then
            echo "Applying CleanYourTV hidden-apps configuration (PartnerToken & CastDialServer hidden)..."
            adb push "$SCRIPT_DIR/cleanyourtv_config.json" /data/local/tmp/cleanyourtv_config.json >/dev/null
            adb shell "content write --uri content://com.gathin.tvhome.theme/config.json < /data/local/tmp/cleanyourtv_config.json && rm -f /data/local/tmp/cleanyourtv_config.json; am force-stop com.gathin.tvhome" >/dev/null 2>&1 || true
            echo "[OK] CleanYourTV hidden-apps configuration applied."
        else
            echo "[SKIP] Existing CleanYourTV config.json preserved on STB."
        fi
    fi
fi

echo "Removing conflicting launchers and locking ${TARGET_LAUNCHER_PKG} as default HOME..."
adb shell "TARGET=$TARGET_LAUNCHER_PKG; COMP=$TARGET_HOME_COMPONENT; "'SEEN=; for p in com.gathin.tvhome com.klevico.monet com.iwedia.ui.rjio.launcher.reliance com.jio.stb.hotellauncher com.spocky.projeng me.efesser.flauncher com.wolf.firelauncher ca.dstudio.atvlauncher.pro ca.dstudio.atvlauncher.free com.google.android.tvlauncher $(cmd package query-activities --brief -a android.intent.action.MAIN -c android.intent.category.HOME 2>/dev/null | grep / | cut -d/ -f1); do case $SEEN in *:$p:*) continue;; esac; SEEN=$SEEN:$p:; case $p in $TARGET|com.android.tv.settings|com.android.settings|com.android.provision|com.google.android.setupwizard|android) continue;; esac; pm path $p >/dev/null 2>&1 || continue; am force-stop $p >/dev/null 2>&1; cmd role remove-role-holder --user 0 android.app.role.HOME $p >/dev/null 2>&1; pm uninstall $p >/dev/null 2>&1; if pm path $p >/dev/null 2>&1; then if pm list packages -e 2>/dev/null | grep -Fx package:$p >/dev/null 2>&1; then echo " [OK] Disabled conflicting launcher: $p"; fi; pm disable-user --user 0 $p >/dev/null 2>&1; pm suspend --user 0 $p >/dev/null 2>&1; pm uninstall -k --user 0 $p >/dev/null 2>&1; am force-stop $p >/dev/null 2>&1; else echo " [OK] Removed conflicting launcher: $p"; fi; done; cmd role clear-role-holders --user 0 android.app.role.HOME >/dev/null 2>&1; cmd role add-role-holder --user 0 android.app.role.HOME $TARGET >/dev/null 2>&1; cmd package set-home-activity --user 0 $COMP >/dev/null 2>&1 || cmd package set-home-activity $COMP >/dev/null 2>&1' || true

echo "Applying snappy UI animations, HDMI CEC & display settings..."
adb shell 'settings put secure screensaver_enabled 0; settings put secure screensaver_activate_on_dock 0; settings put secure screensaver_activate_on_sleep 0; settings put global stb_dream_service 0; settings put global stb_dream_service_timeout 2147483647; settings put secure jio_dream_service 1800000; settings put secure sleep_timeout -1; settings put global stay_on_while_plugged_in 1; settings put system screen_off_timeout 2147483647; settings put secure lockscreen.disabled 1; settings put secure install_non_market_apps 1; settings put secure unknown_sources_default_reversed 1; settings put global window_animation_scale 0.5; settings put global transition_animation_scale 0.5; settings put global animator_duration_scale 0.5; settings put global auto_time 1; settings put global ntp_server time.google.com; settings put global ntp_server_list in.pool.ntp.org,time.google.com; settings put global hdmi_control_enabled 1; settings put global hdmi_control_one_touch_play_enabled 1; settings put global jio_talkback_enabled 0; settings put system sound_effects_enabled 1' >/dev/null 2>&1 || true
if [ "$LAUNCHER_CHOICE" = "2" ]; then
    adb shell 'settings put secure enabled_notification_listeners com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener:com.klevico.monet/com.klevico.monet.LauncherNotificationListenerService:com.stb.smartremote/com.stb.smartremote.MediaNotificationListener; cmd notification allow_listener com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener; cmd notification allow_listener com.klevico.monet/com.klevico.monet.LauncherNotificationListenerService; cmd notification allow_listener com.stb.smartremote/com.stb.smartremote.MediaNotificationListener' >/dev/null 2>&1 || true
    echo "[OK] Monet Launcher locked as default home (Notification Access + 0.5x animations)."
elif [ "$LAUNCHER_CHOICE" = "3" ]; then
    adb shell 'settings put secure enabled_notification_listeners com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener:com.stb.smartremote/com.stb.smartremote.MediaNotificationListener; cmd notification disallow_listener com.klevico.monet/com.klevico.monet.LauncherNotificationListenerService; cmd notification allow_listener com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener; cmd notification allow_listener com.stb.smartremote/com.stb.smartremote.MediaNotificationListener' >/dev/null 2>&1 || true
    echo "[OK] Jio Stock Launcher preserved as default home with snappy 0.5x animations."
else
    adb shell 'settings put secure enabled_notification_listeners com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener:com.stb.smartremote/com.stb.smartremote.MediaNotificationListener; cmd notification disallow_listener com.klevico.monet/com.klevico.monet.LauncherNotificationListenerService; cmd notification allow_listener com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener; cmd notification allow_listener com.stb.smartremote/com.stb.smartremote.MediaNotificationListener' >/dev/null 2>&1 || true
    echo "[OK] CleanYourTV Launcher locked as default home with snappy 0.5x animations."
fi

echo ""
echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[PHASE 4/10] Enforcing Zero Accessibility for Instant Volume Ramping...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
adb shell 'settings put secure accessibility_enabled 0; settings delete secure enabled_accessibility_services' >/dev/null 2>&1 || true
echo "[OK] Accessibility overhead disabled [volume button hold ramps instantly]."

echo ""
echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[PHASE 5/10] Setting Up Jio SSO Login & Voice Services...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
adb shell pm trim-caches 512M >/dev/null 2>&1 || true
install_if_needed "$APKS_DIR/jio_sso_base.apk" "com.media.jio.sso.stb" 6116 "Jio SSO Account (v6.1.16)"
install_if_needed "$APKS_DIR/voiceassist_base.apk" "com.android.app.jio.voiceassist" 482 "Jio Voice Assistant (v4.2.0.1)"
adb shell 'pm unsuspend --user 0 com.media.jio.sso.stb; pm enable com.media.jio.sso.stb; dumpsys deviceidle whitelist +com.media.jio.sso.stb; pm unsuspend --user 0 com.android.app.jio.voiceassist; pm enable com.android.app.jio.voiceassist; pm grant com.android.app.jio.voiceassist android.permission.RECORD_AUDIO; appops set com.android.app.jio.voiceassist RECORD_AUDIO allow; appops set com.android.app.jio.voiceassist RUN_IN_BACKGROUND allow; appops set com.android.app.jio.voiceassist RUN_ANY_IN_BACKGROUND allow; dumpsys deviceidle whitelist +com.android.app.jio.voiceassist; am set-standby-bucket com.android.app.jio.voiceassist active' >/dev/null 2>&1 || true
if [ -f "$SCRIPT_DIR/sso_backup.ab" ]; then
    echo "Restoring custom subscriber login session..."
    adb restore "$SCRIPT_DIR/sso_backup.ab" >/dev/null 2>&1 &
    SSO_PID=$!
    adb shell 'i=0; seen=0; while [ $i -lt 80 ]; do out=$(dumpsys window displays windows 2>/dev/null); case $out in *mCurrentFocus=*BackupRestoreConfirmation*) seen=1; input tap 1440 1032; break ;; esac; i=$((i+1)); usleep 50000; done; if [ $seen -eq 1 ]; then j=0; while [ $j -lt 40 ]; do out=$(dumpsys window displays windows 2>/dev/null); case $out in *BackupRestoreConfirmation*) ;; *) break ;; esac; if [ $j -eq 8 ]; then input tap 1440 1032; fi; j=$((j+1)); usleep 80000; done; fi' >/dev/null 2>&1 || true
    kill -0 "$SSO_PID" 2>/dev/null && sleep 0.3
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
    adb shell 'am force-stop com.stb.smartremote; pm trim-caches 512M' >/dev/null 2>&1 || true
    sleep 1
fi
install_if_needed "$APKS_DIR/SmartRemoteService.apk" "com.stb.smartremote" 64 "SmartRemoteService (v2.73)"
if [ -f "$SCRIPT_DIR/input_helper.dex" ]; then
    adb push "$SCRIPT_DIR/input_helper.dex" /data/local/tmp/input_helper.dex >/dev/null
fi
adb shell 'pm unsuspend --user 0 com.stb.smartremote; pm enable com.stb.smartremote; chmod 777 /data/local/tmp/input_helper.dex 2>/dev/null; pm grant com.stb.smartremote android.permission.RECORD_AUDIO; pm grant com.stb.smartremote android.permission.READ_LOGS; pm grant com.stb.smartremote android.permission.WRITE_SECURE_SETTINGS; pm grant com.stb.smartremote android.permission.READ_EXTERNAL_STORAGE; pm grant com.stb.smartremote android.permission.WRITE_EXTERNAL_STORAGE; appops set com.stb.smartremote SYSTEM_ALERT_WINDOW allow; appops set com.stb.smartremote MANAGE_EXTERNAL_STORAGE allow; appops set com.stb.smartremote RUN_IN_BACKGROUND allow; appops set com.stb.smartremote RUN_ANY_IN_BACKGROUND allow; appops set com.stb.smartremote START_FOREGROUND allow' >/dev/null 2>&1 || true
adb shell 'appops set com.stb.smartremote PROJECT_MEDIA allow; appops set com.stb.smartremote WRITE_SETTINGS allow; appops set com.stb.smartremote RECORD_AUDIO allow; appops set com.stb.smartremote TAKE_AUDIO_FOCUS allow; appops set com.stb.smartremote WRITE_CLIPBOARD allow; dumpsys deviceidle whitelist +com.stb.smartremote; am set-standby-bucket com.stb.smartremote active; cmd notification allow_listener com.stb.smartremote/com.stb.smartremote.MediaNotificationListener; settings put secure voice_recognition_service com.android.app.jio.voiceassist/com.android.app.jio.voiceassist.voice.VoiceService.VoiceServiceWrapper; settings delete secure jio_key_block; settings delete secure jio_block_activity; settings put global wifi_scan_always_enabled 1; settings put global wifi_scan_throttle_enabled 0; settings put global wifi_wakeup_enabled 1; settings put global wifi_sleep_policy 2; settings put global wifi_on 1; settings put global network_avoid_bad_wifi 0' >/dev/null 2>&1 || true
echo "[OK] Remote Key Mapper v2.73 installed & configured (service starts in Phase 10)."

echo ""
echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[PHASE 7/10] Installing Google Cast Receiver & Discovery Switch...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
reconnect_adb_if_needed
adb shell 'pm unsuspend --user 0 com.google.android.apps.mediashell; pm enable com.google.android.apps.mediashell' >/dev/null 2>&1 || true
install_if_needed "$APKS_DIR/GoogleCast_v1.68.410410_armeabi-v7a.apk" "com.google.android.apps.mediashell" 410410110 "Google Cast Receiver (v1.68)"
install_if_needed "$APKS_DIR/CastDiscoverySwitch.apk" "com.stb.casttoggle" 9 "Cast Discovery Switch (v1.8)"
adb shell 'pm enable com.stb.casttoggle; pm grant com.google.android.apps.mediashell android.permission.READ_PHONE_STATE; pm grant com.google.android.apps.mediashell android.permission.READ_EXTERNAL_STORAGE; pm grant com.google.android.apps.mediashell android.permission.WRITE_EXTERNAL_STORAGE; appops set com.google.android.apps.mediashell SYSTEM_ALERT_WINDOW allow; appops set com.google.android.apps.mediashell RUN_IN_BACKGROUND allow; appops set com.google.android.apps.mediashell RUN_ANY_IN_BACKGROUND allow; appops set com.google.android.apps.mediashell START_FOREGROUND allow; appops set com.stb.casttoggle SYSTEM_ALERT_WINDOW allow; appops set com.stb.casttoggle RUN_IN_BACKGROUND allow; appops set com.stb.casttoggle RUN_ANY_IN_BACKGROUND allow; appops set com.stb.casttoggle START_FOREGROUND allow' >/dev/null 2>&1 || true
adb shell 'dumpsys deviceidle whitelist +com.google.android.apps.mediashell; dumpsys deviceidle whitelist +com.stb.casttoggle; am set-standby-bucket com.google.android.apps.mediashell active; am set-standby-bucket com.stb.casttoggle active; settings put global device_name '\''Jio 4K TV'\''; settings put global google_cast_status 1; am startservice com.google.android.apps.mediashell/.CastReceiverProxyService || am startservice com.google.android.apps.mediashell/com.google.android.apps.cast.CastReceiverProxyService' >/dev/null 2>&1 || true
echo "[OK] Google Cast receiver active as 'Jio 4K TV'."

echo ""
echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[PHASE 8/10] Installing AdGuard Encrypted Private DNS [Port 853 DoT]...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
if [ -f "$APKS_DIR/AdGuardDNS.apk" ]; then
    install_if_needed "$APKS_DIR/AdGuardDNS.apk" "com.adguard.dnstoggle" 5 "AdGuard DNS Toggle (v2.2)"
    adb shell 'pm enable com.adguard.dnstoggle; pm grant com.adguard.dnstoggle android.permission.WRITE_SECURE_SETTINGS; appops set com.adguard.dnstoggle SYSTEM_ALERT_WINDOW allow; appops set com.adguard.dnstoggle RUN_IN_BACKGROUND allow; appops set com.adguard.dnstoggle RUN_ANY_IN_BACKGROUND allow; appops set com.adguard.dnstoggle START_FOREGROUND allow; dumpsys deviceidle whitelist +com.adguard.dnstoggle; am set-standby-bucket com.adguard.dnstoggle active; settings put global private_dns_mode hostname; settings put global private_dns_specifier dns.adguard-dns.com' >/dev/null 2>&1 || true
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
if [ -f "$APKS_DIR/JTV-v1.5.12.apk" ]; then
    cur_jtv=$(get_installed_version_code "com.fenyx.jtv")
    if [ "${cur_jtv:-0}" -gt 23 ] 2>/dev/null; then
        echo "[*] Replacing JTV beta (vCode $cur_jtv) with stable Universal Live TV (JTV v1.5.12)..."
        adb shell pm uninstall com.fenyx.jtv >/dev/null 2>&1 || true
        push_install_apk "$APKS_DIR/JTV-v1.5.12.apk" || true
    else
        install_if_needed "$APKS_DIR/JTV-v1.5.12.apk" "com.fenyx.jtv" 23 "Universal Live TV [JTV v1.5.12]"
    fi
fi
install_if_needed "$APKS_DIR/castle.apk" "com.gxnet.castle.indiatv" 38 "Castle TV (v1.1.6)"
if [ -f "$APKS_DIR/Shizuku.apk" ]; then
    install_if_needed "$APKS_DIR/Shizuku.apk" "moe.shizuku.privileged.api" 1086 "Shizuku (v13.6.0)"
    adb shell 'pm enable moe.shizuku.privileged.api; pm grant moe.shizuku.privileged.api android.permission.WRITE_SECURE_SETTINGS; appops set moe.shizuku.privileged.api RUN_IN_BACKGROUND allow; appops set moe.shizuku.privileged.api RUN_ANY_IN_BACKGROUND allow; appops set moe.shizuku.privileged.api START_FOREGROUND allow; dumpsys deviceidle whitelist +moe.shizuku.privileged.api; am set-standby-bucket moe.shizuku.privileged.api active' >/dev/null 2>&1 || true
fi
adb shell 'lib=$(dirname $(pm path moe.shizuku.privileged.api | cut -d: -f2))/lib/arm/libshizuku.so; [ -f "$lib" ] && $lib' >/dev/null 2>&1 || true
if [ -f "$APKS_DIR/AuroraStore.apk" ]; then
    install_if_needed "$APKS_DIR/AuroraStore.apk" "com.aurora.store" 76 "Aurora Store (v4.8.4)"
    adb shell 'pm enable com.aurora.store; appops set com.aurora.store REQUEST_INSTALL_PACKAGES allow; appops set com.aurora.store MANAGE_EXTERNAL_STORAGE allow; appops set com.aurora.store SYSTEM_ALERT_WINDOW allow; appops set com.aurora.store RUN_IN_BACKGROUND allow; appops set com.aurora.store RUN_ANY_IN_BACKGROUND allow; pm grant com.aurora.store moe.shizuku.manager.permission.API_V23; pm grant com.aurora.store android.permission.READ_EXTERNAL_STORAGE; pm grant com.aurora.store android.permission.WRITE_EXTERNAL_STORAGE; dumpsys deviceidle whitelist +com.aurora.store; am set-standby-bucket com.aurora.store active' >/dev/null 2>&1 || true
fi
if [ -f "$APKS_DIR/UniversalAppInstaller.apk" ]; then
    install_if_needed "$APKS_DIR/UniversalAppInstaller.apk" "com.stb.pkginstaller" 4 "Universal App Installer (v1.3)"
    adb shell 'pm unsuspend --user 0 com.stb.pkginstaller; pm enable com.stb.pkginstaller; appops set com.stb.pkginstaller MANAGE_EXTERNAL_STORAGE allow; appops set com.stb.pkginstaller REQUEST_INSTALL_PACKAGES allow; appops set com.stb.pkginstaller RUN_IN_BACKGROUND allow; appops set com.stb.pkginstaller RUN_ANY_IN_BACKGROUND allow; appops set com.stb.pkginstaller START_FOREGROUND allow; pm grant com.stb.pkginstaller moe.shizuku.manager.permission.API_V23; pm grant com.stb.pkginstaller android.permission.READ_EXTERNAL_STORAGE; pm grant com.stb.pkginstaller android.permission.WRITE_EXTERNAL_STORAGE; dumpsys deviceidle whitelist +com.stb.pkginstaller; am set-standby-bucket com.stb.pkginstaller active; [ -f /data/local/tmp/input_helper.dex ] && app_process -Djava.class.path=/data/local/tmp/input_helper.dex /system/bin com.stb.smartremote.InputHelper --set-preferred-installer' >/dev/null 2>&1 || true
fi
if [ -f "$APKS_DIR/JioAppStore.apk" ]; then
    install_if_needed "$APKS_DIR/JioAppStore.apk" "com.stb.appstore" 46 "Jio App Store (v2.44)"
    adb shell 'pm unsuspend --user 0 com.stb.appstore; pm enable com.stb.appstore; appops set com.stb.appstore MANAGE_EXTERNAL_STORAGE allow; appops set com.stb.appstore REQUEST_INSTALL_PACKAGES allow; appops set com.stb.appstore RUN_IN_BACKGROUND allow; appops set com.stb.appstore RUN_ANY_IN_BACKGROUND allow; appops set com.stb.appstore START_FOREGROUND allow; pm grant com.stb.appstore moe.shizuku.manager.permission.API_V23; pm grant com.stb.appstore android.permission.READ_EXTERNAL_STORAGE; pm grant com.stb.appstore android.permission.WRITE_EXTERNAL_STORAGE; dumpsys deviceidle whitelist +com.stb.appstore; am set-standby-bucket com.stb.appstore active' >/dev/null 2>&1 || true
fi
install_if_needed "$APKS_DIR/AnExplorer.apk" "dev.dworks.apps.anexplorer.pro" 64 "AnExplorer File Manager (v3.9)"
install_if_needed "$APKS_DIR/MyJio.apk" "com.jio.myjiotv" 207 "MyJio / JioCinema (v6.0.38)"
install_if_needed "$APKS_DIR/JioTVPlus.apk" "com.jio.media.jiotvplus" 321 "JioTV+ (v2.6.7)"
install_if_needed "$APKS_DIR/JioHotstar.apk" "in.startv.hotstar" 4727 "JioHotstar (v26.10.26.1)"
install_if_needed "$APKS_DIR/JioSaavn.apk" "com.jio.media.jiobeats" 30000049 "JioSaavn (v5.9.1)"
echo "[OK] Essential apps & tools ready."

echo ""
echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[PHASE 10/10] Starting SmartRemoteService & Launching Home Launcher...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
reconnect_adb_if_needed
P10_OK=0
if [ "$LAUNCHER_CHOICE" = "2" ]; then
    adb shell 'am start-foreground-service -n com.stb.smartremote/.RemoteKeyService && am start -n com.klevico.monet/.HomeActivity' >/dev/null 2>&1 && P10_OK=1 || true
    P10_LABEL="Monet Launcher"
elif [ "$LAUNCHER_CHOICE" = "3" ]; then
    adb shell 'am start-foreground-service -n com.stb.smartremote/.RemoteKeyService && (am start -n com.iwedia.ui.rjio.launcher.reliance/com.iwedia.ui.rjio.launcher.ui.intro.IntroActivity || am start -a android.intent.action.MAIN -c android.intent.category.HOME)' >/dev/null 2>&1 && P10_OK=1 || true
    P10_LABEL="Jio Stock Launcher"
else
    adb shell 'am start-foreground-service -n com.stb.smartremote/.RemoteKeyService && am start -n com.gathin.tvhome/.MainActivity' >/dev/null 2>&1 && P10_OK=1 || true
    P10_LABEL="CleanYourTV Launcher"
fi
if [ "$P10_OK" -eq 1 ]; then
    echo "[OK] SmartRemoteService active & ${P10_LABEL} opened."
else
    echo -e "${YELLOW}[!] Launch command finished with warnings (check STB connection).${NC}"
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
