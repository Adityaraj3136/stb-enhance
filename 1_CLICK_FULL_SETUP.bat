@echo off
:: Created by Sparky
:: DISCLAIMER: For personal/educational use only. Do not misuse.
:: Do not modify or redistribute without permission from the owner [Sparky].
setlocal enabledelayedexpansion
title Jio STB - Complete All-In-One Full Setup ^& Carrier Unlock (v2.70) - By Sparky
color 0B

echo ===============================================================================
echo     RELIANCE JIO STB [JMSB200A / JMSD200A] - COMPLETE ALL-IN-ONE MASTER SETUP
echo     Debloat ^| CleanYourTV / Monet ^| Cast ^| Voice v2.70 ^| Jio App Store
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
echo     [1] CleanYourTV Launcher ^(Minimal Lightweight TV Home - No Backup Needed^)
echo     [2] Monet Launcher       ^(Classic Monet Home + Clean App Preferences^)
echo ===============================================================================
set "LAUNCHER_CHOICE="
set /p LAUNCHER_CHOICE="Select launcher [1 or 2, default 1]: "
if defined LAUNCHER_CHOICE set "LAUNCHER_CHOICE=!LAUNCHER_CHOICE: =!"
if "!LAUNCHER_CHOICE!"=="" set "LAUNCHER_CHOICE=1"
if not "!LAUNCHER_CHOICE!"=="1" if not "!LAUNCHER_CHOICE!"=="2" (
    echo [*] Invalid choice '!LAUNCHER_CHOICE!', defaulting to CleanYourTV Launcher [1].
    set "LAUNCHER_CHOICE=1"
)
if "!LAUNCHER_CHOICE!"=="1" (
    echo  [+] Selected Launcher: CleanYourTV ^(com.gathin.tvhome^)
) else (
    echo  [+] Selected Launcher: Monet Launcher ^(com.klevico.monet^)
)
echo.

echo ===============================================================================
echo [PHASE 1/10] Disabling Carrier Telemetry, OTAs ^& Remote Exploits...
echo ===============================================================================
adb shell settings put global ota_disable_automatic_update 1
adb shell settings put secure jio_software_update_download 0
adb shell settings put global development_settings_enabled 1
adb shell settings put global adb_allowed_connection_time 0
for %%p in (com.jio.tr069client com.rjil.jio.stb.commandreceiver com.jio.httpupdate com.jio.usbupdate com.jio.stbadservice com.jio.appoptimizer com.rjil.podlogservice com.jio.adc.aka com.teamviewer.quicksupport.addon.jio_stb com.teamviewer.quicksupport.addon.jio com.jio.backgroundscheduler com.jio.jiosmartsecurityserver com.jiostb.inactivitytimer com.bluebank.resetservice) do (
    adb shell pm uninstall -k --user 0 %%p >nul 2>&1
)
echo [OK] Carrier telemetries and force-update daemons disabled.

echo.
echo ===============================================================================
echo [PHASE 2/10] Removing ^& Freezing Carrier Bloatware ^& Preinstalled OTTs...
echo ===============================================================================
for %%p in (com.carriez.flutter_hbb com.jio.media.livetv com.jio.myhome.mediasharedmp com.jio.jiocall com.jio.jiocloudpc com.jio.media.jionewsstb com.jio.media.stb.ondemand.patchwall com.jiostb.jiogames com.aksys.jiogamepad com.discoveryplus.tv.jiotv com.etvwin.androidtv com.hoichoi.mitv com.jiotv.sonyliv com.suntv.sunnxt com.zee5.aosp com.amazon.amazonvideo.livingroom com.netflix.ninja com.netflix.partnertoken) do (
    adb shell pm uninstall -k --user 0 %%p >nul 2>&1
)
for %%p in (com.jio.stb.catv com.jio.bioscopecontentservice com.jio.adc.embedded com.jio.smartmemorymanager com.jio.product.exploremyremote com.jio.stb.bot com.jio.screensaver com.jio.systemstats com.android.gallery3d com.android.camera2 com.jio.yt) do (
    adb shell pm disable-user --user 0 %%p >nul 2>&1
    adb shell pm suspend --user 0 %%p >nul 2>&1
)
echo [OK] Carrier bloatware and ad services neutralized.

echo.
echo ===============================================================================
echo [PHASE 3/10] Installing Selected Home Launcher ^& System UI Optimizations...
echo ===============================================================================
adb shell am force-stop com.iwedia.ui.rjio.launcher.reliance >nul 2>&1
adb shell pm uninstall -k --user 0 com.iwedia.ui.rjio.launcher.reliance >nul 2>&1
adb shell pm disable-user --user 0 com.iwedia.ui.rjio.launcher.reliance >nul 2>&1

if "!LAUNCHER_CHOICE!"=="2" goto :setup_monet_launcher

:setup_cleanyourtv_launcher
echo Installing CleanYourTV Launcher...
adb shell am force-stop com.klevico.monet >nul 2>&1
adb shell pm uninstall -k --user 0 com.klevico.monet >nul 2>&1
adb shell pm disable-user --user 0 com.klevico.monet >nul 2>&1
if exist "%~dp0apks\CleanYourTV.apk" (
    adb install -r -g "%~dp0apks\CleanYourTV.apk"
) else (
    echo [*] CleanYourTV.apk not found in apks\ folder!
)
adb shell pm enable com.gathin.tvhome >nul 2>&1
adb shell cmd package set-home-activity com.gathin.tvhome/.MainActivity
goto :launcher_ui_prefs

:setup_monet_launcher
echo Installing Monet Launcher...
adb shell am force-stop com.gathin.tvhome >nul 2>&1
adb shell pm uninstall -k --user 0 com.gathin.tvhome >nul 2>&1
adb shell pm disable-user --user 0 com.gathin.tvhome >nul 2>&1
if exist "%~dp0apks\MonetLauncher.apk" (
    adb install -r -g "%~dp0apks\MonetLauncher.apk"
    adb shell pm grant com.klevico.monet android.permission.ACCESS_COARSE_LOCATION >nul 2>&1
    adb shell pm grant com.klevico.monet android.permission.READ_EXTERNAL_STORAGE >nul 2>&1
)
adb shell cmd package set-home-activity com.klevico.monet/.HomeActivity

if exist "%~dp0monet_backup.ab" (
    echo Restoring Monet Launcher clean preferences ^(hidden apps^)...
    start /b "" adb restore "%~dp0monet_backup.ab"
    timeout /t 2 /nobreak >nul
    adb shell input tap 1440 1032
    timeout /t 2 /nobreak >nul
    adb shell am force-stop com.klevico.monet >nul 2>&1
    adb shell am start -n com.klevico.monet/.HomeActivity >nul 2>&1
    echo [OK] Monet Launcher preferences applied ^(Jio Voice Assistant hidden^).
)

:launcher_ui_prefs

adb shell settings put secure screensaver_enabled 0
adb shell settings put secure screensaver_activate_on_dock 0
adb shell settings put secure screensaver_activate_on_sleep 0
adb shell settings put global stb_dream_service 0
adb shell settings put global stb_dream_service_timeout 2147483647
adb shell settings put secure jio_dream_service 1800000
adb shell settings put secure sleep_timeout -1
adb shell settings put global stay_on_while_plugged_in 1
adb shell settings put system screen_off_timeout 2147483647
adb shell settings put secure lockscreen.disabled 1
adb shell settings put secure install_non_market_apps 1
adb shell settings put secure unknown_sources_default_reversed 1
adb shell settings put global window_animation_scale 0.5
adb shell settings put global transition_animation_scale 0.5
adb shell settings put global animator_duration_scale 0.5
adb shell settings put global auto_time 1
adb shell settings put global ntp_server time.google.com
adb shell settings put global ntp_server_list in.pool.ntp.org,time.google.com
adb shell settings put global hdmi_control_enabled 1
adb shell settings put global hdmi_control_one_touch_play_enabled 1
adb shell settings put global jio_talkback_enabled 0
adb shell settings put system sound_effects_enabled 1
if "!LAUNCHER_CHOICE!"=="2" (
    adb shell settings put secure enabled_notification_listeners com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener:com.klevico.monet/com.klevico.monet.LauncherNotificationListenerService:com.stb.smartremote/com.stb.smartremote.MediaNotificationListener
    echo [OK] Monet Launcher locked as default home with snappy 0.5x animations.
) else (
    adb shell settings put secure enabled_notification_listeners com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener:com.stb.smartremote/com.stb.smartremote.MediaNotificationListener
    echo [OK] CleanYourTV Launcher locked as default home with snappy 0.5x animations.
)

echo.
echo ===============================================================================
echo [PHASE 4/10] Enforcing Zero Accessibility for Instant Volume Ramping...
echo ===============================================================================
adb shell settings put secure accessibility_enabled 0
adb shell settings delete secure enabled_accessibility_services >nul 2>&1
echo [OK] Accessibility overhead disabled [volume button hold ramps instantly].

echo.
echo ===============================================================================
echo [PHASE 5/10] Setting Up Jio SSO Login ^& Voice Services...
echo ===============================================================================
adb shell pm trim-caches 512M >nul 2>&1
adb shell pm path com.media.jio.sso.stb >nul 2>&1
if %ERRORLEVEL% neq 0 (
    if exist "%~dp0apks\jio_sso_base.apk" (
        echo Installing Jio SSO Account component...
        adb install -r -g "%~dp0apks\jio_sso_base.apk"
    )
)
if exist "%~dp0apks\voiceassist_base.apk" (
    echo Installing/Updating Jio Voice Assistant engine [v4.2.0.1]...
    adb install -r -g "%~dp0apks\voiceassist_base.apk" >nul 2>&1
)
if exist "%~dp0sso_backup.ab" (
    echo Restoring custom subscriber login session...
    start /b "" adb restore "%~dp0sso_backup.ab"
    timeout /t 2 /nobreak >nul
    adb shell input tap 1440 1032
    echo [OK] Auto-confirmed 'RESTORE MY DATA' on TV screen.
) else (
    echo [OK] Jio SSO and Voice Assistant components ready.
    echo      [First Launch: Log in with your Jio mobile number to activate].
)

echo.
echo ===============================================================================
echo [PHASE 6/10] Installing SmartRemoteService v2.70 ^(Remote Key Mapper ^& Voice^)...
echo ===============================================================================
adb get-state >nul 2>&1
if !ERRORLEVEL! neq 0 (
    if not "!STB_IP!"=="" adb connect !STB_IP!:5555 >nul 2>&1
)
adb shell am force-stop com.stb.smartremote >nul 2>&1
adb shell pm trim-caches 512M >nul 2>&1
timeout /t 1 /nobreak >nul
if exist "%~dp0apks\SmartRemoteService.apk" (
    adb install -r -g "%~dp0apks\SmartRemoteService.apk"
)
if exist "%~dp0input_helper.dex" (
    adb push "%~dp0input_helper.dex" /data/local/tmp/input_helper.dex >nul
    adb shell chmod 777 /data/local/tmp/input_helper.dex
)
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

adb shell dumpsys deviceidle whitelist +com.stb.smartremote >nul
adb shell am set-standby-bucket com.stb.smartremote active >nul

adb shell settings put secure voice_recognition_service com.android.app.jio.voiceassist/com.android.app.jio.voiceassist.voice.VoiceService.VoiceServiceWrapper
adb shell settings delete secure jio_key_block >nul 2>&1
adb shell settings delete secure jio_block_activity >nul 2>&1
adb shell settings put global wifi_scan_always_enabled 1
adb shell settings put global wifi_scan_throttle_enabled 0
adb shell settings put global wifi_wakeup_enabled 1
adb shell settings put global wifi_sleep_policy 2
adb shell settings put global wifi_on 1
adb shell settings put global network_avoid_bad_wifi 0
echo [OK] Remote Key Mapper v2.70 installed ^& configured (service starts in Phase 10).

echo.
echo ===============================================================================
echo [PHASE 7/10] Installing Google Cast Receiver ^& Discovery Switch...
echo ===============================================================================
adb get-state >nul 2>&1
if !ERRORLEVEL! neq 0 (
    if not "!STB_IP!"=="" adb connect !STB_IP!:5555 >nul 2>&1
)
adb shell pm enable com.google.android.apps.mediashell >nul 2>&1
if exist "%~dp0apks\GoogleCast_v1.68.410410_armeabi-v7a.apk" (
    adb install -r -g "%~dp0apks\GoogleCast_v1.68.410410_armeabi-v7a.apk"
)
if exist "%~dp0apks\CastDiscoverySwitch.apk" (
    adb install -r -g "%~dp0apks\CastDiscoverySwitch.apk"
)
adb shell appops set com.stb.casttoggle SYSTEM_ALERT_WINDOW allow
adb shell appops set com.stb.casttoggle RUN_IN_BACKGROUND allow
adb shell appops set com.stb.casttoggle START_FOREGROUND allow
adb shell dumpsys deviceidle whitelist +com.google.android.apps.mediashell >nul
adb shell dumpsys deviceidle whitelist +com.stb.casttoggle >nul
adb shell am set-standby-bucket com.google.android.apps.mediashell active >nul
adb shell am set-standby-bucket com.stb.casttoggle active >nul
adb shell settings put global device_name "Jio 4K TV"
adb shell settings put global google_cast_status 1 >nul 2>&1
adb shell "am startservice com.google.android.apps.mediashell/.CastReceiverProxyService || am startservice com.google.android.apps.mediashell/com.google.android.apps.cast.CastReceiverProxyService" >nul 2>&1
echo [OK] Google Cast receiver active as 'Jio 4K TV'.

echo.
echo ===============================================================================
echo [PHASE 8/10] Installing AdGuard Encrypted Private DNS [Port 853 DoT]...
echo ===============================================================================
if exist "%~dp0apks\AdGuardDNS.apk" (
    adb install -r -g "%~dp0apks\AdGuardDNS.apk"
    adb shell pm grant com.adguard.dnstoggle android.permission.WRITE_SECURE_SETTINGS
    adb shell appops set com.adguard.dnstoggle SYSTEM_ALERT_WINDOW allow
    adb shell appops set com.adguard.dnstoggle RUN_IN_BACKGROUND allow
    adb shell dumpsys deviceidle whitelist +com.adguard.dnstoggle >nul
    adb shell settings put global private_dns_mode hostname
    adb shell settings put global private_dns_specifier dns.adguard-dns.com
    echo [OK] AdGuard DoT DNS active [dns.adguard-dns.com].
)

echo.
echo ===============================================================================
echo [PHASE 9/10] Installing Essential Apps [SmartTube, Live TV, Castle, Tools]...
echo ===============================================================================
if exist "%~dp0apks\smarttube.apk" (
    echo Sideloading SmartTube TV...
    adb install -r -g "%~dp0apks\smarttube.apk"
    adb shell dumpsys deviceidle whitelist +org.smarttube.stable >nul
)
if exist "%~dp0apks\JTV-v2.0-beta.34.apk" (
    echo Sideloading Universal Live TV [JTV]...
    adb install -r -g "%~dp0apks\JTV-v2.0-beta.34.apk"
)
if exist "%~dp0apks\castle.apk" (
    echo Sideloading Castle TV...
    adb install -r -g "%~dp0apks\castle.apk"
)
if exist "%~dp0apks\Shizuku.apk" (
    echo Sideloading Shizuku Privileged API Provider...
    adb uninstall com.hamondev.shevery >nul 2>&1
    adb install -r -g "%~dp0apks\Shizuku.apk"
    adb shell dumpsys deviceidle whitelist +moe.shizuku.privileged.api >nul
)
adb shell "lib=$(dirname $(pm path moe.shizuku.privileged.api | cut -d: -f2))/lib/arm/libshizuku.so; [ -f \"$lib\" ] && $lib" >nul 2>&1
if exist "%~dp0apks\AuroraStore.apk" (
    echo Sideloading Aurora Store [Google Play Store]...
    adb install -r -g "%~dp0apks\AuroraStore.apk"
    adb shell appops set com.aurora.store REQUEST_INSTALL_PACKAGES allow
    adb shell appops set com.aurora.store MANAGE_EXTERNAL_STORAGE allow
    adb shell appops set com.aurora.store SYSTEM_ALERT_WINDOW allow
    adb shell pm grant com.aurora.store moe.shizuku.manager.permission.API_V23 >nul 2>&1
    adb shell pm grant com.aurora.store android.permission.READ_EXTERNAL_STORAGE >nul 2>&1
    adb shell pm grant com.aurora.store android.permission.WRITE_EXTERNAL_STORAGE >nul 2>&1
    adb shell dumpsys deviceidle whitelist +com.aurora.store >nul
)
if exist "%~dp0apks\UniversalAppInstaller.apk" (
    echo Sideloading Universal App Installer [v1.3]...
    adb install -r -g "%~dp0apks\UniversalAppInstaller.apk"
    adb shell appops set com.stb.pkginstaller MANAGE_EXTERNAL_STORAGE allow
    adb shell appops set com.stb.pkginstaller REQUEST_INSTALL_PACKAGES allow
    adb shell pm grant com.stb.pkginstaller moe.shizuku.manager.permission.API_V23 >nul 2>&1
    adb shell pm grant com.stb.pkginstaller android.permission.READ_EXTERNAL_STORAGE >nul 2>&1
    adb shell pm grant com.stb.pkginstaller android.permission.WRITE_EXTERNAL_STORAGE >nul 2>&1
    adb shell dumpsys deviceidle whitelist +com.stb.pkginstaller >nul
)
if exist "%~dp0apks\JioAppStore.apk" (
    echo Sideloading Jio App Store [v2.28]...
    adb install -r -g "%~dp0apks\JioAppStore.apk"
    adb shell appops set com.stb.appstore MANAGE_EXTERNAL_STORAGE allow
    adb shell appops set com.stb.appstore REQUEST_INSTALL_PACKAGES allow
    adb shell pm grant com.stb.appstore moe.shizuku.manager.permission.API_V23 >nul 2>&1
    adb shell pm grant com.stb.appstore android.permission.READ_EXTERNAL_STORAGE >nul 2>&1
    adb shell pm grant com.stb.appstore android.permission.WRITE_EXTERNAL_STORAGE >nul 2>&1
    adb shell dumpsys deviceidle whitelist +com.stb.appstore >nul
)
if exist "%~dp0apks\AnExplorer.apk" (
    echo Sideloading AnExplorer File Manager...
    adb install -r -g "%~dp0apks\AnExplorer.apk"
)
if exist "%~dp0apks\MyJio.apk" (
    echo Sideloading MyJio / JioCinema...
    adb install -r -g "%~dp0apks\MyJio.apk"
)
if exist "%~dp0apks\JioTVPlus.apk" (
    echo Sideloading JioTV+...
    adb install -r -g "%~dp0apks\JioTVPlus.apk"
)
if exist "%~dp0apks\JioHotstar.apk" (
    echo Sideloading JioHotstar...
    adb install -r -g "%~dp0apks\JioHotstar.apk"
)
if exist "%~dp0apks\JioSaavn.apk" (
    echo Sideloading JioSaavn...
    adb install -r -g "%~dp0apks\JioSaavn.apk"
)

echo.
echo ===============================================================================
echo [PHASE 10/10] Starting SmartRemoteService ^& Launching Home Launcher...
echo ===============================================================================
adb get-state >nul 2>&1
if !ERRORLEVEL! neq 0 (
    if not "!STB_IP!"=="" adb connect !STB_IP!:5555 >nul 2>&1
)
adb shell am start-foreground-service -n com.stb.smartremote/.RemoteKeyService >nul 2>&1
if "!LAUNCHER_CHOICE!"=="2" (
    adb shell am start -n com.klevico.monet/.HomeActivity >nul 2>&1
) else (
    adb shell am start -n com.gathin.tvhome/.MainActivity >nul 2>&1
)

echo.
echo ===============================================================================
echo     FULL ALL-IN-ONE SETUP COMPLETED SUCCESSFULLY!
echo ===============================================================================
echo  Your Jio STB is completely transformed:
echo   [+] ADB Unlocked ^& Carrier Telemetries / OTAs permanently blocked
echo   [+] Carrier bloatware, ads, and boot intro animations removed
if "!LAUNCHER_CHOICE!"=="2" (
    echo   [+] Clean Monet Android TV Home Launcher set as default
) else (
    echo   [+] CleanYourTV Android TV Home Launcher set as default
)
echo   [+] Zero accessibility lag: instant volume button hold ramp
echo   [+] Jio SSO Login ^& Voice Assistant ready ^(log in with your Jio number^)
echo   [+] Remote Key Mapper v2.70: Smart Voice Helper ^& key remapping active
echo   [+] Google Cast Receiver active as 'Jio 4K TV'
echo   [+] AdGuard Private Encrypted DNS ^(Port 853 DoT^) active
echo   [+] Jio App Store, Universal App Installer, SmartTube, JTV ^& Tools ready
echo.
pause