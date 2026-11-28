@echo off
setlocal enabledelayedexpansion
title Jio STB (JMSD200A) - Full Setup Recovery and Installer (v2.60)

set "ROOT_DIR=%~dp0.."

echo =====================================================================
echo    Reliance Jio STB (JMSD200A / JMSB200A) - Full Setup Installer
echo    Includes: Debloat, Monet Home, Google Cast, v2.60 BLE Voice Relay
echo =====================================================================
echo.

where adb >nul 2>nul
if %ERRORLEVEL% neq 0 (
    echo [ERROR] 'adb' command not found in your system PATH!
    pause
    exit /b 1
)

set /p STB_IP="Enter STB IP Address (leave blank if already connected via USB/Wi-Fi): "
if not "!STB_IP!"=="" (
    echo Connecting to !STB_IP!:5555...
    adb connect !STB_IP!:5555
)

echo.
adb devices
echo.

echo =====================================================================
echo [PHASE 1/8] Disabling Carrier Telemetry, OTAs and Remote Exploits...
echo =====================================================================
adb shell settings put global ota_disable_automatic_update 1
adb shell settings put secure jio_software_update_download 0
for %%p in (com.jio.tr069client com.rjil.jio.stb.commandreceiver com.jio.httpupdate com.jio.usbupdate com.jio.stbadservice com.jio.appoptimizer com.rjil.podlogservice com.jio.adc.aka com.teamviewer.quicksupport.addon.jio_stb com.teamviewer.quicksupport.addon.jio com.jio.backgroundscheduler com.jio.jiosmartsecurityserver com.jiostb.inactivitytimer com.bluebank.resetservice) do (
    adb shell pm uninstall -k --user 0 %%p >nul 2>&1
)

echo =====================================================================
echo [PHASE 2/8] Removing and Freezing Carrier Bloatware and Preinstalled OTTs...
echo =====================================================================
for %%p in (com.jio.media.livetv com.jio.myhome.mediasharedmp com.jio.jiocall com.jio.jiocloudpc com.jio.media.jionewsstb com.jio.media.stb.ondemand.patchwall com.jiostb.jiogames com.aksys.jiogamepad com.discoveryplus.tv.jiotv com.etvwin.androidtv com.hoichoi.mitv com.jiotv.sonyliv com.suntv.sunnxt com.zee5.aosp com.amazon.amazonvideo.livingroom com.netflix.ninja com.netflix.partnertoken) do (
    adb shell pm uninstall -k --user 0 %%p >nul 2>&1
)
for %%p in (com.jio.store com.jio.stb.catv com.jio.bioscopecontentservice com.jio.adc.embedded com.jio.smartmemorymanager com.jio.product.exploremyremote com.jio.stb.bot com.jio.screensaver) do (
    adb shell pm disable-user --user 0 %%p >nul 2>&1
    adb shell pm suspend --user 0 %%p >nul 2>&1
)
for %%p in (com.jio.systemstats com.jio.stb.hotellauncher com.android.gallery3d com.android.camera2 com.jio.yt) do (
    adb shell pm disable-user --user 0 %%p >nul 2>&1
)

echo =====================================================================
echo [PHASE 3/8] Removing Jio Launcher and Locking Monet Home...
echo =====================================================================
adb install -r -g "%ROOT_DIR%\MonetLauncher.apk"
adb shell am force-stop com.iwedia.ui.rjio.launcher.reliance >nul 2>&1
adb shell pm uninstall -k --user 0 com.iwedia.ui.rjio.launcher.reliance >nul 2>&1
adb shell pm disable-user --user 0 com.iwedia.ui.rjio.launcher.reliance >nul 2>&1
adb shell cmd package set-home-activity com.klevico.monet/.HomeActivity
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
adb shell "settings put secure media_button_receiver ''"
adb shell settings put secure enabled_notification_listeners com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener:com.klevico.monet/com.klevico.monet.LauncherNotificationListenerService:com.stb.smartremote/com.stb.smartremote.MediaNotificationListener
adb shell settings put global development_settings_enabled 1
adb shell settings put global adb_allowed_connection_time 0
adb shell am start -n com.klevico.monet/.HomeActivity

echo =====================================================================
echo [PHASE 4/8] Enforcing Zero Accessibility for Instant Volume Ramping...
echo =====================================================================
adb shell settings put secure accessibility_enabled 0
adb shell "settings put secure enabled_accessibility_services ''"

echo =====================================================================
echo [PHASE 5/8] Installing Google Cast Receiver and Discovery Switch...
echo =====================================================================
adb shell pm enable com.google.android.apps.mediashell >nul 2>&1
adb install -r -g "%ROOT_DIR%\Google_Cast\GoogleCast_v1.68.410410_armeabi-v7a.apk"
adb install -r -g "%ROOT_DIR%\Google_Cast\CastDiscoverySwitch.apk"
adb shell appops set com.stb.casttoggle SYSTEM_ALERT_WINDOW allow
adb shell appops set com.stb.casttoggle RUN_IN_BACKGROUND allow
adb shell appops set com.stb.casttoggle START_FOREGROUND allow
adb shell dumpsys deviceidle whitelist +com.google.android.apps.mediashell >nul
adb shell dumpsys deviceidle whitelist +com.stb.casttoggle >nul
adb shell am set-standby-bucket com.google.android.apps.mediashell active >nul
adb shell am set-standby-bucket com.stb.casttoggle active >nul
adb shell "settings put global device_name 'Jio 4K TV'"
adb shell am startservice com.google.android.apps.mediashell/com.google.android.apps.cast.CastReceiverProxyService

echo =====================================================================
echo [PHASE 6/8] Installing SmartRemoteService v2.60 (System BLE Voice Relay + Vosk)...
echo =====================================================================
adb install -r -g "%~dp0SmartRemoteService.apk"
adb push "%ROOT_DIR%\Voice_Assistant\input_helper.dex" /data/local/tmp/input_helper.dex
adb shell chmod 777 /data/local/tmp/input_helper.dex
adb shell pm grant com.stb.smartremote android.permission.RECORD_AUDIO
adb shell pm grant com.stb.smartremote android.permission.READ_LOGS
adb shell pm grant com.stb.smartremote android.permission.WRITE_SECURE_SETTINGS
adb shell pm grant com.stb.smartremote android.permission.READ_EXTERNAL_STORAGE
adb shell pm grant com.stb.smartremote android.permission.WRITE_EXTERNAL_STORAGE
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
adb shell "settings put secure jio_key_block ''"
adb shell "settings put secure jio_block_activity ''"
adb shell settings put secure voice_recognition_service com.stb.smartremote/.VoiceProxyService
adb shell settings put global wifi_scan_always_enabled 1
adb shell settings put global wifi_scan_throttle_enabled 0
adb shell settings put global wifi_wakeup_enabled 1
adb shell settings put global wifi_sleep_policy 2
adb shell settings put global wifi_on 1
adb shell settings put global network_avoid_bad_wifi 0
adb shell am start -n com.stb.smartremote/.MainActivity
timeout /t 2 /nobreak >nul

echo =====================================================================
echo [PHASE 7/8] Installing AdGuard Encrypted Private DNS (Port 853 DoT)...
echo =====================================================================
adb install -r -g "%ROOT_DIR%\AdGuard_DNS\AdGuardDNS.apk"
adb shell pm grant com.adguard.dnstoggle android.permission.WRITE_SECURE_SETTINGS
adb shell appops set com.adguard.dnstoggle SYSTEM_ALERT_WINDOW allow
adb shell appops set com.adguard.dnstoggle RUN_IN_BACKGROUND allow
adb shell dumpsys deviceidle whitelist +com.adguard.dnstoggle >nul
adb shell settings put global private_dns_mode hostname
adb shell settings put global private_dns_specifier dns.adguard-dns.com

echo =====================================================================
echo [PHASE 8/8] Installing Essential Apps...
echo =====================================================================
if exist "%ROOT_DIR%\smarttube.apk" ( adb install -r -g "%ROOT_DIR%\smarttube.apk" & adb shell dumpsys deviceidle whitelist +org.smarttube.stable >nul )
if exist "%ROOT_DIR%\JTV-v2.0-beta.34.apk" adb install -r -g "%ROOT_DIR%\JTV-v2.0-beta.34.apk"
if exist "%ROOT_DIR%\castle.apk" adb install -r -g "%ROOT_DIR%\castle.apk"
if exist "%ROOT_DIR%\Play_Store\AuroraStore.apk" (
    adb install -r -g "%ROOT_DIR%\Play_Store\AuroraStore.apk"
    adb shell appops set com.aurora.store REQUEST_INSTALL_PACKAGES allow
)
if exist "%ROOT_DIR%\ScreenRecorder.apk" (
    adb install -r -g "%ROOT_DIR%\ScreenRecorder.apk"
    adb shell settings put global stb_screen_recorder_active 0
    adb shell settings put global stb_screen_recorder_paused 0
    adb shell appops set com.stb.screenrecorder MANAGE_EXTERNAL_STORAGE allow
    adb shell appops set com.stb.screenrecorder SYSTEM_ALERT_WINDOW allow
    adb shell appops set com.stb.screenrecorder RECORD_AUDIO allow
    adb shell appops set com.stb.screenrecorder PROJECT_MEDIA allow
    adb shell dumpsys deviceidle whitelist +com.stb.screenrecorder >nul
)
if exist "%ROOT_DIR%\AnExplorer.apk" adb install -r -g "%ROOT_DIR%\AnExplorer.apk"
if exist "%ROOT_DIR%\VLC-Android-3.7.1-armeabi-v7a.apk" adb install -r -g "%ROOT_DIR%\VLC-Android-3.7.1-armeabi-v7a.apk"
if exist "%ROOT_DIR%\Fossify-Gallery.apk" adb install -r -g "%ROOT_DIR%\Fossify-Gallery.apk"
if exist "%ROOT_DIR%\SFTTV_122.apk" adb install -r -g "%ROOT_DIR%\SFTTV_122.apk"
if exist "%ROOT_DIR%\RustDesk-armv7.apk" ( adb install -r -g "%ROOT_DIR%\RustDesk-armv7.apk" & adb shell dumpsys deviceidle whitelist +com.carriez.flutter_hbb >nul )

echo.
echo =====================================================================
echo    Verifying Live Restore State:
echo ---------------------------------------------------------------------
for /f "tokens=*" %%a in ('adb shell "cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME | tail -n 1"') do echo  - Default Home Activity:    %%a
for /f "tokens=*" %%a in ('adb shell settings get secure accessibility_enabled') do echo  - Accessibility Enabled:    %%a
for /f "tokens=*" %%a in ('adb shell settings get secure voice_recognition_service') do echo  - Voice Service:            %%a
for /f "tokens=*" %%a in ('adb shell "dumpsys activity processes com.stb.smartremote | grep curCapability"') do echo  - SmartRemote Capability:   %%a
for /f "tokens=*" %%a in ('adb shell settings get global private_dns_mode') do echo  - Private DNS Mode:         %%a
echo =====================================================================
pause
