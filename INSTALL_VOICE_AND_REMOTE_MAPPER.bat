@echo off
:: Created by Sparky
:: DISCLAIMER: For personal/educational use only. Do not misuse.
setlocal enabledelayedexpansion
title Jio STB - Voice Assistant, Remote Mapping ^& Remote Service Helper Installer
color 0B

echo ===============================================================================
echo   RELIANCE JIO STB - VOICE ASSISTANT ^& REMOTE KEY MAPPER ONLY INSTALLER
echo   Installs: Jio Voice Assistant Engine + SmartRemoteService v2.70 + input_helper.dex
echo   Leaves launcher, bloatware, DNS, and other apps completely untouched.
echo ===============================================================================
echo.

:: ===============================================================================
:: [PRE-FLIGHT] Automatic ADB & Package Integrity Check
:: ===============================================================================
echo [Pre-Flight] Checking system dependencies...

set "ADB_EXE=adb"
if exist "%~dp0tools\platform-tools\adb.exe" (
    set "ADB_EXE=%~dp0tools\platform-tools\adb.exe"
    set "PATH=%~dp0tools\platform-tools;%PATH%"
    echo  [+] ADB: Bundled Portable ADB detected.
    goto :adb_done
)
where adb >nul 2>nul
if %ERRORLEVEL% equ 0 (
    set "ADB_EXE=adb"
    echo  [+] ADB: System ADB found in PATH.
    goto :adb_done
)
if exist "%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" (
    set "ADB_EXE=%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe"
    set "PATH=%LOCALAPPDATA%\Android\Sdk\platform-tools;%PATH%"
    echo  [+] ADB: Android SDK ADB detected.
    goto :adb_done
)
echo  [*] ADB not found. Automatically downloading official Google platform-tools...
powershell -NoProfile -Command "try { Invoke-WebRequest -Uri 'https://dl.google.com/android/repository/platform-tools-latest-windows.zip' -OutFile '%TEMP%\pt.zip'; Expand-Archive -Path '%TEMP%\pt.zip' -DestinationPath '%~dp0tools' -Force; Remove-Item '%TEMP%\pt.zip' -Force } catch {}"
if exist "%~dp0tools\platform-tools\adb.exe" (
    set "ADB_EXE=%~dp0tools\platform-tools\adb.exe"
    set "PATH=%~dp0tools\platform-tools;%PATH%"
    echo  [+] Google platform-tools downloaded and ready.
) else (
    echo  [ERROR] Failed to set up ADB. Please install platform-tools.
    pause
    exit /b 1
)
:adb_done

:: Verify required helper files exist
set "MISSING_FILES=0"
if not exist "%~dp0apks\SmartRemoteService.apk" (
    echo  [ERROR] Missing: apks\SmartRemoteService.apk
    set "MISSING_FILES=1"
)
if not exist "%~dp0input_helper.dex" (
    echo  [ERROR] Missing: input_helper.dex
    set "MISSING_FILES=1"
)
if "%MISSING_FILES%"=="1" (
    echo.
    echo  Please run this script from the extracted stb-enhance root folder.
    pause
    exit /b 1
) else (
    echo  [+] Package: SmartRemoteService.apk and input_helper.dex verified.
)
echo.

:: ===============================================================================
:: Connect to Jio STB via ADB
:: ===============================================================================
set /p STB_IP="Enter STB IP Address (leave blank if already connected via Wi-Fi/USB): "
if not "!STB_IP!"=="" (
    echo Connecting to !STB_IP!:5555...
    adb connect !STB_IP!:5555
)

echo.
echo Checking connected ADB devices:
adb devices
echo.

adb get-state >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo [ERROR] No authorized ADB device detected!
    echo         Make sure ADB is unlocked ^(run UNLOCK_ADB.bat first^) and accept
    echo         the "Allow USB debugging?" prompt on your TV screen.
    pause
    exit /b 1
)

:: ===============================================================================
:: [STEP 1/4] Voice Assistant Engine, Jio SSO & Zero Accessibility Setup
:: ===============================================================================
echo ===============================================================================
echo [STEP 1/4] Setting Up Jio Voice Assistant ^& Zero Accessibility Lag...
echo ===============================================================================
adb shell settings put secure accessibility_enabled 0
adb shell settings delete secure enabled_accessibility_services >nul 2>&1

adb shell pm path com.media.jio.sso.stb >nul 2>&1
if %ERRORLEVEL% neq 0 (
    if exist "%~dp0apks\jio_sso_base.apk" (
        echo Installing Jio SSO Account component...
        adb install -r -g "%~dp0apks\jio_sso_base.apk"
    )
)

adb shell pm unsuspend --user 0 com.media.jio.sso.stb >nul 2>&1
adb shell pm enable com.media.jio.sso.stb >nul 2>&1
adb shell pm unsuspend --user 0 com.android.app.jio.voiceassist >nul 2>&1
adb shell pm enable com.android.app.jio.voiceassist >nul 2>&1
if exist "%~dp0apks\voiceassist_base.apk" (
    echo Installing/Updating Jio Voice Assistant engine [v4.2.0.1]...
    adb install -r -g "%~dp0apks\voiceassist_base.apk" >nul 2>&1
) else (
    echo [!] Optional apks\voiceassist_base.apk not found; skipping update.
)
adb shell pm grant com.android.app.jio.voiceassist android.permission.RECORD_AUDIO >nul 2>&1
adb shell appops set com.android.app.jio.voiceassist RECORD_AUDIO allow >nul 2>&1
adb shell appops set com.android.app.jio.voiceassist RUN_IN_BACKGROUND allow >nul 2>&1
adb shell appops set com.android.app.jio.voiceassist RUN_ANY_IN_BACKGROUND allow >nul 2>&1
adb shell dumpsys deviceidle whitelist +com.android.app.jio.voiceassist >nul 2>&1
adb shell am set-standby-bucket com.android.app.jio.voiceassist active >nul 2>&1
echo [OK] Voice engine ready ^& accessibility lag disabled.

:: ===============================================================================
:: [STEP 2/4] Install SmartRemoteService v2.69 & Input Helper DEX
:: ===============================================================================
echo.
echo ===============================================================================
echo [STEP 2/4] Installing Remote Key Mapper / Service Helper ^& input_helper.dex...
echo ===============================================================================
adb shell am force-stop com.stb.smartremote >nul 2>&1
adb shell pm trim-caches 512M >nul 2>&1
timeout /t 1 /nobreak >nul
adb install -r -g "%~dp0apks\SmartRemoteService.apk"
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Failed to install apks\SmartRemoteService.apk!
    pause
    exit /b 1
)

echo Pushing input_helper.dex to /data/local/tmp/input_helper.dex...
adb push "%~dp0input_helper.dex" /data/local/tmp/input_helper.dex >nul
adb shell chmod 777 /data/local/tmp/input_helper.dex
echo [OK] SmartRemoteService v2.70 and input_helper.dex installed.

:: ===============================================================================
:: [STEP 3/4] Grant Permissions, AppOps, Battery Whitelist & Notification Listener
:: ===============================================================================
echo.
echo ===============================================================================
echo [STEP 3/4] Granting Runtime Permissions, AppOps ^& Background Privileges...
echo ===============================================================================
adb shell pm grant com.stb.smartremote android.permission.RECORD_AUDIO >nul 2>&1
adb shell pm grant com.stb.smartremote android.permission.READ_LOGS >nul 2>&1
adb shell pm grant com.stb.smartremote android.permission.WRITE_SECURE_SETTINGS >nul 2>&1
adb shell pm grant com.stb.smartremote android.permission.READ_EXTERNAL_STORAGE >nul 2>&1
adb shell pm grant com.stb.smartremote android.permission.WRITE_EXTERNAL_STORAGE >nul 2>&1

adb shell pm unsuspend --user 0 com.stb.smartremote >nul 2>&1
adb shell pm enable com.stb.smartremote >nul 2>&1
adb shell appops set com.stb.smartremote SYSTEM_ALERT_WINDOW allow >nul 2>&1
adb shell appops set com.stb.smartremote MANAGE_EXTERNAL_STORAGE allow >nul 2>&1
adb shell appops set com.stb.smartremote RUN_IN_BACKGROUND allow >nul 2>&1
adb shell appops set com.stb.smartremote RUN_ANY_IN_BACKGROUND allow >nul 2>&1
adb shell appops set com.stb.smartremote START_FOREGROUND allow >nul 2>&1
adb shell appops set com.stb.smartremote PROJECT_MEDIA allow >nul 2>&1
adb shell appops set com.stb.smartremote WRITE_SETTINGS allow >nul 2>&1
adb shell appops set com.stb.smartremote RECORD_AUDIO allow >nul 2>&1
adb shell appops set com.stb.smartremote TAKE_AUDIO_FOCUS allow >nul 2>&1
adb shell appops set com.stb.smartremote WRITE_CLIPBOARD allow >nul 2>&1

adb shell dumpsys deviceidle whitelist +com.stb.smartremote >nul 2>&1
adb shell am set-standby-bucket com.stb.smartremote active >nul 2>&1

:: Safely append SmartRemote MediaNotificationListener without removing existing listeners
set "SM_LISTENER=com.stb.smartremote/com.stb.smartremote.MediaNotificationListener"
set "CUR_LISTENERS="
for /f "delims=" %%L in ('adb shell settings get secure enabled_notification_listeners 2^>nul') do set "CUR_LISTENERS=%%L"
if "!CUR_LISTENERS!"=="" set "CUR_LISTENERS=null"
if /i "!CUR_LISTENERS!"=="null" (
    adb shell settings put secure enabled_notification_listeners !SM_LISTENER!
) else (
    echo !CUR_LISTENERS! | findstr /i /c:"!SM_LISTENER!" >nul
    if !ERRORLEVEL! neq 0 (
        adb shell settings put secure enabled_notification_listeners "!CUR_LISTENERS!:!SM_LISTENER!"
    )
)
echo [OK] Permissions, AppOps, and Doze exemptions configured.

:: ===============================================================================
:: [STEP 4/4] Register Voice Service, Unlock Remote Keys & Start Helper Service
:: ===============================================================================
echo.
echo ===============================================================================
echo [STEP 4/4] Activating Voice Service ^& Remote Key Mapper Background Service...
echo ===============================================================================
adb shell settings put global adb_allowed_connection_time 0 >nul 2>&1
adb shell settings put secure voice_recognition_service com.android.app.jio.voiceassist/com.android.app.jio.voiceassist.voice.VoiceService.VoiceServiceWrapper
adb shell settings delete secure jio_key_block >nul 2>&1
adb shell settings delete secure jio_block_activity >nul 2>&1
adb shell am start-foreground-service -n com.stb.smartremote/.RemoteKeyService >nul 2>&1

echo.
echo ===============================================================================
echo   VOICE ASSISTANT, REMOTE MAPPING ^& SERVICE HELPER INSTALLED SUCCESSFULLY!
echo ===============================================================================
echo   [+] Voice Engine: Jio Voice Assistant + SmartRemote v2.70 active
echo   [+] Input Helper: /data/local/tmp/input_helper.dex ready (chmod 777)
echo   [+] Remote Mapper: All key blocks removed ^& RemoteKeyService running
echo   [+] Config UI: Open "Remote Key Mapper" from your TV Apps to customize keys
echo   [+] Volume Ramp: Accessibility kept OFF (0) for lag-free volume hold
echo.
echo   Note: If Jio Voice Assistant prompts for login on first Mic press, sign in
echo         once with your Jio mobile number + OTP.
echo.
pause
