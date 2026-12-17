@echo off
:: Created by Sparky
:: DISCLAIMER: For personal/educational use only. Do not misuse.
:: Do not modify or redistribute without permission from the owner [Sparky].
setlocal enabledelayedexpansion
title Reliance Jio STB - Quick Debloat ^& System Optimizations - By Sparky
color 0E

echo ===============================================================================
echo     RELIANCE JIO STB - QUICK DEBLOAT ^& SYSTEM OPTIMIZATIONS
echo     Created by Sparky
echo     DISCLAIMER: Do not misuse. Do not modify without permission from owner.
echo ===============================================================================
echo.

if exist "%~dp0tools\platform-tools\adb.exe" (
    set "PATH=%~dp0tools\platform-tools;%PATH%"
)

where adb >nul 2>nul
if %ERRORLEVEL% neq 0 (
    echo [ERROR] 'adb' command not found in your system PATH!
    pause
    exit /b 1
)

set /p STB_IP="Enter STB IP Address (leave blank if already connected): "
if not "!STB_IP!"=="" (
    adb connect !STB_IP!:5555
)

echo.
adb devices
echo.

echo [1/5] Disabling Carrier Telemetry, OTAs ^& Force Updates...
adb shell settings put global ota_disable_automatic_update 1
adb shell settings put secure jio_software_update_download 0
adb shell settings put global development_settings_enabled 1
adb shell settings put global adb_allowed_connection_time 0
for %%p in (com.jio.tr069client com.rjil.jio.stb.commandreceiver com.jio.httpupdate com.jio.usbupdate com.jio.stbadservice com.jio.appoptimizer com.rjil.podlogservice com.jio.adc.aka com.teamviewer.quicksupport.addon.jio_stb com.teamviewer.quicksupport.addon.jio com.jio.backgroundscheduler com.jio.jiosmartsecurityserver com.jiostb.inactivitytimer com.bluebank.resetservice) do (
    adb shell pm path %%p >nul 2>&1
    if !ERRORLEVEL! equ 0 (
        adb shell pm uninstall -k --user 0 %%p >nul 2>&1
        adb shell pm disable-user --user 0 %%p >nul 2>&1
    )
)

echo [2/5] Disabling Non-Required Carrier Bloatware ^(Preserving OTT ^& User Apps^)...
for %%p in (com.jio.store com.jio.stb.catv com.jio.bioscopecontentservice com.jio.adc.embedded com.jio.smartmemorymanager com.jio.product.exploremyremote com.jio.stb.bot com.jio.screensaver com.jio.systemstats com.jio.stb.hotellauncher com.android.gallery3d com.android.camera2 com.jio.yt) do (
    adb shell pm path %%p >nul 2>&1
    if !ERRORLEVEL! equ 0 (
        adb shell pm disable-user --user 0 %%p >nul 2>&1
        adb shell pm suspend --user 0 %%p >nul 2>&1
        adb shell pm uninstall -k --user 0 %%p >nul 2>&1
    )
)

echo [3/5] Disabling Default Jio Launcher Ads...
adb shell pm path com.iwedia.ui.rjio.launcher.reliance >nul 2>&1
if !ERRORLEVEL! equ 0 (
    adb shell pm disable-user --user 0 com.iwedia.ui.rjio.launcher.reliance >nul 2>&1
)
adb shell pm path com.gathin.tvhome >nul 2>&1
if !ERRORLEVEL! equ 0 (
    adb shell cmd package set-home-activity com.gathin.tvhome/.MainActivity >nul 2>&1
) else (
    adb shell pm path com.klevico.monet >nul 2>&1
    if !ERRORLEVEL! equ 0 adb shell cmd package set-home-activity com.klevico.monet/.HomeActivity >nul 2>&1
)

echo [4/5] Keeping Accessibility OFF for Instant Volume Ramping...
adb shell settings put secure accessibility_enabled 0
adb shell settings delete secure enabled_accessibility_services >nul 2>&1

echo [5/5] Optimizing Window Animations, Wi-Fi Latency ^& Boot Persistence...
adb shell settings put global adb_enabled 1 >nul 2>&1
adb shell settings put global window_animation_scale 0.5
adb shell settings put global transition_animation_scale 0.5
adb shell settings put global animator_duration_scale 0.5
adb shell settings delete secure jio_key_block >nul 2>&1
adb shell settings delete secure jio_block_activity >nul 2>&1
adb shell settings put global wifi_scan_always_enabled 1
adb shell settings put global wifi_scan_throttle_enabled 0
adb shell settings put global wifi_wakeup_enabled 1
adb shell settings put global wifi_sleep_policy 2
adb shell settings put global wifi_on 1
adb shell settings put global network_avoid_bad_wifi 0

echo.
echo [OK] Debloat and performance optimizations successfully applied!
echo.
pause
