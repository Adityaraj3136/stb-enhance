#!/usr/bin/env bash
# Created by Sparky
# DISCLAIMER: For personal/educational use only. Do not misuse.
# Do not modify or redistribute without permission from the owner [Sparky].

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
if [ -x "$ROOT_DIR/tools/platform-tools-linux/adb" ]; then
    export PATH="$ROOT_DIR/tools/platform-tools-linux:$PATH"
fi

if ! command -v adb >/dev/null 2>&1; then
    echo "[ERROR] 'adb' command not found in PATH!"
    exit 1
fi

echo "==============================================================================="
echo "    RELIANCE JIO STB - QUICK DEBLOAT & SYSTEM OPTIMIZATIONS (Linux)"
echo "==============================================================================="
echo ""

unset ANDROID_SERIAL || true
read -r -p "Enter STB IP Address (leave blank if already connected): " STB_IP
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
    elif [ "${#READY_DEVS[@]}" -gt 1 ]; then
        echo "[!] Multiple authorized ADB devices detected:"
        for idx in "${!READY_DEVS[@]}"; do
            echo "    [$((idx + 1))] ${READY_DEVS[$idx]}"
        done
        read -r -p "Select target STB [1-${#READY_DEVS[@]}, default 1]: " DEV_CHOICE
        DEV_CHOICE="$(echo "${DEV_CHOICE:-1}" | tr -d '[:space:]')"
        if [[ "$DEV_CHOICE" =~ ^[0-9]+$ ]] && [ "$DEV_CHOICE" -ge 1 ] && [ "$DEV_CHOICE" -le "${#READY_DEVS[@]}" ]; then
            TARGET_SERIAL="${READY_DEVS[$((DEV_CHOICE - 1))]}"
        else
            TARGET_SERIAL="${READY_DEVS[0]}"
        fi
    fi
fi

if [ -z "$TARGET_SERIAL" ]; then
    echo "[ERROR] No authorized ADB device detected!"
    exit 1
fi

export ANDROID_SERIAL="$TARGET_SERIAL"
if ! adb -s "$TARGET_SERIAL" get-state >/dev/null 2>&1 && [[ "$TARGET_SERIAL" == *:* ]]; then
    adb disconnect "$TARGET_SERIAL" >/dev/null 2>&1 || true
    adb connect "$TARGET_SERIAL" >/dev/null 2>&1 || true
fi
if ! adb -s "$TARGET_SERIAL" get-state >/dev/null 2>&1; then
    echo "[ERROR] Could not connect to authorized ADB device ${TARGET_SERIAL}!"
    exit 1
fi
echo "[+] Active ADB Target: ${TARGET_SERIAL}"

echo "[1/5] Disabling Carrier Telemetry, OTAs & Force Updates..."
adb shell 'settings put global ota_disable_automatic_update 1; settings put secure jio_software_update_download 0; settings put global development_settings_enabled 1; settings put global adb_allowed_connection_time 0; for p in com.jio.tr069client com.rjil.jio.stb.commandreceiver com.jio.httpupdate com.jio.usbupdate com.jio.stbadservice com.jio.appoptimizer com.rjil.podlogservice com.jio.adc.aka com.teamviewer.quicksupport.addon.jio_stb com.teamviewer.quicksupport.addon.jio com.jio.backgroundscheduler com.jio.jiosmartsecurityserver com.jiostb.inactivitytimer com.bluebank.resetservice; do pm path $p >/dev/null 2>&1 && { pm uninstall -k --user 0 $p >/dev/null 2>&1; pm disable-user --user 0 $p >/dev/null 2>&1; }; done' >/dev/null 2>&1 || true

echo "[2/5] Disabling Non-Required Carrier Bloatware (Preserving OTT & User Apps)..."
adb shell 'for p in com.jio.store com.jio.stb.catv com.jio.bioscopecontentservice com.jio.adc.embedded com.jio.smartmemorymanager com.jio.product.exploremyremote com.jio.stb.bot com.jio.screensaver com.jio.systemstats com.jio.stb.hotellauncher com.android.gallery3d com.android.camera2 com.jio.yt; do pm path $p >/dev/null 2>&1 && { pm disable-user --user 0 $p >/dev/null 2>&1; pm suspend --user 0 $p >/dev/null 2>&1; pm uninstall -k --user 0 $p >/dev/null 2>&1; }; done' >/dev/null 2>&1 || true

echo "[3/5] Disabling Default Jio Launcher Ads (if Custom Launcher Present)..."
adb shell 'if pm path com.gathin.tvhome >/dev/null 2>&1; then pm disable-user --user 0 com.iwedia.ui.rjio.launcher.reliance >/dev/null 2>&1; cmd role clear-role-holders --user 0 android.app.role.HOME >/dev/null 2>&1; cmd role add-role-holder --user 0 android.app.role.HOME com.gathin.tvhome >/dev/null 2>&1; cmd package set-home-activity --user 0 com.gathin.tvhome/.MainActivity >/dev/null 2>&1 || cmd package set-home-activity com.gathin.tvhome/.MainActivity >/dev/null 2>&1; elif pm path com.klevico.monet >/dev/null 2>&1; then pm disable-user --user 0 com.iwedia.ui.rjio.launcher.reliance >/dev/null 2>&1; cmd role clear-role-holders --user 0 android.app.role.HOME >/dev/null 2>&1; cmd role add-role-holder --user 0 android.app.role.HOME com.klevico.monet >/dev/null 2>&1; cmd package set-home-activity --user 0 com.klevico.monet/.HomeActivity >/dev/null 2>&1 || cmd package set-home-activity com.klevico.monet/.HomeActivity >/dev/null 2>&1; fi' >/dev/null 2>&1 || true

echo "[4/5] Keeping Accessibility OFF for Instant Volume Ramping..."
echo "[5/5] Optimizing Window Animations, Wi-Fi Latency & Boot Persistence..."
adb shell 'settings put secure accessibility_enabled 0; settings delete secure enabled_accessibility_services; settings put global adb_enabled 1; settings put global window_animation_scale 0.5; settings put global transition_animation_scale 0.5; settings put global animator_duration_scale 0.5; settings delete secure jio_key_block; settings delete secure jio_block_activity; settings put global wifi_scan_always_enabled 1; settings put global wifi_scan_throttle_enabled 0; settings put global wifi_wakeup_enabled 1; settings put global wifi_sleep_policy 2; settings put global wifi_on 1; settings put global network_avoid_bad_wifi 0' >/dev/null 2>&1 || true

echo ""
echo "[OK] Debloat and performance optimizations successfully applied!"
echo ""
