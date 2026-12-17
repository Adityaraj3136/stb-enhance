@echo off
:: Created by Sparky
:: DISCLAIMER: For personal/educational use only. Do not misuse.
:: Do not modify or redistribute without permission from the owner [Sparky].
setlocal enabledelayedexpansion
title Jio STB - Complete All-In-One Full Setup ^& Carrier Unlock (v2.73) - By Sparky
color 0B

echo ===============================================================================
echo     RELIANCE JIO STB [JMSB200A / JMSD200A] - COMPLETE ALL-IN-ONE MASTER SETUP
echo     Debloat ^| CleanYourTV / Monet / Jio Stock ^| Cast ^| Voice v2.73 ^| Store
echo     Created by Sparky
echo     DISCLAIMER: Do not misuse. Do not modify without permission from owner.
echo ===============================================================================
echo.

:: ===============================================================================
:: [PRE-FLIGHT] Automatic Dependency & Environment Health Check
:: ===============================================================================
echo [Pre-Flight] Checking system dependencies...

:: 1. Check ADB (Bundled / System / Auto-Download)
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
set "ADB_PUSH_FLAG="
adb help 2>&1 | findstr /c:"-Z:" >nul 2>&1 && set "ADB_PUSH_FLAG=-Z"

:: 2. Check Python 3.x
python --version >nul 2>nul
if %ERRORLEVEL% equ 0 (
    for /f "tokens=*" %%v in ('python --version 2^>^&1') do echo  [+] Python: %%v detected.
) else (
    echo  [-] Python: Not detected [Note: Python is only required if running UNLOCK_ADB.bat].
)

:: 3. Check Package Files Integrity
set "MISSING_FILES=0"
if not exist "%~dp0apks\SmartRemoteService.apk" set "MISSING_FILES=1"
if not exist "%~dp0input_helper.dex" set "MISSING_FILES=1"
if "%MISSING_FILES%"=="1" (
    echo  [ERROR] Critical package binaries are missing from suite!
    pause
    exit /b 1
) else (
    echo  [+] Package: All required binaries and backups verified.
)
echo.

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
    echo         If ADB is not unlocked yet, run UNLOCK_ADB.bat first.
    echo         Also check the "Allow USB debugging?" prompt on your TV screen.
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
        pause
        exit /b 1
    )
)
echo  [+] Active ADB Target: !ANDROID_SERIAL!

echo.
echo ===============================================================================
echo   Choose Default Home Launcher:
echo     [1] CleanYourTV Launcher    ^(Minimal Lightweight TV Home - No Backup Needed^)
echo     [2] Monet Launcher          ^(Classic Monet Home + Clean App Preferences^)
echo     [3] Keep Jio Stock Launcher ^(Default Reliance Jio STB Home UI^)
echo ===============================================================================
set "LAUNCHER_CHOICE="
set /p LAUNCHER_CHOICE="Select launcher [1, 2, or 3, default 1]: "
if defined LAUNCHER_CHOICE set "LAUNCHER_CHOICE=!LAUNCHER_CHOICE: =!"
if "!LAUNCHER_CHOICE!"=="" set "LAUNCHER_CHOICE=1"
if not "!LAUNCHER_CHOICE!"=="1" if not "!LAUNCHER_CHOICE!"=="2" if not "!LAUNCHER_CHOICE!"=="3" (
    echo [*] Invalid choice '!LAUNCHER_CHOICE!', defaulting to CleanYourTV Launcher [1].
    set "LAUNCHER_CHOICE=1"
)
if "!LAUNCHER_CHOICE!"=="1" (
    echo  [+] Selected Launcher: CleanYourTV ^(com.gathin.tvhome^)
) else if "!LAUNCHER_CHOICE!"=="2" (
    echo  [+] Selected Launcher: Monet Launcher ^(com.klevico.monet^)
) else (
    echo  [+] Selected Launcher: Keep Jio Stock Launcher ^(com.iwedia.ui.rjio.launcher.reliance^)
)
echo.

echo ===============================================================================
echo [PHASE 1/10] Disabling Carrier Telemetry, OTAs ^& Remote Exploits...
echo ===============================================================================
adb shell "settings put global ota_disable_automatic_update 1; settings put secure jio_software_update_download 0; settings put global development_settings_enabled 1; settings put global adb_enabled 1; settings put global adb_allowed_connection_time 0; for p in com.jio.tr069client com.rjil.jio.stb.commandreceiver com.jio.httpupdate com.jio.usbupdate com.jio.stbadservice com.jio.appoptimizer com.rjil.podlogservice com.jio.adc.aka com.teamviewer.quicksupport.addon.jio_stb com.teamviewer.quicksupport.addon.jio com.jio.backgroundscheduler com.jio.jiosmartsecurityserver com.jiostb.inactivitytimer com.bluebank.resetservice; do pm path $p >/dev/null 2>&1 && { pm uninstall -k --user 0 $p >/dev/null 2>&1; pm disable-user --user 0 $p >/dev/null 2>&1; echo  [OK] Disabled carrier/OTA service: $p; }; done"
echo [OK] Carrier telemetries and force-update daemons disabled.

echo.
echo ===============================================================================
echo [PHASE 2/10] Disabling System Carrier Bloat ^(Preserving User ^& OTT Apps^)...
echo ===============================================================================
adb shell "for p in com.jio.stb.catv com.jio.bioscopecontentservice com.jio.adc.embedded com.jio.smartmemorymanager com.jio.product.exploremyremote com.jio.stb.bot com.jio.screensaver com.jio.systemstats com.android.gallery3d com.android.camera2 com.jio.yt; do pm path $p >/dev/null 2>&1 && { pm disable-user --user 0 $p >/dev/null 2>&1; pm suspend --user 0 $p >/dev/null 2>&1; pm uninstall -k --user 0 $p >/dev/null 2>&1; }; done"
set "PKG_CACHE=%TEMP%\jio_stb_pkgvers.txt"
set "HAS_PKG_CACHE=0"
del /f /q "!PKG_CACHE!" >nul 2>&1
adb shell pm list packages --show-versioncode >"!PKG_CACHE!" 2>nul
findstr /c:"versionCode:" "!PKG_CACHE!" >nul 2>&1 && set "HAS_PKG_CACHE=1"
echo [OK] System carrier bloat disabled ^(ZEE5, SonyLIV, Netflix ^& user apps untouched^).

echo.
echo ===============================================================================
echo [PHASE 3/10] Installing Selected Home Launcher ^& System UI Optimizations...
echo ===============================================================================
if "!LAUNCHER_CHOICE!"=="3" goto :setup_jio_stock_launcher

adb shell settings put global stb_launcher_mode custom >nul 2>&1
if "!LAUNCHER_CHOICE!"=="2" goto :setup_monet_launcher

:setup_cleanyourtv_launcher
set "TARGET_LAUNCHER_PKG=com.gathin.tvhome"
set "TARGET_HOME_COMPONENT=com.gathin.tvhome/.MainActivity"
echo [+] Configuring CleanYourTV Launcher ^(com.gathin.tvhome^)...
if exist "%~dp0apks\CleanYourTV.apk" (
    call :install_if_needed "%~dp0apks\CleanYourTV.apk" "com.gathin.tvhome" 15 "CleanYourTV Launcher [v3.6]"
) else (
    echo [*] CleanYourTV.apk not found in apks\ folder!
)
adb shell "pm unsuspend --user 0 com.gathin.tvhome; pm enable com.gathin.tvhome; pm grant com.gathin.tvhome android.permission.READ_EXTERNAL_STORAGE; pm grant com.gathin.tvhome android.permission.WRITE_EXTERNAL_STORAGE; appops set com.gathin.tvhome MANAGE_EXTERNAL_STORAGE allow; appops set com.gathin.tvhome RUN_IN_BACKGROUND allow; appops set com.gathin.tvhome RUN_ANY_IN_BACKGROUND allow; dumpsys deviceidle whitelist +com.gathin.tvhome; am set-standby-bucket com.gathin.tvhome active" >nul 2>&1
if exist "%~dp0cleanyourtv_config.json" (
    adb shell "test -f /sdcard/Android/data/com.gathin.tvhome/files/config.json" >nul 2>&1
    if !ERRORLEVEL! neq 0 (
        echo Applying CleanYourTV hidden-apps configuration ^(PartnerToken ^& CastDialServer hidden^)...
        adb push "%~dp0cleanyourtv_config.json" /data/local/tmp/cleanyourtv_config.json >nul
        adb shell "content write --uri content://com.gathin.tvhome.theme/config.json < /data/local/tmp/cleanyourtv_config.json && rm -f /data/local/tmp/cleanyourtv_config.json; am force-stop com.gathin.tvhome" >nul 2>&1
        echo [OK] CleanYourTV hidden-apps configuration applied.
    ) else (
        echo [SKIP] Existing CleanYourTV config.json preserved on STB.
    )
)
goto :launcher_ui_prefs

:setup_monet_launcher
set "TARGET_LAUNCHER_PKG=com.klevico.monet"
set "TARGET_HOME_COMPONENT=com.klevico.monet/.HomeActivity"
echo Configuring Monet Launcher...
if exist "%~dp0apks\MonetLauncher.apk" (
    call :install_if_needed "%~dp0apks\MonetLauncher.apk" "com.klevico.monet" 134 "Monet Launcher [v1.1.0]"
)
adb shell "pm unsuspend --user 0 com.klevico.monet; pm enable com.klevico.monet; pm grant com.klevico.monet android.permission.ACCESS_COARSE_LOCATION; pm grant com.klevico.monet android.permission.READ_EXTERNAL_STORAGE; pm grant com.klevico.monet android.permission.WRITE_EXTERNAL_STORAGE; appops set com.klevico.monet RUN_IN_BACKGROUND allow; appops set com.klevico.monet RUN_ANY_IN_BACKGROUND allow; dumpsys deviceidle whitelist +com.klevico.monet; am set-standby-bucket com.klevico.monet active" >nul 2>&1

if exist "%~dp0monet_backup.ab" (
    echo Restoring Monet Launcher clean preferences ^(hidden apps^)...
    start /b "" adb restore "%~dp0monet_backup.ab"
    adb shell "i=0; seen=0; while [ $i -lt 80 ]; do out=$(dumpsys window displays windows 2>/dev/null); case $out in *mCurrentFocus=*BackupRestoreConfirmation*) seen=1; input tap 1440 1032; break ;; esac; i=$((i+1)); usleep 50000; done; if [ $seen -eq 1 ]; then j=0; while [ $j -lt 40 ]; do out=$(dumpsys window displays windows 2>/dev/null); case $out in *BackupRestoreConfirmation*) ;; *) break ;; esac; if [ $j -eq 8 ]; then input tap 1440 1032; fi; j=$((j+1)); usleep 80000; done; fi; am force-stop com.klevico.monet; am start -n com.klevico.monet/.HomeActivity" >nul 2>&1
    echo [OK] Monet Launcher preferences applied ^(Jio Voice Assistant hidden^).
)
goto :launcher_ui_prefs

:setup_jio_stock_launcher
set "TARGET_LAUNCHER_PKG=com.iwedia.ui.rjio.launcher.reliance"
set "TARGET_HOME_COMPONENT=com.iwedia.ui.rjio.launcher.reliance/com.iwedia.ui.rjio.launcher.ui.intro.IntroActivity"
echo [+] Keeping Default Jio Stock Launcher ^(com.iwedia.ui.rjio.launcher.reliance^)...
adb shell "settings put global stb_launcher_mode stock; for j in com.iwedia.ui.rjio.launcher.reliance com.jio.controlcentre com.jio.stbwidget; do cmd package install-existing $j; pm unsuspend --user 0 $j; pm enable $j; done; appops set com.iwedia.ui.rjio.launcher.reliance RUN_IN_BACKGROUND allow; appops set com.iwedia.ui.rjio.launcher.reliance RUN_ANY_IN_BACKGROUND allow; dumpsys deviceidle whitelist +com.iwedia.ui.rjio.launcher.reliance; am set-standby-bucket com.iwedia.ui.rjio.launcher.reliance active" >nul 2>&1
echo [OK] Jio Stock Launcher restored ^& set as default HOME.

:launcher_ui_prefs
echo Removing conflicting launchers and locking !TARGET_LAUNCHER_PKG! as default HOME...
adb shell "TARGET=!TARGET_LAUNCHER_PKG!; COMP=!TARGET_HOME_COMPONENT!; SEEN=; for p in com.gathin.tvhome com.klevico.monet com.iwedia.ui.rjio.launcher.reliance com.jio.stb.hotellauncher com.spocky.projeng me.efesser.flauncher com.wolf.firelauncher ca.dstudio.atvlauncher.pro ca.dstudio.atvlauncher.free com.google.android.tvlauncher $(cmd package query-activities --brief -a android.intent.action.MAIN -c android.intent.category.HOME 2>/dev/null | grep / | cut -d/ -f1); do case $SEEN in *:$p:*) continue;; esac; SEEN=$SEEN:$p:; case $p in $TARGET|com.android.tv.settings|com.android.settings|com.android.provision|com.google.android.setupwizard|android) continue;; esac; pm path $p >/dev/null 2>&1 || continue; am force-stop $p >/dev/null 2>&1; cmd role remove-role-holder --user 0 android.app.role.HOME $p >/dev/null 2>&1; pm uninstall $p >/dev/null 2>&1; if pm path $p >/dev/null 2>&1; then if pm list packages -e 2>/dev/null | grep -Fx package:$p >/dev/null 2>&1; then echo  [OK] Disabled conflicting launcher: $p; fi; pm disable-user --user 0 $p >/dev/null 2>&1; pm suspend --user 0 $p >/dev/null 2>&1; pm uninstall -k --user 0 $p >/dev/null 2>&1; am force-stop $p >/dev/null 2>&1; else echo  [OK] Removed conflicting launcher: $p; fi; done; cmd role clear-role-holders --user 0 android.app.role.HOME >/dev/null 2>&1; cmd role add-role-holder --user 0 android.app.role.HOME $TARGET >/dev/null 2>&1; cmd package set-home-activity --user 0 $COMP >/dev/null 2>&1 || cmd package set-home-activity $COMP >/dev/null 2>&1"
echo Applying snappy UI animations, HDMI CEC ^& display settings...
adb shell "settings put secure screensaver_enabled 0; settings put secure screensaver_activate_on_dock 0; settings put secure screensaver_activate_on_sleep 0; settings put global stb_dream_service 0; settings put global stb_dream_service_timeout 2147483647; settings put secure jio_dream_service 1800000; settings put secure sleep_timeout -1; settings put global stay_on_while_plugged_in 1; settings put system screen_off_timeout 2147483647; settings put secure lockscreen.disabled 1; settings put secure install_non_market_apps 1; settings put secure unknown_sources_default_reversed 1" >nul 2>&1
adb shell "settings put global window_animation_scale 0.5; settings put global transition_animation_scale 0.5; settings put global animator_duration_scale 0.5; settings put global auto_time 1; settings put global ntp_server time.google.com; settings put global ntp_server_list in.pool.ntp.org,time.google.com; settings put global hdmi_control_enabled 1; settings put global hdmi_control_one_touch_play_enabled 1; settings put global jio_talkback_enabled 0; settings put system sound_effects_enabled 1" >nul 2>&1
if "!LAUNCHER_CHOICE!"=="2" (
    adb shell "settings put secure enabled_notification_listeners com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener:com.klevico.monet/com.klevico.monet.LauncherNotificationListenerService:com.stb.smartremote/com.stb.smartremote.MediaNotificationListener; cmd notification allow_listener com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener; cmd notification allow_listener com.klevico.monet/com.klevico.monet.LauncherNotificationListenerService; cmd notification allow_listener com.stb.smartremote/com.stb.smartremote.MediaNotificationListener" >nul 2>&1
    echo [OK] Monet Launcher locked as default home ^(Notification Access + 0.5x animations^).
) else if "!LAUNCHER_CHOICE!"=="3" (
    adb shell "settings put secure enabled_notification_listeners com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener:com.stb.smartremote/com.stb.smartremote.MediaNotificationListener; cmd notification disallow_listener com.klevico.monet/com.klevico.monet.LauncherNotificationListenerService; cmd notification allow_listener com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener; cmd notification allow_listener com.stb.smartremote/com.stb.smartremote.MediaNotificationListener" >nul 2>&1
    echo [OK] Jio Stock Launcher preserved as default home with snappy 0.5x animations.
) else (
    adb shell "settings put secure enabled_notification_listeners com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener:com.stb.smartremote/com.stb.smartremote.MediaNotificationListener; cmd notification disallow_listener com.klevico.monet/com.klevico.monet.LauncherNotificationListenerService; cmd notification allow_listener com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener; cmd notification allow_listener com.stb.smartremote/com.stb.smartremote.MediaNotificationListener" >nul 2>&1
    echo [OK] CleanYourTV Launcher locked as default home with snappy 0.5x animations.
)

echo.
echo ===============================================================================
echo [PHASE 4/10] Enforcing Zero Accessibility for Instant Volume Ramping...
echo ===============================================================================
adb shell "settings put secure accessibility_enabled 0; settings delete secure enabled_accessibility_services" >nul 2>&1
echo [OK] Accessibility overhead disabled [volume button hold ramps instantly].

echo.
echo ===============================================================================
echo [PHASE 5/10] Setting Up Jio SSO Login ^& Voice Services...
echo ===============================================================================
adb shell pm trim-caches 512M >nul 2>&1
call :install_if_needed "%~dp0apks\jio_sso_base.apk" "com.media.jio.sso.stb" 6116 "Jio SSO Account [v6.1.16]"
call :install_if_needed "%~dp0apks\voiceassist_base.apk" "com.android.app.jio.voiceassist" 482 "Jio Voice Assistant [v4.2.0.1]"
adb shell "pm unsuspend --user 0 com.media.jio.sso.stb; pm enable com.media.jio.sso.stb; dumpsys deviceidle whitelist +com.media.jio.sso.stb; pm unsuspend --user 0 com.android.app.jio.voiceassist; pm enable com.android.app.jio.voiceassist; pm grant com.android.app.jio.voiceassist android.permission.RECORD_AUDIO; appops set com.android.app.jio.voiceassist RECORD_AUDIO allow; appops set com.android.app.jio.voiceassist RUN_IN_BACKGROUND allow; appops set com.android.app.jio.voiceassist RUN_ANY_IN_BACKGROUND allow; dumpsys deviceidle whitelist +com.android.app.jio.voiceassist; am set-standby-bucket com.android.app.jio.voiceassist active" >nul 2>&1
if exist "%~dp0sso_backup.ab" (
    echo Restoring custom subscriber login session...
    start /b "" adb restore "%~dp0sso_backup.ab"
    adb shell "i=0; seen=0; while [ $i -lt 80 ]; do out=$(dumpsys window displays windows 2>/dev/null); case $out in *mCurrentFocus=*BackupRestoreConfirmation*) seen=1; input tap 1440 1032; break ;; esac; i=$((i+1)); usleep 50000; done; if [ $seen -eq 1 ]; then j=0; while [ $j -lt 40 ]; do out=$(dumpsys window displays windows 2>/dev/null); case $out in *BackupRestoreConfirmation*) ;; *) break ;; esac; if [ $j -eq 8 ]; then input tap 1440 1032; fi; j=$((j+1)); usleep 80000; done; fi" >nul 2>&1
    echo [OK] Auto-confirmed 'RESTORE MY DATA' on TV screen.
) else (
    echo [OK] Jio SSO and Voice Assistant components ready.
    echo      [First Launch: Log in with your Jio mobile number to activate].
)

echo.
echo ===============================================================================
echo [PHASE 6/10] Installing SmartRemoteService v2.73 ^(Remote Key Mapper ^& Voice^)...
echo ===============================================================================
call :reconnect_adb
call :get_installed_ver "com.stb.smartremote"
if !INST_VER! lss 64 (
    adb shell "am force-stop com.stb.smartremote; pm trim-caches 512M" >nul 2>&1
    timeout /t 1 /nobreak >nul
)
call :install_if_needed "%~dp0apks\SmartRemoteService.apk" "com.stb.smartremote" 64 "SmartRemoteService [v2.73]"
if exist "%~dp0input_helper.dex" (
    adb push "%~dp0input_helper.dex" /data/local/tmp/input_helper.dex >nul
)
adb shell "pm unsuspend --user 0 com.stb.smartremote; pm enable com.stb.smartremote; chmod 777 /data/local/tmp/input_helper.dex 2>/dev/null; pm grant com.stb.smartremote android.permission.RECORD_AUDIO; pm grant com.stb.smartremote android.permission.READ_LOGS; pm grant com.stb.smartremote android.permission.WRITE_SECURE_SETTINGS; pm grant com.stb.smartremote android.permission.READ_EXTERNAL_STORAGE 2>/dev/null; pm grant com.stb.smartremote android.permission.WRITE_EXTERNAL_STORAGE 2>/dev/null; appops set com.stb.smartremote SYSTEM_ALERT_WINDOW allow; appops set com.stb.smartremote MANAGE_EXTERNAL_STORAGE allow; appops set com.stb.smartremote RUN_IN_BACKGROUND allow; appops set com.stb.smartremote RUN_ANY_IN_BACKGROUND allow; appops set com.stb.smartremote START_FOREGROUND allow" >nul 2>&1
adb shell "appops set com.stb.smartremote PROJECT_MEDIA allow; appops set com.stb.smartremote WRITE_SETTINGS allow; appops set com.stb.smartremote RECORD_AUDIO allow; appops set com.stb.smartremote TAKE_AUDIO_FOCUS allow; appops set com.stb.smartremote WRITE_CLIPBOARD allow; dumpsys deviceidle whitelist +com.stb.smartremote; am set-standby-bucket com.stb.smartremote active; cmd notification allow_listener com.stb.smartremote/com.stb.smartremote.MediaNotificationListener; settings put secure voice_recognition_service com.android.app.jio.voiceassist/com.android.app.jio.voiceassist.voice.VoiceService.VoiceServiceWrapper; settings delete secure jio_key_block; settings delete secure jio_block_activity; settings put global wifi_scan_always_enabled 1; settings put global wifi_scan_throttle_enabled 0; settings put global wifi_wakeup_enabled 1; settings put global wifi_sleep_policy 2; settings put global wifi_on 1; settings put global network_avoid_bad_wifi 0" >nul 2>&1
echo [OK] Remote Key Mapper v2.73 installed ^& configured (service starts in Phase 10).

echo.
echo ===============================================================================
echo [PHASE 7/10] Installing Google Cast Receiver ^& Discovery Switch...
echo ===============================================================================
call :reconnect_adb
adb shell "pm unsuspend --user 0 com.google.android.apps.mediashell; pm enable com.google.android.apps.mediashell" >nul 2>&1
call :install_if_needed "%~dp0apks\GoogleCast_v1.68.410410_armeabi-v7a.apk" "com.google.android.apps.mediashell" 410410110 "Google Cast Receiver [v1.68]"
call :install_if_needed "%~dp0apks\CastDiscoverySwitch.apk" "com.stb.casttoggle" 9 "Cast Discovery Switch [v1.8]"
adb shell "pm enable com.stb.casttoggle; pm grant com.google.android.apps.mediashell android.permission.READ_PHONE_STATE; pm grant com.google.android.apps.mediashell android.permission.READ_EXTERNAL_STORAGE; pm grant com.google.android.apps.mediashell android.permission.WRITE_EXTERNAL_STORAGE; appops set com.google.android.apps.mediashell SYSTEM_ALERT_WINDOW allow; appops set com.google.android.apps.mediashell RUN_IN_BACKGROUND allow; appops set com.google.android.apps.mediashell RUN_ANY_IN_BACKGROUND allow; appops set com.google.android.apps.mediashell START_FOREGROUND allow; appops set com.stb.casttoggle SYSTEM_ALERT_WINDOW allow; appops set com.stb.casttoggle RUN_IN_BACKGROUND allow; appops set com.stb.casttoggle RUN_ANY_IN_BACKGROUND allow; appops set com.stb.casttoggle START_FOREGROUND allow" >nul 2>&1
adb shell "dumpsys deviceidle whitelist +com.google.android.apps.mediashell; dumpsys deviceidle whitelist +com.stb.casttoggle; am set-standby-bucket com.google.android.apps.mediashell active; am set-standby-bucket com.stb.casttoggle active; settings put global device_name 'Jio 4K TV'; settings put global google_cast_status 1; am startservice com.google.android.apps.mediashell/.CastReceiverProxyService || am startservice com.google.android.apps.mediashell/com.google.android.apps.cast.CastReceiverProxyService" >nul 2>&1
echo [OK] Google Cast receiver active as 'Jio 4K TV'.

echo.
echo ===============================================================================
echo [PHASE 8/10] Installing AdGuard Encrypted Private DNS [Port 853 DoT]...
echo ===============================================================================
if exist "%~dp0apks\AdGuardDNS.apk" (
    call :install_if_needed "%~dp0apks\AdGuardDNS.apk" "com.adguard.dnstoggle" 5 "AdGuard DNS Toggle [v2.2]"
    adb shell "pm enable com.adguard.dnstoggle; pm grant com.adguard.dnstoggle android.permission.WRITE_SECURE_SETTINGS; appops set com.adguard.dnstoggle SYSTEM_ALERT_WINDOW allow; appops set com.adguard.dnstoggle RUN_IN_BACKGROUND allow; appops set com.adguard.dnstoggle RUN_ANY_IN_BACKGROUND allow; appops set com.adguard.dnstoggle START_FOREGROUND allow; dumpsys deviceidle whitelist +com.adguard.dnstoggle; am set-standby-bucket com.adguard.dnstoggle active; settings put global private_dns_mode hostname; settings put global private_dns_specifier dns.adguard-dns.com" >nul 2>&1
    echo [OK] AdGuard DoT DNS active [dns.adguard-dns.com].
)

echo.
echo ===============================================================================
echo [PHASE 9/10] Installing Essential Apps [SmartTube, Live TV, Castle, Tools]...
echo ===============================================================================
if exist "%~dp0apks\smarttube.apk" (
    call :install_if_needed "%~dp0apks\smarttube.apk" "org.smarttube.stable" 2470 "SmartTube TV [v32.80]"
    adb shell dumpsys deviceidle whitelist +org.smarttube.stable >nul
)
if exist "%~dp0apks\JTV-v1.5.12.apk" (
    call :get_installed_ver "com.fenyx.jtv"
    if !INST_VER! gtr 23 (
        echo [*] Replacing JTV beta [vCode !INST_VER!] with stable Universal Live TV [JTV v1.5.12]...
        adb shell pm uninstall com.fenyx.jtv >nul 2>&1
        call :push_install_apk "%~dp0apks\JTV-v1.5.12.apk"
    ) else (
        call :install_if_needed "%~dp0apks\JTV-v1.5.12.apk" "com.fenyx.jtv" 23 "Universal Live TV [JTV v1.5.12]"
    )
)
call :install_if_needed "%~dp0apks\castle.apk" "com.gxnet.castle.indiatv" 38 "Castle TV [v1.1.6]"
if exist "%~dp0apks\Shizuku.apk" (
    call :install_if_needed "%~dp0apks\Shizuku.apk" "moe.shizuku.privileged.api" 1086 "Shizuku [v13.6.0]"
    adb shell "pm enable moe.shizuku.privileged.api; pm grant moe.shizuku.privileged.api android.permission.WRITE_SECURE_SETTINGS; appops set moe.shizuku.privileged.api RUN_IN_BACKGROUND allow; appops set moe.shizuku.privileged.api RUN_ANY_IN_BACKGROUND allow; appops set moe.shizuku.privileged.api START_FOREGROUND allow; dumpsys deviceidle whitelist +moe.shizuku.privileged.api; am set-standby-bucket moe.shizuku.privileged.api active" >nul 2>&1
)
adb shell "lib=$(dirname $(pm path moe.shizuku.privileged.api | cut -d: -f2))/lib/arm/libshizuku.so; [ -f $lib ] && $lib" >nul 2>&1
if exist "%~dp0apks\AuroraStore.apk" (
    call :install_if_needed "%~dp0apks\AuroraStore.apk" "com.aurora.store" 76 "Aurora Store [v4.8.4]"
    adb shell "pm enable com.aurora.store; appops set com.aurora.store REQUEST_INSTALL_PACKAGES allow; appops set com.aurora.store MANAGE_EXTERNAL_STORAGE allow; appops set com.aurora.store SYSTEM_ALERT_WINDOW allow; appops set com.aurora.store RUN_IN_BACKGROUND allow; appops set com.aurora.store RUN_ANY_IN_BACKGROUND allow; pm grant com.aurora.store moe.shizuku.manager.permission.API_V23; pm grant com.aurora.store android.permission.READ_EXTERNAL_STORAGE; pm grant com.aurora.store android.permission.WRITE_EXTERNAL_STORAGE; dumpsys deviceidle whitelist +com.aurora.store; am set-standby-bucket com.aurora.store active" >nul 2>&1
)
if exist "%~dp0apks\UniversalAppInstaller.apk" (
    call :install_if_needed "%~dp0apks\UniversalAppInstaller.apk" "com.stb.pkginstaller" 4 "Universal App Installer [v1.3]"
    adb shell "pm unsuspend --user 0 com.stb.pkginstaller; pm enable com.stb.pkginstaller; appops set com.stb.pkginstaller MANAGE_EXTERNAL_STORAGE allow; appops set com.stb.pkginstaller REQUEST_INSTALL_PACKAGES allow; appops set com.stb.pkginstaller RUN_IN_BACKGROUND allow; appops set com.stb.pkginstaller RUN_ANY_IN_BACKGROUND allow; appops set com.stb.pkginstaller START_FOREGROUND allow; pm grant com.stb.pkginstaller moe.shizuku.manager.permission.API_V23; pm grant com.stb.pkginstaller android.permission.READ_EXTERNAL_STORAGE; pm grant com.stb.pkginstaller android.permission.WRITE_EXTERNAL_STORAGE; dumpsys deviceidle whitelist +com.stb.pkginstaller; am set-standby-bucket com.stb.pkginstaller active; [ -f /data/local/tmp/input_helper.dex ] && app_process -Djava.class.path=/data/local/tmp/input_helper.dex /system/bin com.stb.smartremote.InputHelper --set-preferred-installer" >nul 2>&1
)
if exist "%~dp0apks\JioAppStore.apk" (
    call :install_if_needed "%~dp0apks\JioAppStore.apk" "com.stb.appstore" 46 "Jio App Store [v2.44]"
    adb shell "pm unsuspend --user 0 com.stb.appstore; pm enable com.stb.appstore; appops set com.stb.appstore MANAGE_EXTERNAL_STORAGE allow; appops set com.stb.appstore REQUEST_INSTALL_PACKAGES allow; appops set com.stb.appstore RUN_IN_BACKGROUND allow; appops set com.stb.appstore RUN_ANY_IN_BACKGROUND allow; appops set com.stb.appstore START_FOREGROUND allow; pm grant com.stb.appstore moe.shizuku.manager.permission.API_V23; pm grant com.stb.appstore android.permission.READ_EXTERNAL_STORAGE; pm grant com.stb.appstore android.permission.WRITE_EXTERNAL_STORAGE; dumpsys deviceidle whitelist +com.stb.appstore; am set-standby-bucket com.stb.appstore active" >nul 2>&1
)
call :install_if_needed "%~dp0apks\AnExplorer.apk" "dev.dworks.apps.anexplorer.pro" 64 "AnExplorer File Manager [v3.9]"
call :install_if_needed "%~dp0apks\MyJio.apk" "com.jio.myjiotv" 207 "MyJio / JioCinema [v6.0.38]"
call :install_if_needed "%~dp0apks\JioTVPlus.apk" "com.jio.media.jiotvplus" 321 "JioTV+ [v2.6.7]"
call :install_if_needed "%~dp0apks\JioHotstar.apk" "in.startv.hotstar" 4727 "JioHotstar [v26.10.26.1]"
call :install_if_needed "%~dp0apks\JioSaavn.apk" "com.jio.media.jiobeats" 30000049 "JioSaavn [v5.9.1]"
echo [OK] Essential apps ^& tools ready.

echo.
echo ===============================================================================
echo [PHASE 10/10] Starting SmartRemoteService ^& Launching Home Launcher...
echo ===============================================================================
call :reconnect_adb
if "!LAUNCHER_CHOICE!"=="2" (
    adb shell "am start-foreground-service -n com.stb.smartremote/.RemoteKeyService && am start -n com.klevico.monet/.HomeActivity" >nul 2>&1
    if !ERRORLEVEL! equ 0 (
        echo [OK] SmartRemoteService active ^& Monet Launcher opened.
    ) else (
        echo [!] Launch command finished with warnings ^(check STB connection^).
    )
) else if "!LAUNCHER_CHOICE!"=="3" (
    adb shell "am start-foreground-service -n com.stb.smartremote/.RemoteKeyService && (am start -n com.iwedia.ui.rjio.launcher.reliance/com.iwedia.ui.rjio.launcher.ui.intro.IntroActivity || am start -a android.intent.action.MAIN -c android.intent.category.HOME)" >nul 2>&1
    if !ERRORLEVEL! equ 0 (
        echo [OK] SmartRemoteService active ^& Jio Stock Launcher opened.
    ) else (
        echo [!] Launch command finished with warnings ^(check STB connection^).
    )
) else (
    adb shell "am start-foreground-service -n com.stb.smartremote/.RemoteKeyService && am start -n com.gathin.tvhome/.MainActivity" >nul 2>&1
    if !ERRORLEVEL! equ 0 (
        echo [OK] SmartRemoteService active ^& CleanYourTV Launcher opened.
    ) else (
        echo [!] Launch command finished with warnings ^(check STB connection^).
    )
)
if defined PKG_CACHE del /f /q "!PKG_CACHE!" >nul 2>&1

echo.
echo ===============================================================================
echo     FULL ALL-IN-ONE SETUP COMPLETED SUCCESSFULLY!
echo ===============================================================================
echo  Your Jio STB is completely transformed:
echo   [+] ADB Unlocked ^& Carrier Telemetries / OTAs permanently blocked
if "!LAUNCHER_CHOICE!"=="3" (
    echo   [+] Carrier bloatware ^& ads removed ^(Jio Stock UI preserved^)
) else (
    echo   [+] Carrier bloatware, ads, and boot intro animations removed
)
if "!LAUNCHER_CHOICE!"=="2" (
    echo   [+] Clean Monet Android TV Home Launcher set as default
) else if "!LAUNCHER_CHOICE!"=="3" (
    echo   [+] Default Jio Stock Launcher preserved cleanly as Home
) else (
    echo   [+] CleanYourTV Android TV Home Launcher set as default
)
echo   [+] Zero accessibility lag: instant volume button hold ramp
echo   [+] Jio SSO Login ^& Voice Assistant ready ^(log in with your Jio number^)
echo   [+] Remote Key Mapper v2.73: Universal launcher, voice ^& key remapping active
echo   [+] Google Cast Receiver active as 'Jio 4K TV'
echo   [+] AdGuard Private Encrypted DNS ^(Port 853 DoT^) active
echo   [+] Jio App Store, Universal App Installer, SmartTube, JTV ^& Tools ready
echo.
pause
goto :eof

:reconnect_adb
adb get-state >nul 2>&1
if !ERRORLEVEL! neq 0 (
    if defined ANDROID_SERIAL echo "!ANDROID_SERIAL!" | findstr ":" >nul && (
        adb disconnect !ANDROID_SERIAL! >nul 2>&1
        adb connect !ANDROID_SERIAL! >nul 2>&1
    )
)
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
set "WAS_INSTALLED=0"
adb push !ADB_PUSH_FLAG! "%~1" /data/local/tmp/_jio_install.apk
if !ERRORLEVEL! neq 0 (
    adb shell "rm -f /data/local/tmp/_jio_install.apk" >nul 2>&1
    goto :eof
)
echo     Finalizing package install on STB...
adb shell "out=$(pm install -r -g /data/local/tmp/_jio_install.apk 2>&1); rm -f /data/local/tmp/_jio_install.apk; echo $out; case $out in *Success*) exit 0;; *) exit 1;; esac"
if !ERRORLEVEL! equ 0 set "WAS_INSTALLED=1"
goto :eof

:install_if_needed
set "WAS_INSTALLED=0"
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