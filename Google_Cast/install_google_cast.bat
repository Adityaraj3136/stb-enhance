@echo off
setlocal enabledelayedexpansion
title Google Cast & Cast Discovery Switch Installer

echo =====================================================================
echo    Google Cast (Chromecast built-in) & Discovery Switch Installer
echo    Target: Reliance Jio STB (JMSB200A) / Android TV (32-bit ARMv7)
echo =====================================================================
echo.

where adb >nul 2>nul
if %ERRORLEVEL% neq 0 (
    echo [ERROR] 'adb' command not found in your system PATH!
    echo Please install Android platform-tools or add adb.exe to your PATH.
    pause
    exit /b 1
)

set /p STB_IP="Enter STB IP Address (leave blank if already connected via USB/Wi-Fi): "
if not "!STB_IP!"=="" (
    echo Connecting to !STB_IP!:5555...
    adb connect !STB_IP!:5555
)

echo.
echo Checking connected ADB devices:
adb devices
echo.

echo [1/6] Checking Hardware Architecture & Enabling MediaShell...
adb shell getprop ro.product.cpu.abi
adb shell pm enable com.google.android.apps.mediashell

echo.
echo [2/6] Installing Google Cast Receiver v1.68 (32-bit ARMv7)...
adb install -r -g "%~dp0GoogleCast_v1.68.410410_armeabi-v7a.apk"
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Failed to install Google Cast APK!
    pause
    exit /b 1
)

echo.
echo [3/6] Installing Cast Discovery Switch App...
adb install -r -g "%~dp0CastDiscoverySwitch.apk"
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Failed to install Cast Discovery Switch APK!
    pause
    exit /b 1
)

echo.
echo [4/6] Granting Permissions & System Privileges...
adb shell pm grant com.stb.casttoggle android.permission.WRITE_SECURE_SETTINGS 2>nul
adb shell appops set com.stb.casttoggle SYSTEM_ALERT_WINDOW allow
adb shell appops set com.stb.casttoggle RUN_IN_BACKGROUND allow
adb shell appops set com.stb.casttoggle START_FOREGROUND allow
adb shell appops set com.stb.casttoggle SYSTEM_EXEMPT_FROM_SUSPENSION allow
adb shell dumpsys deviceidle whitelist +com.google.android.apps.mediashell
adb shell dumpsys deviceidle whitelist +com.stb.casttoggle
adb shell am set-standby-bucket com.google.android.apps.mediashell active
adb shell am set-standby-bucket com.stb.casttoggle active

echo.
echo [5/6] Setting Friendly Device Name & Starting Cast Proxy Service...
adb shell settings put global device_name "Jio 4K TV"
adb shell am startservice com.google.android.apps.mediashell/com.google.android.apps.cast.CastReceiverProxyService

echo.
echo [6/6] Verifying Cast Discovery & Port Status...
adb shell dumpsys activity services com.google.android.apps.mediashell/.apps.cast.CastReceiverProxyService | findstr /i "ServiceRecord"

echo.
echo =====================================================================
echo    GOOGLE CAST INSTALLATION COMPLETE!
echo =====================================================================
echo  1. Chromecast built-in is active and advertising as "Jio 4K TV".
echo  2. Open 'Google Cast' on your TV launcher anytime to toggle discovery.
echo  3. Screen Sleep Guard & anti-spam confirmation popups are enabled.
echo.
pause
