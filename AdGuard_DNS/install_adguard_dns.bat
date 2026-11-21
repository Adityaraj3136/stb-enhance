@echo off
setlocal enabledelayedexpansion
title AdGuard Private DNS Manager Installer

echo =====================================================================
echo    AdGuard Private DNS Manager (DoT Port 853) Installer
echo    Target: Reliance Jio STB (JMSB200A) / Android TV (Android 9+)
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

echo [1/2] Installing AdGuard DNS Manager APK (v2.2 Minimalist)...
adb install -r "%~dp0AdGuardDNS.apk"
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Failed to install AdGuard DNS APK!
    pause
    exit /b 1
)

echo.
echo [2/2] Granting WRITE_SECURE_SETTINGS permission...
adb shell pm grant com.adguard.dnstoggle android.permission.WRITE_SECURE_SETTINGS
if %ERRORLEVEL% neq 0 (
    echo [WARNING] Failed to grant WRITE_SECURE_SETTINGS.
    echo Ensure the STB is unlocked and connected properly.
) else (
    echo Permission granted successfully!
)

echo.
echo =====================================================================
echo    INSTALLATION COMPLETE!
echo =====================================================================
echo  1. Open 'AdGuard DNS' on your TV launcher.
echo  2. Select your desired encrypted DNS provider (AdGuard, Cloudflare, etc.).
echo  3. Android will route all DNS queries via DNS-over-TLS on Port 853.
echo.
echo Launching app on TV now...
adb shell am start -n com.adguard.dnstoggle/.MainActivity
echo Done. Press any key to exit.
pause >nul
