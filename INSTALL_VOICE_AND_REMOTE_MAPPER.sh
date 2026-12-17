#!/usr/bin/env bash
# Created by Sparky
# DISCLAIMER: For personal/educational use only. Do not misuse.

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APKS_DIR="$SCRIPT_DIR/apks"
TOOLS_DIR="$SCRIPT_DIR/tools"

CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${CYAN}===============================================================================${NC}"
echo -e "${CYAN}  RELIANCE JIO STB - VOICE ASSISTANT & REMOTE KEY MAPPER ONLY INSTALLER${NC}"
echo -e "${CYAN}  Installs: Jio Voice Assistant Engine + SmartRemoteService v2.71 + input_helper.dex${NC}"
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
if [ ! -f "$APKS_DIR/SmartRemoteService.apk" ]; then
    echo -e " ${RED}[ERROR] Missing: apks/SmartRemoteService.apk${NC}"
    MISSING_FILES=1
fi
if [ ! -f "$SCRIPT_DIR/input_helper.dex" ]; then
    echo -e " ${RED}[ERROR] Missing: input_helper.dex${NC}"
    MISSING_FILES=1
fi
if [ "$MISSING_FILES" -eq 1 ]; then
    echo "Please run this script from the extracted stb-enhance root folder."
    exit 1
fi
echo -e " ${GREEN}[+] Package: SmartRemoteService.apk and input_helper.dex verified.${NC}"
echo ""

read -r -p "Enter STB IP Address (leave blank if already connected via Wi-Fi/USB): " STB_IP
STB_IP="$(echo "${STB_IP:-}" | tr -d '[:space:]')"
if [ -n "$STB_IP" ]; then
    echo "Connecting to ${STB_IP}:5555..."
    adb connect "${STB_IP}:5555"
fi

echo ""
echo "Checking connected ADB devices:"
adb devices
echo ""

if ! adb get-state >/dev/null 2>&1; then
    echo -e "${RED}[ERROR] No authorized ADB device detected!${NC}"
    echo "        Make sure ADB is unlocked (run ./UNLOCK_ADB.sh first) and accept"
    echo "        the 'Allow USB debugging?' prompt on your TV screen."
    exit 1
fi

echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[STEP 1/4] Setting Up Jio Voice Assistant & Zero Accessibility Lag...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
adb shell settings put secure accessibility_enabled 0
adb shell settings delete secure enabled_accessibility_services >/dev/null 2>&1 || true

if ! adb shell pm path com.media.jio.sso.stb >/dev/null 2>&1; then
    if [ -f "$APKS_DIR/jio_sso_base.apk" ]; then
        echo "Installing Jio SSO Account component..."
        adb install -r -g "$APKS_DIR/jio_sso_base.apk"
    fi
fi

adb shell pm unsuspend --user 0 com.media.jio.sso.stb >/dev/null 2>&1 || true
adb shell pm enable com.media.jio.sso.stb >/dev/null 2>&1 || true
adb shell pm unsuspend --user 0 com.android.app.jio.voiceassist >/dev/null 2>&1 || true
adb shell pm enable com.android.app.jio.voiceassist >/dev/null 2>&1 || true
if [ -f "$APKS_DIR/voiceassist_base.apk" ]; then
    echo "Installing/Updating Jio Voice Assistant engine [v4.2.0.1]..."
    adb install -r -g "$APKS_DIR/voiceassist_base.apk" >/dev/null 2>&1 || true
else
    echo "[!] Optional apks/voiceassist_base.apk not found; skipping update."
fi
adb shell pm grant com.android.app.jio.voiceassist android.permission.RECORD_AUDIO >/dev/null 2>&1 || true
adb shell appops set com.android.app.jio.voiceassist RECORD_AUDIO allow >/dev/null 2>&1 || true
adb shell appops set com.android.app.jio.voiceassist RUN_IN_BACKGROUND allow >/dev/null 2>&1 || true
adb shell appops set com.android.app.jio.voiceassist RUN_ANY_IN_BACKGROUND allow >/dev/null 2>&1 || true
adb shell dumpsys deviceidle whitelist +com.android.app.jio.voiceassist >/dev/null 2>&1 || true
adb shell am set-standby-bucket com.android.app.jio.voiceassist active >/dev/null 2>&1 || true
echo "[OK] Voice engine ready & accessibility lag disabled."

echo ""
echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[STEP 2/4] Installing Remote Key Mapper / Service Helper & input_helper.dex...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
adb shell am force-stop com.stb.smartremote >/dev/null 2>&1 || true
adb shell pm trim-caches 512M >/dev/null 2>&1 || true
sleep 1
adb install -r -g "$APKS_DIR/SmartRemoteService.apk"

echo "Pushing input_helper.dex to /data/local/tmp/input_helper.dex..."
adb push "$SCRIPT_DIR/input_helper.dex" /data/local/tmp/input_helper.dex >/dev/null
adb shell chmod 777 /data/local/tmp/input_helper.dex
echo "[OK] SmartRemoteService v2.71 and input_helper.dex installed."

echo ""
echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[STEP 3/4] Granting Runtime Permissions, AppOps & Background Privileges...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
adb shell pm grant com.stb.smartremote android.permission.RECORD_AUDIO >/dev/null 2>&1 || true
adb shell pm grant com.stb.smartremote android.permission.READ_LOGS >/dev/null 2>&1 || true
adb shell pm grant com.stb.smartremote android.permission.WRITE_SECURE_SETTINGS >/dev/null 2>&1 || true
adb shell pm grant com.stb.smartremote android.permission.READ_EXTERNAL_STORAGE >/dev/null 2>&1 || true
adb shell pm grant com.stb.smartremote android.permission.WRITE_EXTERNAL_STORAGE >/dev/null 2>&1 || true

adb shell pm unsuspend --user 0 com.stb.smartremote >/dev/null 2>&1 || true
adb shell pm enable com.stb.smartremote >/dev/null 2>&1 || true
adb shell appops set com.stb.smartremote SYSTEM_ALERT_WINDOW allow >/dev/null 2>&1 || true
adb shell appops set com.stb.smartremote MANAGE_EXTERNAL_STORAGE allow >/dev/null 2>&1 || true
adb shell appops set com.stb.smartremote RUN_IN_BACKGROUND allow >/dev/null 2>&1 || true
adb shell appops set com.stb.smartremote RUN_ANY_IN_BACKGROUND allow >/dev/null 2>&1 || true
adb shell appops set com.stb.smartremote START_FOREGROUND allow >/dev/null 2>&1 || true
adb shell appops set com.stb.smartremote PROJECT_MEDIA allow >/dev/null 2>&1 || true
adb shell appops set com.stb.smartremote WRITE_SETTINGS allow >/dev/null 2>&1 || true
adb shell appops set com.stb.smartremote RECORD_AUDIO allow >/dev/null 2>&1 || true
adb shell appops set com.stb.smartremote TAKE_AUDIO_FOCUS allow >/dev/null 2>&1 || true
adb shell appops set com.stb.smartremote WRITE_CLIPBOARD allow >/dev/null 2>&1 || true

adb shell dumpsys deviceidle whitelist +com.stb.smartremote >/dev/null 2>&1 || true
adb shell am set-standby-bucket com.stb.smartremote active >/dev/null 2>&1 || true

SM_LISTENER="com.stb.smartremote/com.stb.smartremote.MediaNotificationListener"
CUR_LISTENERS="$(adb shell settings get secure enabled_notification_listeners 2>/dev/null | tr -d '\r')"
if [ -z "$CUR_LISTENERS" ] || [ "$CUR_LISTENERS" = "null" ]; then
    adb shell settings put secure enabled_notification_listeners "$SM_LISTENER"
elif [[ "$CUR_LISTENERS" != *"$SM_LISTENER"* ]]; then
    adb shell settings put secure enabled_notification_listeners "${CUR_LISTENERS}:${SM_LISTENER}"
fi
echo "[OK] Permissions, AppOps, and Doze exemptions configured."

echo ""
echo -e "${CYAN}===============================================================================${NC}"
echo -e "${GREEN}[STEP 4/4] Activating Voice Service & Remote Key Mapper Background Service...${NC}"
echo -e "${CYAN}===============================================================================${NC}"
adb shell settings put global adb_allowed_connection_time 0 >/dev/null 2>&1 || true
adb shell settings put secure voice_recognition_service com.android.app.jio.voiceassist/com.android.app.jio.voiceassist.voice.VoiceService.VoiceServiceWrapper
adb shell settings delete secure jio_key_block >/dev/null 2>&1 || true
adb shell settings delete secure jio_block_activity >/dev/null 2>&1 || true
adb shell am start-foreground-service -n com.stb.smartremote/.RemoteKeyService >/dev/null 2>&1 || true

echo ""
echo -e "${GREEN}===============================================================================${NC}"
echo -e "${GREEN}  VOICE ASSISTANT, REMOTE MAPPING & SERVICE HELPER INSTALLED SUCCESSFULLY!${NC}"
echo -e "${GREEN}===============================================================================${NC}"
echo "  [+] Voice Engine: Jio Voice Assistant + SmartRemote v2.71 active"
echo "  [+] Input Helper: /data/local/tmp/input_helper.dex ready (chmod 777)"
echo "  [+] Remote Mapper: All key blocks removed & RemoteKeyService running"
echo "  [+] Config UI: Open 'Remote Key Mapper' from your TV Apps to customize keys"
echo "  [+] Volume Ramp: Accessibility kept OFF (0) for lag-free volume hold"
echo ""
echo "  Note: If Jio Voice Assistant prompts for login on first Mic press, sign in"
echo "        once with your Jio mobile number + OTP."
echo ""
