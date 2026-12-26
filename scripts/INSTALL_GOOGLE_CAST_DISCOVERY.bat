@echo off
setlocal enabledelayedexpansion
title Google Cast Discovery Switch ^& Dependency Installer

echo =====================================================================
echo    Google Cast Discovery App ^& Receiver Dependency Installer
echo    Installs:
echo      1. Google Cast Receiver (com.google.android.apps.mediashell)
echo      2. Google Cast Discovery Switch (com.stb.casttoggle)
echo      3. Required Runtime Permissions, AppOps ^& Doze Whitelist
echo =====================================================================
echo.

REM --- Resolve ADB binary (bundled tools first, then PATH) ---
set "ROOT_DIR=%~dp0..\"
set "ADB_EXE="
if exist "%ROOT_DIR%tools\platform-tools\adb.exe" (
    set "ADB_EXE=%ROOT_DIR%tools\platform-tools\adb.exe"
) else if exist "%ROOT_DIR%adb_unlock\platform-tools\adb.exe" (
    set "ADB_EXE=%ROOT_DIR%adb_unlock\platform-tools\adb.exe"
) else (
    for /f "delims=" %%i in ('where adb 2^>nul') do (
        if "!ADB_EXE!"=="" set "ADB_EXE=%%i"
    )
)

if "!ADB_EXE!"=="" (
    echo [ERROR] adb.exe not found in tools\platform-tools\, adb_unlock\platform-tools\, or system PATH.
    pause
    exit /b 1
)
echo [+] Using ADB: !ADB_EXE!

REM --- Locate APKs (Google_Cast\, apks\, or root) ---
set "CAST_APK="
if exist "%ROOT_DIR%Google_Cast\GoogleCast_v1.68.410410_armeabi-v7a.apk" (
    set "CAST_APK=%ROOT_DIR%Google_Cast\GoogleCast_v1.68.410410_armeabi-v7a.apk"
) else if exist "%ROOT_DIR%apks\GoogleCast_v1.68.410410_armeabi-v7a.apk" (
    set "CAST_APK=%ROOT_DIR%apks\GoogleCast_v1.68.410410_armeabi-v7a.apk"
) else if exist "%ROOT_DIR%GoogleCast_v1.68.410410_armeabi-v7a.apk" (
    set "CAST_APK=%ROOT_DIR%GoogleCast_v1.68.410410_armeabi-v7a.apk"
)

set "SWITCH_APK="
if exist "%ROOT_DIR%Google_Cast\CastDiscoverySwitch.apk" (
    set "SWITCH_APK=%ROOT_DIR%Google_Cast\CastDiscoverySwitch.apk"
) else if exist "%ROOT_DIR%apks\CastDiscoverySwitch.apk" (
    set "SWITCH_APK=%ROOT_DIR%apks\CastDiscoverySwitch.apk"
) else if exist "%ROOT_DIR%CastDiscoverySwitch.apk" (
    set "SWITCH_APK=%ROOT_DIR%CastDiscoverySwitch.apk"
)

if "!CAST_APK!"=="" (
    echo [ERROR] Missing dependency APK: GoogleCast_v1.68.410410_armeabi-v7a.apk
    pause
    exit /b 1
)
if "!SWITCH_APK!"=="" (
    echo [ERROR] Missing app APK: CastDiscoverySwitch.apk
    pause
    exit /b 1
)
echo [+] Dependency APK : !CAST_APK!
echo [+] Discovery App  : !SWITCH_APK!
echo.

REM --- Target STB selection (supports CLI arg or interactive prompt) ---
set "STB_IP=%~1"
if "!STB_IP!"=="" (
    set /p STB_IP="Enter STB IP Address (e.g. 192.168.8.167, or blank if already connected): "
)

set "ADB_TARGET="
if not "!STB_IP!"=="" (
    echo !STB_IP! | findstr ":" >nul
    if errorlevel 1 (
        set "TARGET_SERIAL=!STB_IP!:5555"
    ) else (
        set "TARGET_SERIAL=!STB_IP!"
    )
    echo Connecting to !TARGET_SERIAL!...
    "!ADB_EXE!" connect !TARGET_SERIAL!
    set "ADB_TARGET=-s !TARGET_SERIAL!"
)

echo.
echo Checking connected ADB target...
"!ADB_EXE!" !ADB_TARGET! get-state >nul 2>nul
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Target STB is not connected or not authorized.
    echo Current ADB devices:
    "!ADB_EXE!" devices
    echo.
    echo Tip: Approve "Always allow from this computer" on your TV if prompted, or enter a single STB IP.
    pause
    exit /b 1
)

echo.
echo [1/6] Checking CPU Architecture ^& Enabling MediaShell Dependency...
for /f "usebackq delims=" %%a in (`""!ADB_EXE!" !ADB_TARGET! shell getprop ro.product.cpu.abi"`) do set "CPU_ABI=%%a"
echo       Device ABI: !CPU_ABI!
if /i not "!CPU_ABI!"=="armeabi-v7a" if /i not "!CPU_ABI!"=="armeabi" (
    echo [WARN] Expected 32-bit ARMv7 ^(armeabi-v7a^), device reported "!CPU_ABI!".
)
"!ADB_EXE!" !ADB_TARGET! shell "cmd package install-existing com.google.android.apps.mediashell >/dev/null 2>&1; pm unsuspend com.google.android.apps.mediashell >/dev/null 2>&1; pm enable com.google.android.apps.mediashell"
if %ERRORLEVEL% neq 0 (
    echo [WARN] Could not pre-enable com.google.android.apps.mediashell; continuing to APK install...
)

echo.
echo [2/6] Installing Google Cast Receiver Dependency ^(v1.68 ARMv7^)...
"!ADB_EXE!" !ADB_TARGET! install -r -g "!CAST_APK!"
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Failed to install GoogleCast_v1.68.410410_armeabi-v7a.apk!
    pause
    exit /b 1
)

echo.
echo [3/6] Installing Google Cast Discovery Switch ^(com.stb.casttoggle^)...
"!ADB_EXE!" !ADB_TARGET! install -r -g "!SWITCH_APK!"
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Failed to install CastDiscoverySwitch.apk!
    pause
    exit /b 1
)

echo.
echo [4/6] Granting Required Permissions, AppOps ^& Background Exemptions...
"!ADB_EXE!" !ADB_TARGET! shell "pm grant com.google.android.apps.mediashell android.permission.READ_PHONE_STATE 2>/dev/null; pm grant com.google.android.apps.mediashell android.permission.READ_EXTERNAL_STORAGE 2>/dev/null; pm grant com.google.android.apps.mediashell android.permission.WRITE_EXTERNAL_STORAGE 2>/dev/null; pm grant com.google.android.apps.mediashell android.permission.POST_NOTIFICATIONS 2>/dev/null; pm grant com.google.android.apps.mediashell android.permission.BLUETOOTH_CONNECT 2>/dev/null; true"

"!ADB_EXE!" !ADB_TARGET! shell "appops set com.stb.casttoggle SYSTEM_ALERT_WINDOW allow; appops set com.stb.casttoggle RUN_IN_BACKGROUND allow; appops set com.stb.casttoggle RUN_ANY_IN_BACKGROUND allow; appops set com.stb.casttoggle START_FOREGROUND allow"
"!ADB_EXE!" !ADB_TARGET! shell "appops set com.google.android.apps.mediashell SYSTEM_ALERT_WINDOW allow; appops set com.google.android.apps.mediashell RUN_IN_BACKGROUND allow; appops set com.google.android.apps.mediashell RUN_ANY_IN_BACKGROUND allow; appops set com.google.android.apps.mediashell START_FOREGROUND allow"

"!ADB_EXE!" !ADB_TARGET! shell "dumpsys deviceidle whitelist +com.google.android.apps.mediashell >/dev/null; dumpsys deviceidle whitelist +com.stb.casttoggle >/dev/null"
"!ADB_EXE!" !ADB_TARGET! shell "am set-standby-bucket com.google.android.apps.mediashell active >/dev/null 2>&1; am set-standby-bucket com.stb.casttoggle active >/dev/null 2>&1; true"

REM Keep local loopback ADB authorization (used by CastDiscoverySwitch) from expiring
"!ADB_EXE!" !ADB_TARGET! shell "settings put global adb_allowed_connection_time 0"

echo.
echo [5/6] Configuring Cast Discovery State ^& Starting Receiver Proxy...
for /f "usebackq delims=" %%d in (`""!ADB_EXE!" !ADB_TARGET! shell settings get global device_name"`) do set "CUR_NAME=%%d"
if "!CUR_NAME!"=="" set "CUR_NAME=null"
if /i "!CUR_NAME!"=="null" (
    "!ADB_EXE!" !ADB_TARGET! shell "settings put global device_name 'Jio 4K TV'"
    set "CUR_NAME=Jio 4K TV"
) else if /i "!CUR_NAME!"=="JioSTB" (
    "!ADB_EXE!" !ADB_TARGET! shell "settings put global device_name 'Jio 4K TV'"
    set "CUR_NAME=Jio 4K TV"
)
echo       Cast Device Name: !CUR_NAME!
"!ADB_EXE!" !ADB_TARGET! shell "settings put global google_cast_status 1"
"!ADB_EXE!" !ADB_TARGET! shell "(am startservice com.google.android.apps.mediashell/.CastReceiverProxyService || am startservice com.google.android.apps.mediashell/com.google.android.apps.cast.CastReceiverProxyService) >/dev/null 2>&1; true"

echo.
echo [6/6] Verifying Installation ^& Active Cast Service...
"!ADB_EXE!" !ADB_TARGET! shell "pm path com.google.android.apps.mediashell; pm path com.stb.casttoggle"
"!ADB_EXE!" !ADB_TARGET! shell "dumpsys activity services com.google.android.apps.mediashell | grep -i ServiceRecord | head -n 5"

echo.
echo =====================================================================
echo    GOOGLE CAST DISCOVERY ^& DEPENDENCY READY!
echo =====================================================================
echo  - Installed:
echo      * Google Cast Receiver ^(com.google.android.apps.mediashell^)
echo      * Google Cast Discovery Switch ^(com.stb.casttoggle^)
echo  - Permissions, AppOps, Doze whitelist, and active bucket applied.
echo  - First time you toggle Cast ON/OFF inside the 'Google Cast' app,
echo    approve the on-TV "Allow USB debugging?" prompt ^(Always allow^) so
echo    the local loopback switch can enable/disable discovery seamlessly.
echo.
if "%~2"=="--no-pause" exit /b 0
pause
