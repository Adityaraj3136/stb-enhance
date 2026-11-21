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

echo [1/3] Installing Google Cast Receiver v1.68 (32-bit ARMv7)...
adb install -r "%~dp0GoogleCast_v1.68.410410_armeabi-v7a.apk"
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Failed to install Google Cast APK!
    pause
    exit /b 1
)

echo.
echo [2/3] Activating Cast Receiver Proxy Service...
adb shell am startservice com.google.android.apps.mediashell/com.google.android.apps.cast.CastReceiverProxyService

echo.
echo [3/3] Installing Cast Discovery Switch App (v1.3)...
adb install -r "%~dp0CastDiscoverySwitch.apk"
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Failed to install Cast Discovery Switch APK!
    pause
    exit /b 1
)

echo.
echo =====================================================================
echo    INSTALLATION COMPLETE!
echo =====================================================================
echo  1. Google Cast Receiver is active on ports 8008 (Eureka) & 8009 (TLS).
echo  2. Open 'Google Cast' on your TV launcher to toggle discovery ON/OFF.
echo.
if not "!STB_IP!"=="" (
    echo Testing Eureka Discovery endpoint...
    curl -s -m 3 http://!STB_IP!:8008/setup/eureka_info
    echo.
)
echo Done. Press any key to exit.
pause >nul
