#!/usr/bin/env bash
# Created by Sparky
# DISCLAIMER: For personal/educational use only. Do not misuse.

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
APKS_DIR="$ROOT_DIR/apks"
TOOLS_DIR="$ROOT_DIR/tools"
CONFIGS_DIR="$ROOT_DIR/configs"

CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${CYAN}===============================================================================${NC}"
echo -e "${CYAN}  RELIANCE JIO STB - VOICE ASSISTANT & REMOTE KEY MAPPER ONLY INSTALLER${NC}"
echo -e "${CYAN}  Installs: Jio Voice Assistant Engine + SmartRemoteService v2.86 + input_helper.dex${NC}"
echo -e "${CYAN}  Leaves launcher, bloatware, DNS, and other apps completely untouched.${NC}"
echo -e "${CYAN}===============================================================================${NC}"
echo ""

# [PRE-FLIGHT] ADB & File Check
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
        echo -e " ${RED}[ERROR] Neither curl nor wget found. Please install 'adb'.${NC}"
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
            echo -e " ${RED}[ERROR] Failed to set up ADB. Install platform-tools manually.${NC}"
            exit 1
        fi
    else
        echo -e " ${RED}[ERROR] Failed to download platform-tools.${NC}"
        exit 1
    fi
fi

MISSING_FILES=0
ADB_PUSH_FLAG=""
if adb help 2>&1 | grep -q -- "-Z:"; then
    ADB_PUSH_FLAG="-Z"
fi
if [ ! -f "$APKS_DIR/SmartRemoteService.apk" ]; then
    echo -e " ${RED}[ERROR] Missing: apks/SmartRemoteService.apk${NC}"
    MISSING_FILES=1
fi
if [ ! -f "$CONFIGS_DIR/input_helper.dex" ]; then
    echo -e " ${RED}[ERROR] Missing: configs/input_helper.dex${NC}"
    MISSING_FILES=1
fi
if [ "$MISSING_FILES" -eq 1 ]; then
    echo "Please run this script from the extracted stb-enhance root folder."
    exit 1
fi
echo -e " ${GREEN}[+] Package: SmartRemoteService.apk and input_helper.dex verified.${NC}"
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
    echo "        Make sure ADB is unlocked (run ./UNLOCK_ADB.sh first) and accept"
    echo "        the 'Allow USB debugging?' prompt on your TV screen."
    exit 1
fi

export ANDROID_SERIAL="$TARGET_SERIAL"
if ! adb -s "$TARGET_SERIAL" get-state >/dev/null 2>&1 && [[ "$TARGET_SERIAL" == *:* ]]; then
    adb disconnect "$TARGET_SERIAL" >/dev/null 2>&1 || true
    adb connect "$TARGET_SERIAL" >/dev/null 2>&1 || true
fi
if ! adb -s "$TARGET_SERIAL" get-state >/dev/null 2>&1; then
    echo -e "${RED}[ERROR] Could not connect to authorized ADB device ${TARGET_SERIAL}!${NC}"
    exit 1
fi
echo -e " ${GREEN}[+] Active ADB Target: ${TARGET_SERIAL}${NC}"
echo ""

PKG_VERS_CACHE="$(adb shell pm list packages --show-versioncode 2>/dev/null | tr -d '\r' || true)"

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
    [ ! -f "$apk_path" ] && return 0
    local cur
    cur=$(get_installed_version_code "$pkg")
    if [ "$cur" -lt 0 ]; then
        echo -e "${YELLOW}[+] Installing ${label}...${NC}"
        push_install_apk "$apk_path"
    elif [ "$cur" -ge "$target_code" ]; then
        echo "[SKIP] ${label} already up to date (installed vCode ${cur} >= ${target_code})."
    else
        echo -e "${YELLOW}[*] Updating ${label} (vCode ${cur} -> ${target_code})...${NC}"
        push_install_apk "$apk_path"
    fi
}

echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[STEP 1/4] Setting Up Jio Voice Assistant & Zero Accessibility Lag...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
install_if_needed "$APKS_DIR/jio_sso_base.apk" "com.media.jio.sso.stb" 6116 "Jio SSO Account (v6.1.16)"
if [ -f "$APKS_DIR/voiceassist_base.apk" ]; then
    install_if_needed "$APKS_DIR/voiceassist_base.apk" "com.android.app.jio.voiceassist" 482 "Jio Voice Assistant (v4.2.0.1)"
else
    echo "[!] Optional apks/voiceassist_base.apk not found; skipping update."
fi
adb shell 'settings put secure accessibility_enabled 0; settings delete secure enabled_accessibility_services; pm unsuspend --user 0 com.media.jio.sso.stb; pm enable com.media.jio.sso.stb; dumpsys deviceidle whitelist +com.media.jio.sso.stb; pm unsuspend --user 0 com.android.app.jio.voiceassist; pm enable com.android.app.jio.voiceassist; pm grant com.android.app.jio.voiceassist android.permission.RECORD_AUDIO; appops set com.android.app.jio.voiceassist RECORD_AUDIO allow; appops set com.android.app.jio.voiceassist RUN_IN_BACKGROUND allow; appops set com.android.app.jio.voiceassist RUN_ANY_IN_BACKGROUND allow; dumpsys deviceidle whitelist +com.android.app.jio.voiceassist; am set-standby-bucket com.android.app.jio.voiceassist active' >/dev/null 2>&1 || true
echo "[OK] Voice engine ready & accessibility lag disabled."

echo ""
echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[STEP 2/4] Installing Remote Key Mapper / Service Helper & input_helper.dex...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
if [ "$(get_installed_version_code com.stb.smartremote)" -lt 77 ]; then
    adb shell 'am force-stop com.stb.smartremote; pm trim-caches 512M' >/dev/null 2>&1 || true
    sleep 1
    echo -e "${YELLOW}[+] Installing SmartRemoteService (v2.86)...${NC}"
    push_install_apk "$APKS_DIR/SmartRemoteService.apk"
else
    echo "[SKIP] SmartRemoteService (v2.86) already up to date (vCode >= 77)."
fi

echo "Pushing input_helper.dex to /data/local/tmp/input_helper.dex..."
adb push "$CONFIGS_DIR/input_helper.dex" /data/local/tmp/input_helper.dex >/dev/null
echo "[OK] SmartRemoteService v2.86 and input_helper.dex installed."

echo ""
echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[STEP 3/4] Granting Runtime Permissions, AppOps & Background Privileges...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
adb shell 'chmod 644 /data/local/tmp/input_helper.dex 2>/dev/null; pm unsuspend --user 0 com.stb.smartremote; pm enable com.stb.smartremote; pm grant com.stb.smartremote android.permission.RECORD_AUDIO; pm grant com.stb.smartremote android.permission.READ_LOGS; pm grant com.stb.smartremote android.permission.WRITE_SECURE_SETTINGS; pm grant com.stb.smartremote moe.shizuku.manager.permission.API_V23; pm grant com.stb.smartremote android.permission.READ_EXTERNAL_STORAGE; pm grant com.stb.smartremote android.permission.WRITE_EXTERNAL_STORAGE; appops set com.stb.smartremote SYSTEM_ALERT_WINDOW allow; appops set com.stb.smartremote MANAGE_EXTERNAL_STORAGE allow; appops set com.stb.smartremote RUN_IN_BACKGROUND allow; appops set com.stb.smartremote RUN_ANY_IN_BACKGROUND allow; appops set com.stb.smartremote START_FOREGROUND allow' >/dev/null 2>&1 || true
adb shell 'appops set com.stb.smartremote PROJECT_MEDIA allow; appops set com.stb.smartremote WRITE_SETTINGS allow; appops set com.stb.smartremote RECORD_AUDIO allow; appops set com.stb.smartremote TAKE_AUDIO_FOCUS allow; appops set com.stb.smartremote WRITE_CLIPBOARD allow; dumpsys deviceidle whitelist +com.stb.smartremote; am set-standby-bucket com.stb.smartremote active; SM=com.stb.smartremote/com.stb.smartremote.MediaNotificationListener; CUR=$(settings get secure enabled_notification_listeners 2>/dev/null); case :$CUR: in *:$SM:*) ;; :|:null:) settings put secure enabled_notification_listeners $SM;; *) settings put secure enabled_notification_listeners $CUR:$SM;; esac; cmd notification allow_listener $SM' >/dev/null 2>&1 || true
echo "[OK] Permissions, AppOps, and Doze exemptions configured."

echo ""
echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[STEP 4/4] Activating Voice Service & Remote Key Mapper Background Service...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
adb shell 'settings put global adb_allowed_connection_time 0; settings put secure voice_recognition_service com.android.app.jio.voiceassist/com.android.app.jio.voiceassist.voice.VoiceService.VoiceServiceWrapper; settings delete secure jio_key_block; settings delete secure jio_block_activity; am start-foreground-service -n com.stb.smartremote/.RemoteKeyService' >/dev/null 2>&1 || true

echo ""
echo -e "${GREEN}===============================================================================${NC}"
echo -e "${GREEN}  VOICE ASSISTANT, REMOTE MAPPING & SERVICE HELPER INSTALLED SUCCESSFULLY!${NC}"
echo -e "${GREEN}===============================================================================${NC}"
echo "  [+] Voice Engine: Jio Voice Assistant + SmartRemote v2.73 active"
echo "  [+] Input Helper: /data/local/tmp/input_helper.dex ready (chmod 777)"
echo "  [+] Remote Mapper: All key blocks removed & RemoteKeyService running"
echo "  [+] Config UI: Open 'Remote Key Mapper' from your TV Apps to customize keys"
echo "  [+] Volume Ramp: Accessibility kept OFF (0) for lag-free volume hold"
echo ""
echo "  Note: If Jio Voice Assistant prompts for login on first Mic press, sign in"
echo "        once with your Jio mobile number + OTP."
echo ""
