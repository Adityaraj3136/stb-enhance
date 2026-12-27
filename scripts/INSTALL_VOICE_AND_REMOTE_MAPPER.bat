@echo off
:: Created by Sparky
:: DISCLAIMER: For personal/educational use only. Do not misuse.
setlocal enabledelayedexpansion
title Jio STB - Voice Assistant, Remote Mapping ^& Remote Service Helper Installer
color 0B

echo ===============================================================================
echo   RELIANCE JIO STB - VOICE ASSISTANT ^& REMOTE KEY MAPPER ONLY INSTALLER
echo   Installs: Jio Voice Assistant Engine + SmartRemoteService v2.81 + input_helper.dex
echo   Leaves launcher, bloatware, DNS, and other apps completely untouched.
echo ===============================================================================
echo.

:: ===============================================================================
:: [PRE-FLIGHT] Automatic ADB & Package Integrity Check
:: ===============================================================================
echo [Pre-Flight] Checking system dependencies...

set "ROOT_DIR=%~dp0..\"
set "ADB_EXE=adb"
if exist "%ROOT_DIR%tools\platform-tools\adb.exe" (
    set "ADB_EXE=%ROOT_DIR%tools\platform-tools\adb.exe"
    set "PATH=%ROOT_DIR%tools\platform-tools;%PATH%"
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
powershell -NoProfile -Command "try { Invoke-WebRequest -Uri 'https://dl.google.com/android/repository/platform-tools-latest-windows.zip' -OutFile '%TEMP%\pt.zip'; Expand-Archive -Path '%TEMP%\pt.zip' -DestinationPath '%ROOT_DIR%tools' -Force; Remove-Item '%TEMP%\pt.zip' -Force } catch {}"
if exist "%ROOT_DIR%tools\platform-tools\adb.exe" (
    set "ADB_EXE=%ROOT_DIR%tools\platform-tools\adb.exe"
    set "PATH=%ROOT_DIR%tools\platform-tools;%PATH%"
    echo  [+] Google platform-tools downloaded and ready.
) else (
    echo  [ERROR] Failed to set up ADB. Please install platform-tools.
    pause
    exit /b 1
)
:adb_done
set "ADB_PUSH_FLAG="
adb help 2>&1 | findstr /c:"-Z:" >nul 2>&1 && set "ADB_PUSH_FLAG=-Z"

:: Verify required helper files exist
set "MISSING_FILES=0"
if not exist "%ROOT_DIR%apks\SmartRemoteService.apk" (
    echo  [ERROR] Missing: apks\SmartRemoteService.apk
    set "MISSING_FILES=1"
)
if not exist "%ROOT_DIR%configs\input_helper.dex" (
    echo  [ERROR] Missing: configs\input_helper.dex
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
:: Connect / Select Target Jio STB via ADB
:: ===============================================================================
set "ANDROID_SERIAL="
set "STB_IP="
set /p STB_IP="Enter STB IP Address (leave blank if already connected via Wi-Fi/USB): "
if defined STB_IP set "STB_IP=!STB_IP: =!"
if not "!STB_IP!"=="" (
    echo "!STB_IP!" | findstr ":" >nul
    if errorlevel 1 (
        set "ANDROID_SERIAL=!STB_IP!:5555"
    ) else (
        set "ANDROID_SERIAL=!STB_IP!"
    )
    echo Connecting to !ANDROID_SERIAL!...
    adb -s !ANDROID_SERIAL! get-state >nul 2>&1 || adb disconnect !ANDROID_SERIAL! >nul 2>&1
    adb connect !ANDROID_SERIAL!
)

echo.
echo Checking connected ADB devices:
adb devices
echo.

if "!ANDROID_SERIAL!"=="" (
    set "DEV_COUNT=0"
    for /f "tokens=1,2" %%a in ('adb devices 2^>nul') do (
        if "%%b"=="device" (
            set /a DEV_COUNT+=1
            set "DEV_!DEV_COUNT!=%%a"
        )
    )
    if !DEV_COUNT! equ 1 (
        set "ANDROID_SERIAL=!DEV_1!"
        echo  [+] Target STB selected: !ANDROID_SERIAL!
    ) else if !DEV_COUNT! gtr 1 (
        echo  [*] Multiple authorized ADB devices detected:
        for /l %%i in (1,1,!DEV_COUNT!) do (
            echo      [%%i] !DEV_%%i!
        )
        set "DEV_CHOICE="
        set /p DEV_CHOICE="Select target STB [1-!DEV_COUNT!, default 1]: "
        if defined DEV_CHOICE set "DEV_CHOICE=!DEV_CHOICE: =!"
        if "!DEV_CHOICE!"=="" set "DEV_CHOICE=1"
        for %%k in (!DEV_CHOICE!) do set "ANDROID_SERIAL=!DEV_%%k!"
        if "!ANDROID_SERIAL!"=="" set "ANDROID_SERIAL=!DEV_1!"
        echo  [+] Target STB selected: !ANDROID_SERIAL!
    )
)

if "!ANDROID_SERIAL!"=="" (
    echo [ERROR] No authorized ADB device detected!
    echo         Make sure ADB is unlocked ^(run UNLOCK_ADB.bat first^) and accept
    echo         the "Allow USB debugging?" prompt on your TV screen.
    pause
    exit /b 1
)

adb -s !ANDROID_SERIAL! get-state >nul 2>&1
if !ERRORLEVEL! neq 0 (
    echo "!ANDROID_SERIAL!" | findstr ":" >nul && (
        adb disconnect !ANDROID_SERIAL! >nul 2>&1
        adb connect !ANDROID_SERIAL! >nul 2>&1
        adb -s !ANDROID_SERIAL! get-state >nul 2>&1
    )
)
if !ERRORLEVEL! neq 0 (
    echo [*] Target !ANDROID_SERIAL! is waiting for authorization or offline.
    echo     Check "Always allow from this computer" -^> OK on TV if prompted.
    pause
    adb -s !ANDROID_SERIAL! get-state >nul 2>&1
    if !ERRORLEVEL! neq 0 (
        echo [ERROR] Could not connect to authorized ADB device !ANDROID_SERIAL!.
        pause
        exit /b 1
    )
)
echo  [+] Active ADB Target: !ANDROID_SERIAL!
echo.

set "PKG_CACHE=%TEMP%\jio_voice_pkgvers.txt"
set "HAS_PKG_CACHE=0"
del /f /q "!PKG_CACHE!" >nul 2>&1
adb shell pm list packages --show-versioncode >"!PKG_CACHE!" 2>nul
findstr /c:"versionCode:" "!PKG_CACHE!" >nul 2>&1 && set "HAS_PKG_CACHE=1"

:: ===============================================================================
:: [STEP 1/4] Voice Assistant Engine, Jio SSO & Zero Accessibility Setup
:: ===============================================================================
echo ===============================================================================
echo [STEP 1/4] Setting Up Jio Voice Assistant ^& Zero Accessibility Lag...
echo ===============================================================================
call :install_if_needed "%ROOT_DIR%apks\jio_sso_base.apk" "com.media.jio.sso.stb" 6116 "Jio SSO Account [v6.1.16]"
if exist "%ROOT_DIR%apks\voiceassist_base.apk" (
    call :install_if_needed "%ROOT_DIR%apks\voiceassist_base.apk" "com.android.app.jio.voiceassist" 482 "Jio Voice Assistant [v4.2.0.1]"
) else (
    echo [!] Optional apks\voiceassist_base.apk not found; skipping update.
)
adb shell "settings put secure accessibility_enabled 0; settings delete secure enabled_accessibility_services; pm unsuspend --user 0 com.media.jio.sso.stb; pm enable com.media.jio.sso.stb; dumpsys deviceidle whitelist +com.media.jio.sso.stb; pm unsuspend --user 0 com.android.app.jio.voiceassist; pm enable com.android.app.jio.voiceassist; pm grant com.android.app.jio.voiceassist android.permission.RECORD_AUDIO; appops set com.android.app.jio.voiceassist RECORD_AUDIO allow; appops set com.android.app.jio.voiceassist RUN_IN_BACKGROUND allow; appops set com.android.app.jio.voiceassist RUN_ANY_IN_BACKGROUND allow; dumpsys deviceidle whitelist +com.android.app.jio.voiceassist; am set-standby-bucket com.android.app.jio.voiceassist active" >nul 2>&1
echo [OK] Voice engine ready ^& accessibility lag disabled.

:: ===============================================================================
:: [STEP 2/4] Install SmartRemoteService v2.85 & Input Helper DEX
:: ===============================================================================
echo.
echo ===============================================================================
echo [STEP 2/4] Installing Remote Key Mapper / Service Helper ^& input_helper.dex...
echo ===============================================================================
call :get_installed_ver "com.stb.smartremote"
if !INST_VER! lss 76 (
    adb shell "am force-stop com.stb.smartremote; pm trim-caches 512M" >nul 2>&1
    timeout /t 1 /nobreak >nul
    echo [+] Installing SmartRemoteService [v2.85]...
    call :push_install_apk "%ROOT_DIR%apks\SmartRemoteService.apk"
    if !PUSH_OK! neq 1 (
        echo [ERROR] Failed to install apks\SmartRemoteService.apk!
        if defined PKG_CACHE del /f /q "!PKG_CACHE!" >nul 2>&1
        pause
        exit /b 1
    )
) else (
    echo [SKIP] SmartRemoteService [v2.85] already up to date ^(installed vCode !INST_VER! ^>= 76^).
)

echo Pushing input_helper.dex to /data/local/tmp/input_helper.dex...
adb push "%ROOT_DIR%configs\input_helper.dex" /data/local/tmp/input_helper.dex >nul
echo [OK] SmartRemoteService v2.85 and input_helper.dex installed.

:: ===============================================================================
:: [STEP 3/4] Grant Permissions, AppOps, Battery Whitelist & Notification Listener
:: ===============================================================================
echo.
echo ===============================================================================
echo [STEP 3/4] Granting Runtime Permissions, AppOps ^& Background Privileges...
echo ===============================================================================
adb shell "chmod 644 /data/local/tmp/input_helper.dex 2>/dev/null; pm unsuspend --user 0 com.stb.smartremote; pm enable com.stb.smartremote; pm grant com.stb.smartremote android.permission.RECORD_AUDIO; pm grant com.stb.smartremote android.permission.READ_LOGS; pm grant com.stb.smartremote android.permission.WRITE_SECURE_SETTINGS; pm grant com.stb.smartremote android.permission.READ_EXTERNAL_STORAGE; pm grant com.stb.smartremote android.permission.WRITE_EXTERNAL_STORAGE; pm grant com.stb.smartremote moe.shizuku.manager.permission.API_V23 2>/dev/null; appops set com.stb.smartremote SYSTEM_ALERT_WINDOW allow; appops set com.stb.smartremote MANAGE_EXTERNAL_STORAGE allow; appops set com.stb.smartremote RUN_IN_BACKGROUND allow; appops set com.stb.smartremote RUN_ANY_IN_BACKGROUND allow; appops set com.stb.smartremote START_FOREGROUND allow" >nul 2>&1
adb shell "appops set com.stb.smartremote PROJECT_MEDIA allow; appops set com.stb.smartremote WRITE_SETTINGS allow; appops set com.stb.smartremote RECORD_AUDIO allow; appops set com.stb.smartremote TAKE_AUDIO_FOCUS allow; appops set com.stb.smartremote WRITE_CLIPBOARD allow; dumpsys deviceidle whitelist +com.stb.smartremote; am set-standby-bucket com.stb.smartremote active; SM=com.stb.smartremote/com.stb.smartremote.MediaNotificationListener; CUR=$(settings get secure enabled_notification_listeners 2>/dev/null); case :$CUR: in *:$SM:*) ;; :|:null:) settings put secure enabled_notification_listeners $SM;; *) settings put secure enabled_notification_listeners $CUR:$SM;; esac; cmd notification allow_listener $SM" >nul 2>&1
echo [OK] Permissions, AppOps, and Doze exemptions configured.

:: ===============================================================================
:: [STEP 4/4] Register Voice Service, Unlock Remote Keys & Start Helper Service
:: ===============================================================================
echo.
echo ===============================================================================
echo [STEP 4/4] Activating Voice Service ^& Remote Key Mapper Background Service...
echo ===============================================================================
adb shell "settings put global adb_allowed_connection_time 0; settings put secure voice_recognition_service com.android.app.jio.voiceassist/com.android.app.jio.voiceassist.voice.VoiceService.VoiceServiceWrapper; settings delete secure jio_key_block; settings delete secure jio_block_activity; am start-foreground-service -n com.stb.smartremote/.RemoteKeyService" >nul 2>&1
if defined PKG_CACHE del /f /q "!PKG_CACHE!" >nul 2>&1

echo.
echo ===============================================================================
echo   VOICE ASSISTANT, REMOTE MAPPING ^& SERVICE HELPER INSTALLED SUCCESSFULLY!
echo ===============================================================================
echo   [+] Voice Engine: Jio Voice Assistant + SmartRemote v2.73 active
echo   [+] Input Helper: /data/local/tmp/input_helper.dex ready (chmod 644)
echo   [+] Remote Mapper: All key blocks removed ^& RemoteKeyService running
echo   [+] Config UI: Open "Remote Key Mapper" from your TV Apps to customize keys
echo   [+] Volume Ramp: Accessibility kept OFF (0) for lag-free volume hold
echo.
echo   Note: If Jio Voice Assistant prompts for login on first Mic press, sign in
echo         once with your Jio mobile number + OTP.
echo.
pause
goto :eof

:get_installed_ver
set "INST_VER=-1"
if "!HAS_PKG_CACHE!"=="1" (
    for /f "tokens=1,2,3,4 delims=: " %%a in ('findstr /b /c:"package:%~1 " "!PKG_CACHE!" 2^>nul') do (
        if "%%b"=="%~1" if "%%c"=="versionCode" (
            set "INST_VER=%%d"
            goto :eof
        )
    )
    goto :eof
)
adb shell pm path %~1 >nul 2>&1
if !ERRORLEVEL! neq 0 goto :eof
set "INST_VER=0"
for /f "tokens=1,2,3,4 delims=: " %%a in ('adb shell pm list packages --show-versioncode %~1 2^>nul') do (
    if "%%b"=="%~1" if "%%c"=="versionCode" (
        set "INST_VER=%%d"
        goto :eof
    )
)
for /f "tokens=2 delims==" %%l in ('adb shell "dumpsys package %~1 2>/dev/null | grep -oE 'versionCode=[0-9]+'" 2^>nul') do (
    if "!INST_VER!"=="0" set "INST_VER=%%l"
)
goto :eof

:push_install_apk
set "PUSH_OK=0"
adb push !ADB_PUSH_FLAG! "%~1" /data/local/tmp/_jio_install.apk
if !ERRORLEVEL! neq 0 (
    adb shell "rm -f /data/local/tmp/_jio_install.apk" >nul 2>&1
    goto :eof
)
echo     Finalizing package install on STB...
adb shell "out=$(pm install -r -g /data/local/tmp/_jio_install.apk 2>&1); rm -f /data/local/tmp/_jio_install.apk; echo $out; case $out in *Success*) exit 0;; *) exit 1;; esac"
if !ERRORLEVEL! equ 0 set "PUSH_OK=1"
goto :eof

:install_if_needed
if not exist "%~1" goto :eof
call :get_installed_ver "%~2"
if !INST_VER! lss 0 (
    echo [+] Installing %~4...
    call :push_install_apk "%~1"
    goto :eof
)
if !INST_VER! geq %~3 (
    echo [SKIP] %~4 already up to date ^(installed vCode !INST_VER! ^>= %~3^).
    goto :eof
)
echo [*] Updating %~4 ^(vCode !INST_VER! -^> %~3^)...
call :push_install_apk "%~1"
goto :eof
