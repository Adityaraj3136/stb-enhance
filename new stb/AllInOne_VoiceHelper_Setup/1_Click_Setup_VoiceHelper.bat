@echo off
:: Created by Sparky
:: DISCLAIMER: For personal/educational use only. Do not misuse.
:: Do not modify or redistribute without permission from the owner [Sparky].
setlocal enabledelayedexpansion
title Jio STB - Smart Voice Helper ^& SSO One-Click Setup - By Sparky
color 0B

echo ===============================================================================
echo     JIO STB SMART VOICE HELPER ^& CARRIER UNLOCK - ALL-IN-ONE INSTALLER
echo     Target: Reliance Jio STB [JMSB200A / JMSD200A] - Android TV 9 / 11
echo     Created by Sparky
echo     DISCLAIMER: Do not misuse. Do not modify without permission from owner.
echo ===============================================================================
echo.

where adb >nul 2>nul
if %ERRORLEVEL% neq 0 (
    echo [ERROR] 'adb' command not found in your system PATH!
    echo Please install Android platform-tools or add adb.exe to your system PATH.
    pause
    exit /b 1
)

set /p STB_IP="Enter STB IP Address (leave blank if already connected via Wi-Fi/USB): "
if not "!STB_IP!"=="" (
    echo Connecting to !STB_IP!:5555...
    adb connect !STB_IP!:5555
)

echo.
echo Checking connected ADB devices:
adb devices
echo.

echo [1/8] Checking factory Jio Voice ^& SSO components...
adb shell pm path com.media.jio.sso.stb >nul 2>&1
if %ERRORLEVEL% neq 0 (
    if exist "%~dp0apks\jio_sso_base.apk" (
        echo Installing missing Jio SSO base package...
        adb install -r -g "%~dp0apks\jio_sso_base.apk"
    )
)

if exist "%~dp0apks\voiceassist_base.apk" (
    echo Installing/Updating Jio Voice Assistant base package [v4.2.0.1]...
    adb install -r -g "%~dp0apks\voiceassist_base.apk" >nul 2>&1
)

echo.
echo [2/8] Restoring Saved Jio SSO Login Session (Cookies ^& Tokens)...
if exist "%~dp0sso_backup.ab" (
    echo Initiating automatic SSO session restore...
    start /b "" adb restore "%~dp0sso_backup.ab"
    timeout /t 2 /nobreak >nul
    adb shell input tap 1440 1032
    echo [OK] Auto-confirmed 'RESTORE MY DATA' on TV screen.
) else (
    echo [SKIP] No sso_backup.ab found.
)

echo.
echo [3/8] Installing SmartRemoteService v2.67 (Voice Helper)...
adb install -r -g "%~dp0SmartRemoteService.apk"
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Failed to install SmartRemoteService.apk!
    pause
    exit /b 1
)

echo.
echo [4/8] Deploying Fast Background Input Helper DEX...
if exist "%~dp0input_helper.dex" (
    adb push "%~dp0input_helper.dex" /data/local/tmp/input_helper.dex
    adb shell chmod 777 /data/local/tmp/input_helper.dex
    echo [OK] Input helper deployed.
)

echo.
echo [5/8] Granting Critical Runtime ^& AppOps Permissions...
adb shell pm grant com.stb.smartremote android.permission.RECORD_AUDIO
adb shell pm grant com.stb.smartremote android.permission.READ_LOGS
adb shell pm grant com.stb.smartremote android.permission.WRITE_SECURE_SETTINGS
adb shell pm grant com.stb.smartremote android.permission.READ_EXTERNAL_STORAGE >nul 2>&1
adb shell pm grant com.stb.smartremote android.permission.WRITE_EXTERNAL_STORAGE >nul 2>&1

adb shell appops set com.stb.smartremote SYSTEM_ALERT_WINDOW allow
adb shell appops set com.stb.smartremote MANAGE_EXTERNAL_STORAGE allow
adb shell appops set com.stb.smartremote RUN_IN_BACKGROUND allow
adb shell appops set com.stb.smartremote START_FOREGROUND allow
adb shell appops set com.stb.smartremote PROJECT_MEDIA allow
adb shell appops set com.stb.smartremote WRITE_SETTINGS allow
adb shell appops set com.stb.smartremote RECORD_AUDIO allow
adb shell appops set com.stb.smartremote TAKE_AUDIO_FOCUS allow
adb shell appops set com.stb.smartremote WRITE_CLIPBOARD allow

adb shell dumpsys deviceidle whitelist +com.stb.smartremote >nul 2>&1
adb shell am set-standby-bucket com.stb.smartremote active >nul 2>&1

echo.
echo [6/8] Anchoring Voice Recognition to Jio Backend ^& Unblocking Carrier Keys...
adb shell settings put secure voice_recognition_service com.android.app.jio.voiceassist/com.android.app.jio.voiceassist.voice.VoiceService.VoiceServiceWrapper
adb shell settings delete secure jio_key_block >nul 2>&1
adb shell settings delete secure jio_block_activity >nul 2>&1
adb shell settings put global wifi_scan_always_enabled 1
adb shell settings put global wifi_scan_throttle_enabled 0
adb shell settings put global wifi_wakeup_enabled 1
adb shell settings put global wifi_sleep_policy 2

echo.
echo [7/8] Ensuring Accessibility is OFF (Zero Latency Volume Ramping)...
adb shell settings put secure accessibility_enabled 0
adb shell settings delete secure enabled_accessibility_services >nul 2>&1

echo.
echo [8/8] Starting Voice Helper Remote Services...
adb shell am startservice -n com.stb.smartremote/.RemoteKeyService
adb shell am start -n com.stb.smartremote/.MainActivity >nul 2>&1

echo.
echo ===============================================================================
echo     INSTALLATION COMPLETE! SMART VOICE HELPER IS READY!
echo ===============================================================================
echo  Features Enabled:
echo   - Remote Mic Button: Launches Voice Helper with live EqualizerView.
echo   - Speech Backend: Uses your logged-in Jio SSO session with instant VAD.
echo   - App Voice Search: In-app typing into SmartTube, Hotstar, Castle, JTV, etc.
echo   - Voice Commands: Hindi + English + Hinglish app launching and playback controls.
echo   - Smooth Volume: Zero accessibility overhead maintains instant volume hold ramp.
echo.
pause
