#!/usr/bin/env bash
# Created by Sparky
# DISCLAIMER: For personal/educational use only. Do not misuse.
# Do not modify or redistribute without permission from the owner [Sparky].

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -x "$SCRIPT_DIR/tools/platform-tools-linux/adb" ]; then
    export PATH="$SCRIPT_DIR/tools/platform-tools-linux:$PATH"
fi

if ! command -v adb >/dev/null 2>&1; then
    echo "[ERROR] 'adb' command not found in PATH!"
    exit 1
fi

echo "==============================================================================="
echo "    RELIANCE JIO STB - QUICK DEBLOAT & SYSTEM OPTIMIZATIONS (Linux)"
echo "==============================================================================="
echo ""

read -r -p "Enter STB IP Address (leave blank if already connected): " STB_IP
STB_IP="$(echo "${STB_IP:-}" | tr -d '[:space:]')"
if [ -n "$STB_IP" ]; then
    adb connect "${STB_IP}:5555"
fi

echo ""
adb devices
echo ""

if ! adb get-state >/dev/null 2>&1; then
    echo "[ERROR] No authorized ADB device detected!"
    exit 1
fi

echo "[1/5] Disabling Carrier Telemetry, OTAs & Force Updates..."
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
    if adb shell pm path "$pkg" >/dev/null 2>&1; then
        adb shell pm uninstall -k --user 0 "$pkg" >/dev/null 2>&1 || true
        adb shell pm disable-user --user 0 "$pkg" >/dev/null 2>&1 || true
    fi
done

echo "[2/5] Disabling Non-Required Carrier Bloatware (Preserving OTT & User Apps)..."
for pkg in \
    com.jio.store com.jio.stb.catv com.jio.bioscopecontentservice com.jio.adc.embedded \
    com.jio.smartmemorymanager com.jio.product.exploremyremote com.jio.stb.bot \
    com.jio.screensaver com.jio.systemstats com.jio.stb.hotellauncher \
    com.android.gallery3d com.android.camera2 com.jio.yt; do
    if adb shell pm path "$pkg" >/dev/null 2>&1; then
        adb shell pm disable-user --user 0 "$pkg" >/dev/null 2>&1 || true
        adb shell pm suspend --user 0 "$pkg" >/dev/null 2>&1 || true
        adb shell pm uninstall -k --user 0 "$pkg" >/dev/null 2>&1 || true
    fi
done

echo "[3/5] Disabling Default Jio Launcher Ads..."
if adb shell pm path com.iwedia.ui.rjio.launcher.reliance >/dev/null 2>&1; then
    adb shell pm disable-user --user 0 com.iwedia.ui.rjio.launcher.reliance >/dev/null 2>&1 || true
fi
if adb shell pm path com.gathin.tvhome >/dev/null 2>&1; then
    adb shell cmd package set-home-activity com.gathin.tvhome/.MainActivity >/dev/null 2>&1 || true
elif adb shell pm path com.klevico.monet >/dev/null 2>&1; then
    adb shell cmd package set-home-activity com.klevico.monet/.HomeActivity >/dev/null 2>&1 || true
fi

echo "[4/5] Keeping Accessibility OFF for Instant Volume Ramping..."
adb shell settings put secure accessibility_enabled 0
adb shell settings delete secure enabled_accessibility_services >/dev/null 2>&1 || true

echo "[5/5] Optimizing Window Animations, Wi-Fi Latency & Boot Persistence..."
adb shell settings put global adb_enabled 1 >/dev/null 2>&1 || true
adb shell settings put global window_animation_scale 0.5
adb shell settings put global transition_animation_scale 0.5
adb shell settings put global animator_duration_scale 0.5
adb shell settings delete secure jio_key_block >/dev/null 2>&1 || true
adb shell settings delete secure jio_block_activity >/dev/null 2>&1 || true
adb shell settings put global wifi_scan_always_enabled 1
adb shell settings put global wifi_scan_throttle_enabled 0
adb shell settings put global wifi_wakeup_enabled 1
adb shell settings put global wifi_sleep_policy 2
adb shell settings put global wifi_on 1
adb shell settings put global network_avoid_bad_wifi 0

echo ""
echo "[OK] Debloat and performance optimizations successfully applied!"
echo ""
