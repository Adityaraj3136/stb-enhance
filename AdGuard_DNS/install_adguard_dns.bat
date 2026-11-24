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

echo [1/4] Installing AdGuard DNS Manager APK (v2.2 Minimalist)...
adb install -r -g "%~dp0AdGuardDNS.apk"
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Failed to install AdGuard DNS APK!
    pause
    exit /b 1
)

echo.
echo [2/4] Granting WRITE_SECURE_SETTINGS & AppOps Permissions...
adb shell pm grant com.adguard.dnstoggle android.permission.WRITE_SECURE_SETTINGS
adb shell appops set com.adguard.dnstoggle SYSTEM_ALERT_WINDOW allow
adb shell appops set com.adguard.dnstoggle RUN_IN_BACKGROUND allow
adb shell dumpsys deviceidle whitelist +com.adguard.dnstoggle

echo.
echo [3/4] Activating Encrypted DNS-over-TLS (dns.adguard-dns.com)...
adb shell settings put global private_dns_mode hostname
adb shell settings put global private_dns_specifier dns.adguard-dns.com

echo.
echo [4/4] Verifying System DNS State...
adb shell settings get global private_dns_mode
adb shell settings get global private_dns_specifier

echo.
echo Launching AdGuard DNS UI on TV...
adb shell am start -n com.adguard.dnstoggle/.MainActivity

echo.
echo =====================================================================
echo    ADGUARD DNS INSTALLATION COMPLETE!
echo =====================================================================
echo  1. Private DNS is active using encrypted DNS-over-TLS (Port 853).
echo  2. Ads, telemetry, and tracking queries are filtered box-wide.
echo  3. Open 'AdGuard DNS' on your TV launcher to switch DNS providers.
echo.
pause
