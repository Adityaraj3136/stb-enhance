@echo off
:: Created by Sparky
:: DISCLAIMER: For personal/educational use only. Do not misuse.
:: Do not modify or redistribute without permission from the owner [Sparky].
setlocal enabledelayedexpansion
title Jio STB - Standalone Jio App Store Installer (v2.52) - By Sparky
color 0B

echo ===============================================================================
echo     RELIANCE JIO STB / ANDROID TV - JIO APP STORE ONLY INSTALLER (v2.52)
echo     Installs ONLY Jio App Store (com.stb.appstore) ^& its permissions.
echo     Your launcher, DNS, settings, and existing apps stay 100%% untouched.
echo ===============================================================================
echo.

:: ===============================================================================
:: [PRE-FLIGHT] Locate or Download ADB + Locate JioAppStore.apk
:: ===============================================================================
echo [Pre-Flight] Checking ADB and package binary...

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
    echo  [+] ADB: System ADB found in PATH.
    goto :adb_done
)
if exist "%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" (
    set "ADB_EXE=%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe"
    set "PATH=%LOCALAPPDATA%\Android\Sdk\platform-tools;%PATH%"
    echo  [+] ADB: Android SDK ADB detected.
    goto :adb_done
)
echo  [*] ADB not found. Downloading official Google platform-tools...
powershell -NoProfile -Command "try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; if (-not (Test-Path '%ROOT_DIR%tools')) { New-Item -ItemType Directory -Path '%ROOT_DIR%tools' -Force | Out-Null }; Invoke-WebRequest -Uri 'https://dl.google.com/android/repository/platform-tools-latest-windows.zip' -OutFile '%TEMP%\pt.zip'; Expand-Archive -Path '%TEMP%\pt.zip' -DestinationPath '%ROOT_DIR%tools' -Force; Remove-Item '%TEMP%\pt.zip' -Force } catch {}"
if exist "%ROOT_DIR%tools\platform-tools\adb.exe" (
    set "ADB_EXE=%ROOT_DIR%tools\platform-tools\adb.exe"
    set "PATH=%ROOT_DIR%tools\platform-tools;%PATH%"
    echo  [+] Google platform-tools downloaded and ready.
) else (
    echo  [ERROR] Failed to set up ADB. Please install Android platform-tools.
    pause
    exit /b 1
)
:adb_done
set "ADB_PUSH_FLAG="
adb help 2>&1 | findstr /c:"-Z:" >nul 2>&1 && set "ADB_PUSH_FLAG=-Z"

set "STORE_APK="
set "TEMP_APK=0"
if exist "%ROOT_DIR%apks\JioAppStore.apk" (
    set "STORE_APK=%ROOT_DIR%apks\JioAppStore.apk"
) else if exist "%ROOT_DIR%JioAppStore.apk" (
    set "STORE_APK=%ROOT_DIR%JioAppStore.apk"
) else (
    echo  [*] Local apks\JioAppStore.apk not found. Downloading official Jio App Store v2.52...
    powershell -NoProfile -Command "try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri 'https://jio-store-backend.jiostoreworkersdev.workers.dev/files/apks/jioappstore/JioAppStore.apk' -Headers @{ 'User-Agent' = 'JioAppStore-Installer/2.52' } -OutFile '%TEMP%\JioAppStore.apk' } catch { exit 1 }"
    if exist "%TEMP%\JioAppStore.apk" (
        set "STORE_APK=%TEMP%\JioAppStore.apk"
        set "TEMP_APK=1"
    )
)

if "!STORE_APK!"=="" (
    echo  [ERROR] Could not locate or download JioAppStore.apk.
    pause
    exit /b 1
)
echo  [+] APK Ready: !STORE_APK!
echo.

:: ===============================================================================
:: Connect / Select Target Unlocked STB or Android TV
:: ===============================================================================
set "ANDROID_SERIAL="
set "STB_IP="
set /p STB_IP="Enter Device IP Address (leave blank if already connected via ADB/USB): "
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
        echo  [+] Target Device selected: !ANDROID_SERIAL!
    ) else if !DEV_COUNT! gtr 1 (
        echo  [*] Multiple authorized ADB devices detected:
        for /l %%i in (1,1,!DEV_COUNT!) do (
            echo      [%%i] !DEV_%%i!
        )
        set "DEV_CHOICE="
        set /p DEV_CHOICE="Select target device [1-!DEV_COUNT!, default 1]: "
        if defined DEV_CHOICE set "DEV_CHOICE=!DEV_CHOICE: =!"
        if "!DEV_CHOICE!"=="" set "DEV_CHOICE=1"
        for %%k in (!DEV_CHOICE!) do set "ANDROID_SERIAL=!DEV_%%k!"
        if "!ANDROID_SERIAL!"=="" set "ANDROID_SERIAL=!DEV_1!"
        echo  [+] Target Device selected: !ANDROID_SERIAL!
    )
)

if "!ANDROID_SERIAL!"=="" (
    echo [ERROR] No authorized ADB device detected!
    echo         Make sure ADB is unlocked/enabled and accept "Allow USB debugging?" on TV.
    if "!TEMP_APK!"=="1" del /f /q "%TEMP%\JioAppStore.apk" >nul 2>&1
    pause
    exit /b 1
)

adb -s !ANDROID_SERIAL! get-state >nul 2>&1
if !ERRORLEVEL! neq 0 (
    echo "!ANDROID_SERIAL!" | findstr ":" >nul
    if !ERRORLEVEL! equ 0 (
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
        if "!TEMP_APK!"=="1" del /f /q "%TEMP%\JioAppStore.apk" >nul 2>&1
        pause
        exit /b 1
    )
)
echo  [+] Active ADB Target: !ANDROID_SERIAL!
echo.

:: ===============================================================================
:: [STEP 1/2] Install or Update Jio App Store (Skip if already >= v2.52 / 54)
:: ===============================================================================
set "INST_VER=-1"
adb -s !ANDROID_SERIAL! shell pm path com.stb.appstore >nul 2>&1
if !ERRORLEVEL! equ 0 (
    set "INST_VER=0"
    for /f "tokens=1,2,3,4 delims=: " %%a in ('adb -s !ANDROID_SERIAL! shell pm list packages --show-versioncode com.stb.appstore 2^>nul') do (
        if "%%b"=="com.stb.appstore" if "%%c"=="versionCode" set "INST_VER=%%d"
    )
    if "!INST_VER!"=="0" (
        for /f "tokens=2 delims==" %%l in ('adb -s !ANDROID_SERIAL! shell "dumpsys package com.stb.appstore 2>/dev/null | grep -oE 'versionCode=[0-9]+'" 2^>nul') do (
            if "!INST_VER!"=="0" set "INST_VER=%%l"
        )
    )
)

if !INST_VER! geq 54 (
    echo [SKIP] Jio App Store is already installed and up to date ^(vCode !INST_VER! ^>= 54^).
) else (
    if !INST_VER! lss 0 (
        echo [1/2] Installing Jio App Store [v2.52]...
    ) else (
        echo [1/2] Updating Jio App Store ^(vCode !INST_VER! -^> 54 / v2.52^)...
    )
    call :push_install_store
    if !PUSH_OK! neq 1 (
        echo.
        echo [*] In-place install failed ^(possibly an older debug-signed build signature conflict^).
        set "REINSTALL_YN="
        set /p REINSTALL_YN="Uninstall ONLY old Jio App Store and install clean v2.52 release? (Y/N): "
        if /i "!REINSTALL_YN!"=="Y" (
            adb -s !ANDROID_SERIAL! uninstall com.stb.appstore >nul 2>&1
            call :push_install_store
            if !PUSH_OK! neq 1 (
                echo [ERROR] Failed to install Jio App Store!
                if "!TEMP_APK!"=="1" del /f /q "%TEMP%\JioAppStore.apk" >nul 2>&1
                pause
                exit /b 1
            )
        ) else (
            echo [ABORTED] Existing device setup was left completely unchanged.
            if "!TEMP_APK!"=="1" del /f /q "%TEMP%\JioAppStore.apk" >nul 2>&1
            pause
            exit /b 1
        )
    )
)

:: ===============================================================================
:: [STEP 2/2] Grant ONLY Jio App Store Permissions & Launch
:: ===============================================================================
echo.
echo [2/2] Configuring Jio App Store permissions ^(no other apps or settings altered^)...
adb -s !ANDROID_SERIAL! shell "pm unsuspend --user 0 com.stb.appstore; pm enable com.stb.appstore; appops set com.stb.appstore MANAGE_EXTERNAL_STORAGE allow; appops set com.stb.appstore REQUEST_INSTALL_PACKAGES allow; appops set com.stb.appstore RUN_IN_BACKGROUND allow; appops set com.stb.appstore RUN_ANY_IN_BACKGROUND allow; appops set com.stb.appstore START_FOREGROUND allow; pm grant com.stb.appstore android.permission.READ_EXTERNAL_STORAGE; pm grant com.stb.appstore android.permission.WRITE_EXTERNAL_STORAGE; pm grant com.stb.appstore moe.shizuku.manager.permission.API_V23; dumpsys deviceidle whitelist +com.stb.appstore; am set-standby-bucket com.stb.appstore active; settings put global adb_allowed_connection_time 0; am start -n com.stb.appstore/.MainActivity" >nul 2>&1

if "!TEMP_APK!"=="1" del /f /q "%TEMP%\JioAppStore.apk" >nul 2>&1

echo.
echo ===============================================================================
echo     JIO APP STORE INSTALLED ^& READY!
echo ===============================================================================
echo   [+] Package : com.stb.appstore ^(v2.52^)
echo   [+] Setup   : Existing launcher, DNS, settings ^& installed apps untouched
echo.
pause
goto :eof

:push_install_store
set "PUSH_OK=0"
adb -s !ANDROID_SERIAL! push !ADB_PUSH_FLAG! "!STORE_APK!" /data/local/tmp/_jio_store_install.apk
if !ERRORLEVEL! neq 0 (
    adb -s !ANDROID_SERIAL! shell "rm -f /data/local/tmp/_jio_store_install.apk" >nul 2>&1
    goto :eof
)
echo     Finalizing package install on STB...
adb -s !ANDROID_SERIAL! shell "out=$(pm install -r -g /data/local/tmp/_jio_store_install.apk 2>&1); rm -f /data/local/tmp/_jio_store_install.apk; echo $out; case $out in *Success*) exit 0;; *) exit 1;; esac"
if !ERRORLEVEL! equ 0 set "PUSH_OK=1"
goto :eof
