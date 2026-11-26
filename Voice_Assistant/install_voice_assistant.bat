@echo off
setlocal enabledelayedexpansion
title Smart Voice Assistant & Multi-Key Remote Service Installer

echo =====================================================================
echo    Smart Voice Assistant & Remote Multi-Key Dispatcher Installer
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

echo [1/7] Installing SmartRemoteService APK (v2.40)...
adb install -r -g "%~dp0SmartRemoteService.apk"
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Failed to install SmartRemoteService.apk!
    pause
    exit /b 1
)

echo.
echo [2/7] Deploying Fast Background Input Helper DEX...
adb push "%~dp0input_helper.dex" /data/local/tmp/input_helper.dex
adb shell chmod 777 /data/local/tmp/input_helper.dex

echo.
echo [3/7] Granting Critical Runtime Permissions...
adb shell pm grant com.stb.smartremote android.permission.RECORD_AUDIO
adb shell pm grant com.stb.smartremote android.permission.READ_LOGS
adb shell pm grant com.stb.smartremote android.permission.WRITE_SECURE_SETTINGS

echo.
echo [4/7] Configuring AppOps Privileges ^& Background Policies...
adb shell appops set com.stb.smartremote SYSTEM_ALERT_WINDOW allow
adb shell appops set com.stb.smartremote RUN_IN_BACKGROUND allow
adb shell appops set com.stb.smartremote START_FOREGROUND allow
adb shell appops set com.stb.smartremote SYSTEM_EXEMPT_FROM_SUSPENSION allow
adb shell appops set com.stb.smartremote PROJECT_MEDIA allow
adb shell appops set com.stb.smartremote WRITE_SETTINGS allow
adb shell appops set com.stb.smartremote RECORD_AUDIO allow
adb shell appops set com.stb.smartremote TAKE_AUDIO_FOCUS allow
adb shell appops set com.stb.smartremote WRITE_CLIPBOARD allow
adb shell dumpsys deviceidle whitelist +com.stb.smartremote
adb shell am set-standby-bucket com.stb.smartremote active

echo.
echo [5/7] Registering VoiceProxyService, Fast Wi-Fi Scan ^& Carrier Unlocks...
adb shell settings put secure jio_key_block ""
adb shell settings put secure jio_block_activity ""
adb shell settings put secure voice_recognition_service com.stb.smartremote/.VoiceProxyService
adb shell settings put global wifi_scan_always_enabled 1
adb shell settings put global wifi_scan_throttle_enabled 0
adb shell settings put global wifi_wakeup_enabled 1
adb shell settings put global wifi_sleep_policy 2

echo.
echo [6/7] Ensuring Accessibility is OFF (Smooth Instant Volume Hold-to-Ramp)...
adb shell settings put secure accessibility_enabled 0
adb shell settings put secure enabled_accessibility_services '""'

echo.
echo [7/7] Starting MainActivity ^(grants Android 11 foreground mic capability --M^)...
adb shell am start -n com.stb.smartremote/.MainActivity
timeout /t 2 /nobreak >nul
adb shell "dumpsys activity processes com.stb.smartremote | grep curCapability"

echo.
echo =====================================================================
echo    SMART VOICE ASSISTANT v2.40 INSTALLATION COMPLETE!
echo =====================================================================
echo  1. VoiceProxyService bound with Android 11 mic capability (--M).
echo  2. Hotstar Hold-to-Talk, Mic key, SmartTube, Castle & Home AI ready.
echo  3. Custom Canvas EqualizerView & fast boot Wi-Fi auto-connect enabled.
echo  4. Remote buttons mapped:
echo     - Mic Key: Contextual AI Voice Search & Home Assistant
echo     - Live TV / Guide: Direct 550+ TV channels (JTV)
echo     - Record (167) / Profile (63): Screen Recorder Start/Stop & Audio Mode
echo     - Back in Cast / Media: Clean recovery to Monet Home
echo  5. Zero Accessibility overhead maintains 100%% instant volume ramping.
echo.
pause
