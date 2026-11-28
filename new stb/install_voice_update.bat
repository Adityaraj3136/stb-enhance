@echo off
setlocal enabledelayedexpansion
title SmartRemoteService v2.60 - Offline Vosk + BLE Remote Mic Relay Update

echo =====================================================================
echo    SmartRemoteService v2.60 - Login-Free Offline Voice Update
echo    Target: Jio STB (JMSD200A / JMSB200A) - Keeps Accessibility OFF
echo    Features: System BLE Remote Mic Relay + Offline Vosk Indian-English
echo =====================================================================
echo.

where adb >nul 2>nul
if %ERRORLEVEL% neq 0 (
    echo [ERROR] 'adb' command not found in PATH!
    pause
    exit /b 1
)

set /p STB_IP="Enter STB IP Address (leave blank if already connected): "
if not "!STB_IP!"=="" (
    echo Connecting to !STB_IP!:5555...
    adb connect !STB_IP!:5555
)

echo.
adb devices
echo.

echo [1/6] Installing SmartRemoteService v2.60 (Offline Vosk + System BLE Relay)...
adb install -r -g "%~dp0SmartRemoteService.apk"
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Failed to install SmartRemoteService.apk!
    pause
    exit /b 1
)

if exist "%~dp0..\Voice_Assistant\input_helper.dex" (
    echo [2/6] Deploying Background Input Helper DEX...
    adb push "%~dp0..\Voice_Assistant\input_helper.dex" /data/local/tmp/input_helper.dex
    adb shell chmod 777 /data/local/tmp/input_helper.dex
)

echo [3/6] Granting Permissions, Storage Access and AppOps...
adb shell pm grant com.stb.smartremote android.permission.RECORD_AUDIO >nul 2>&1
adb shell pm grant com.stb.smartremote android.permission.READ_LOGS >nul 2>&1
adb shell pm grant com.stb.smartremote android.permission.WRITE_SECURE_SETTINGS >nul 2>&1
adb shell pm grant com.stb.smartremote android.permission.READ_EXTERNAL_STORAGE >nul 2>&1
adb shell pm grant com.stb.smartremote android.permission.WRITE_EXTERNAL_STORAGE >nul 2>&1
adb shell appops set com.stb.smartremote MANAGE_EXTERNAL_STORAGE allow
adb shell appops set com.stb.smartremote SYSTEM_ALERT_WINDOW allow
adb shell appops set com.stb.smartremote RUN_IN_BACKGROUND allow
adb shell appops set com.stb.smartremote START_FOREGROUND allow
adb shell appops set com.stb.smartremote PROJECT_MEDIA allow
adb shell appops set com.stb.smartremote WRITE_SETTINGS allow
adb shell appops set com.stb.smartremote RECORD_AUDIO allow
adb shell appops set com.stb.smartremote TAKE_AUDIO_FOCUS allow
adb shell appops set com.stb.smartremote WRITE_CLIPBOARD allow
adb shell dumpsys deviceidle whitelist +com.stb.smartremote >nul
adb shell am set-standby-bucket com.stb.smartremote active >nul
adb shell pm enable com.jio.stb.remotediagnose >nul 2>&1

echo [4/6] Binding VoiceProxyService (Login-Free) and Enforcing Accessibility OFF...
adb shell "settings put secure voice_recognition_service com.stb.smartremote/.VoiceProxyService"
adb shell "settings put secure accessibility_enabled 0"
adb shell "settings put secure enabled_accessibility_services ''"
adb shell "settings put secure jio_key_block ''"
adb shell "settings put secure jio_block_activity ''"

echo [5/6] Starting MainActivity to grant --M Mic Capability...
adb shell am start -n com.stb.smartremote/.MainActivity
timeout /t 2 /nobreak >nul

echo [6/6] Verifying Live State...
adb shell "dumpsys activity processes com.stb.smartremote | grep curCapability"
adb shell "settings get secure voice_recognition_service"
adb shell "settings get secure accessibility_enabled"
echo.
echo Done!
pause
