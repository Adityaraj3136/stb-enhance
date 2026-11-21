@echo off
setlocal enabledelayedexpansion
title Jio STB Screen Recorder - New STB Installer

echo =====================================================================
echo       Jio STB Screen Recorder - New STB Automated Installer
echo =====================================================================
echo.

set "SCRIPT_DIR=%~dp0"
set "APK_DIR=%SCRIPT_DIR%APKs"

REM 1. Prompt for STB IP or Device ID
set /p TARGET_IP="Enter target STB IP address (or press ENTER if already connected via USB/ADB): "

if not "%TARGET_IP%"=="" (
    echo [*] Connecting to STB at %TARGET_IP%:5555...
    adb connect %TARGET_IP%:5555
    set "ADB_DEV=-s %TARGET_IP%:5555"
) else (
    set "ADB_DEV="
    echo [*] Using default connected ADB device...
)

echo.
echo [*] Checking connected ADB devices:
adb devices
echo.

REM 2. Verify APK files exist
if not exist "%APK_DIR%\ScreenRecorder.apk" (
    echo [ERROR] %APK_DIR%\ScreenRecorder.apk not found!
    pause
    exit /b 1
)

if not exist "%APK_DIR%\SmartRemoteService.apk" (
    echo [ERROR] %APK_DIR%\SmartRemoteService.apk not found!
    pause
    exit /b 1
)

REM 3. Install APKs
echo [*] Installing ScreenRecorder.apk...
adb %ADB_DEV% install -r -d "%APK_DIR%\ScreenRecorder.apk"
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Failed to install ScreenRecorder.apk
    pause
    exit /b 1
)

echo [*] Installing SmartRemoteService.apk...
adb %ADB_DEV% install -r -d "%APK_DIR%\SmartRemoteService.apk"
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Failed to install SmartRemoteService.apk
    pause
    exit /b 1
)

REM 4. Grant Permissions for ScreenRecorder
echo.
echo [*] Configuring permissions for ScreenRecorder (com.stb.screenrecorder)...
adb %ADB_DEV% shell "pm grant com.stb.screenrecorder android.permission.RECORD_AUDIO"
adb %ADB_DEV% shell "pm grant com.stb.screenrecorder android.permission.WRITE_SECURE_SETTINGS"
adb %ADB_DEV% shell "pm grant com.stb.screenrecorder android.permission.WRITE_EXTERNAL_STORAGE"
adb %ADB_DEV% shell "pm grant com.stb.screenrecorder android.permission.READ_EXTERNAL_STORAGE"
adb %ADB_DEV% shell "cmd appops set com.stb.screenrecorder MANAGE_EXTERNAL_STORAGE allow"
adb %ADB_DEV% shell "cmd appops set com.stb.screenrecorder SYSTEM_ALERT_WINDOW allow"
adb %ADB_DEV% shell "cmd appops set com.stb.screenrecorder RECORD_AUDIO allow"
adb %ADB_DEV% shell "cmd appops set com.stb.screenrecorder PROJECT_MEDIA allow"

REM 5. Grant Permissions for SmartRemoteService
echo.
echo [*] Configuring permissions for SmartRemoteService (com.stb.smartremote)...
adb %ADB_DEV% shell "pm grant com.stb.smartremote android.permission.WRITE_SECURE_SETTINGS"
adb %ADB_DEV% shell "pm grant com.stb.smartremote android.permission.READ_LOGS"
adb %ADB_DEV% shell "cmd appops set com.stb.smartremote SYSTEM_ALERT_WINDOW allow"

REM 6. Initialize Global Settings
echo.
echo [*] Initializing Global Recorder Settings...
adb %ADB_DEV% shell "settings put global stb_screen_recorder_active 0"
adb %ADB_DEV% shell "settings put global stb_screen_recorder_paused 0"

REM 7. Launch SmartRemoteService
echo.
echo [*] Starting SmartRemoteService background key interceptor...
adb %ADB_DEV% shell "am force-stop com.stb.smartremote"
adb %ADB_DEV% shell "am start-foreground-service -n com.stb.smartremote/.RemoteKeyService"

REM 8. Verify Safety Invariants
echo.
echo =====================================================================
echo [*] Verifying System Safety Invariants:
echo ---------------------------------------------------------------------
for /f "tokens=*" %%a in ('adb %ADB_DEV% shell "settings get secure accessibility_enabled"') do (
    echo     accessibility_enabled: %%a  (MUST BE 0)
)
for /f "tokens=*" %%a in ('adb %ADB_DEV% shell "dumpsys input | grep InputFilterEnabled"') do (
    echo     %%a (MUST BE false)
)
echo =====================================================================

REM 9. Final Instructions
echo.
echo [SUCCESS] ScreenRecorder installed and configured successfully!
echo.
echo Remote Control Key Mappings:
echo   - RECORD key (scanCode 167) or 'R': Start / Stop Screen Recording
echo   - PLAY/PAUSE key (scanCode 164):    Pause / Resume Screen Recording
echo   - MIC / ASSIST key (scanCode 217):  Toggle Audio Mode during recording:
echo       * RED Dot / Text:   Mode 0 - Internal Sound Only (A2DP Hi-Fi Playback)
echo       * GREEN Dot / Text: Mode 1 - Bluetooth Mic + Internal in Recording
echo   - 'M' Key / Keycode 248:            Toggle Audio Mode (same as Mic key)
echo.
echo Launching ScreenRecorder MainActivity for first-time setup...
adb %ADB_DEV% shell "am start -n com.stb.screenrecorder/.MainActivity"

echo.
pause
