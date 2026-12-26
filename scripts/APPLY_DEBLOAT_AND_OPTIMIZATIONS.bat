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

set "ROOT_DIR=%~dp0..\"
if exist "%ROOT_DIR%tools\platform-tools\adb.exe" (
    set "PATH=%ROOT_DIR%tools\platform-tools;%PATH%"
)

where adb >nul 2>nul
if %ERRORLEVEL% neq 0 (
    echo [ERROR] 'adb' command not found in your system PATH!
    pause
    exit /b 1
)

set "ANDROID_SERIAL="
set "STB_IP="
set /p STB_IP="Enter STB IP Address (leave blank if already connected): "
if defined STB_IP set "STB_IP=!STB_IP: =!"
if not "!STB_IP!"=="" (
    echo "!STB_IP!" | findstr ":" >nul
    if errorlevel 1 (
        set "ANDROID_SERIAL=!STB_IP!:5555"
    ) else (
        set "ANDROID_SERIAL=!STB_IP!"
    )
    echo Connecting to !ANDROID_SERIAL!...
    adb -s !ANDROID_SERIAL! get-state >nul 2>&1 || adb disconnect !ANDROID_SERIAL! >nul 2>&1
    adb connect !ANDROID_SERIAL!
)

echo.
adb devices
echo.

if "!ANDROID_SERIAL!"=="" (
    set "DEV_COUNT=0"
    for /f "tokens=1,2" %%a in ('adb devices 2^>nul') do (
        if "%%b"=="device" (
            set /a DEV_COUNT+=1
            set "DEV_!DEV_COUNT!=%%a"
        )
    )
    if !DEV_COUNT! equ 1 (
        set "ANDROID_SERIAL=!DEV_1!"
    ) else if !DEV_COUNT! gtr 1 (
        echo  [*] Multiple authorized ADB devices detected:
        for /l %%i in (1,1,!DEV_COUNT!) do echo      [%%i] !DEV_%%i!
        set "DEV_CHOICE="
        set /p DEV_CHOICE="Select target STB [1-!DEV_COUNT!, default 1]: "
        if defined DEV_CHOICE set "DEV_CHOICE=!DEV_CHOICE: =!"
        if "!DEV_CHOICE!"=="" set "DEV_CHOICE=1"
        for %%k in (!DEV_CHOICE!) do set "ANDROID_SERIAL=!DEV_%%k!"
        if "!ANDROID_SERIAL!"=="" set "ANDROID_SERIAL=!DEV_1!"
    )
)
if "!ANDROID_SERIAL!"=="" (
    echo [ERROR] No authorized ADB device detected!
    pause
    exit /b 1
)
adb -s !ANDROID_SERIAL! get-state >nul 2>&1
if !ERRORLEVEL! neq 0 (
    echo "!ANDROID_SERIAL!" | findstr ":" >nul && (
        adb disconnect !ANDROID_SERIAL! >nul 2>&1
        adb connect !ANDROID_SERIAL! >nul 2>&1
        adb -s !ANDROID_SERIAL! get-state >nul 2>&1
    )
)
if !ERRORLEVEL! neq 0 (
    echo [ERROR] Could not connect to authorized ADB device !ANDROID_SERIAL!.
    pause
    exit /b 1
)
echo [+] Active ADB Target: !ANDROID_SERIAL!

echo [1/5] Disabling Carrier Telemetry, OTAs ^& Force Updates...
adb shell "settings put global ota_disable_automatic_update 1; settings put secure jio_software_update_download 0; settings put global development_settings_enabled 1; settings put global adb_allowed_connection_time 0; for p in com.jio.tr069client com.rjil.jio.stb.commandreceiver com.jio.httpupdate com.jio.usbupdate com.jio.stbadservice com.jio.appoptimizer com.rjil.podlogservice com.jio.adc.aka com.teamviewer.quicksupport.addon.jio_stb com.teamviewer.quicksupport.addon.jio com.jio.backgroundscheduler com.jio.jiosmartsecurityserver com.jiostb.inactivitytimer com.bluebank.resetservice; do pm path $p >/dev/null 2>&1 && { pm uninstall -k --user 0 $p >/dev/null 2>&1; pm disable-user --user 0 $p >/dev/null 2>&1; }; done" >nul 2>&1

echo [2/5] Disabling Non-Required Carrier Bloatware ^(Preserving OTT ^& User Apps^)...
adb shell "for p in com.jio.store com.jio.stb.catv com.jio.bioscopecontentservice com.jio.adc.embedded com.jio.smartmemorymanager com.jio.product.exploremyremote com.jio.stb.bot com.jio.screensaver com.jio.systemstats com.jio.stb.hotellauncher com.android.gallery3d com.android.camera2 com.jio.yt; do pm path $p >/dev/null 2>&1 && { pm disable-user --user 0 $p >/dev/null 2>&1; pm suspend --user 0 $p >/dev/null 2>&1; pm uninstall -k --user 0 $p >/dev/null 2>&1; }; done" >nul 2>&1

echo [3/5] Disabling Default Jio Launcher Ads ^(if Custom Launcher Present^)...
adb shell "if pm path com.gathin.tvhome >/dev/null 2>&1; then pm disable-user --user 0 com.iwedia.ui.rjio.launcher.reliance >/dev/null 2>&1; cmd role clear-role-holders --user 0 android.app.role.HOME >/dev/null 2>&1; cmd role add-role-holder --user 0 android.app.role.HOME com.gathin.tvhome >/dev/null 2>&1; cmd package set-home-activity --user 0 com.gathin.tvhome/.MainActivity >/dev/null 2>&1 || cmd package set-home-activity com.gathin.tvhome/.MainActivity >/dev/null 2>&1; elif pm path com.klevico.monet >/dev/null 2>&1; then pm disable-user --user 0 com.iwedia.ui.rjio.launcher.reliance >/dev/null 2>&1; cmd role clear-role-holders --user 0 android.app.role.HOME >/dev/null 2>&1; cmd role add-role-holder --user 0 android.app.role.HOME com.klevico.monet >/dev/null 2>&1; cmd package set-home-activity --user 0 com.klevico.monet/.HomeActivity >/dev/null 2>&1 || cmd package set-home-activity com.klevico.monet/.HomeActivity >/dev/null 2>&1; fi" >nul 2>&1

echo [4/5] Keeping Accessibility OFF for Instant Volume Ramping...
echo [5/5] Optimizing Window Animations, Wi-Fi Latency ^& Boot Persistence...
adb shell "settings put secure accessibility_enabled 0; settings delete secure enabled_accessibility_services; settings put global adb_enabled 1; settings put global window_animation_scale 0.5; settings put global transition_animation_scale 0.5; settings put global animator_duration_scale 0.5; settings delete secure jio_key_block; settings delete secure jio_block_activity; settings put global wifi_scan_always_enabled 1; settings put global wifi_scan_throttle_enabled 0; settings put global wifi_wakeup_enabled 1; settings put global wifi_sleep_policy 2; settings put global wifi_on 1; settings put global network_avoid_bad_wifi 0" >nul 2>&1

echo.
echo [OK] Debloat and performance optimizations successfully applied!
echo.
pause
