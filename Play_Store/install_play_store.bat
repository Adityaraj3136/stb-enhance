@echo off
setlocal enabledelayedexpansion
title Google Play Store (Aurora Store TV Client) Installer

echo =====================================================================
echo    Google Play Store Client (Aurora Store Leanback TV) Installer
echo    Target: Reliance Jio STB (JMSB200A) / Android TV (Android 9/11)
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

echo [1/3] Sideloading Aurora Play Store Client APK...
adb install -r -g "%~dp0AuroraStore.apk"
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Failed to install AuroraStore.apk!
    pause
    exit /b 1
)

echo.
echo [2/3] Granting Package Installation & Storage Permissions...
adb shell appops set com.aurora.store REQUEST_INSTALL_PACKAGES allow
adb shell pm grant com.aurora.store android.permission.READ_EXTERNAL_STORAGE 2>nul
adb shell pm grant com.aurora.store android.permission.WRITE_EXTERNAL_STORAGE 2>nul

echo.
echo [3/3] Launching Play Store Client on TV...
adb shell am start -n com.aurora.store/.ComposeActivity

echo.
echo =====================================================================
echo    GOOGLE PLAY STORE INSTALLATION COMPLETE!
echo =====================================================================
echo  1. Open Aurora Store on your TV launcher.
echo  2. Select 'Anonymous' (or log in with your personal Google account).
echo  3. Search, download, and install any app directly from the Google Play catalog.
echo.
pause
