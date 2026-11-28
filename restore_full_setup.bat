@echo off
setlocal enabledelayedexpansion
title Reliance Jio STB - Complete Full Recovery ^& Setup Restoration

echo =====================================================================
echo    Reliance Jio STB ^(JMSB200A^) - Full Setup Recovery ^& Installer
echo    Restores: Debloat, Monet Home, Google Cast, Voice AI, AdGuard DNS
echo =====================================================================
echo.

where adb >nul 2>nul
if %ERRORLEVEL% neq 0 (
    echo [ERROR] 'adb' command not found in your system PATH!
    echo Please install Android platform-tools or add adb.exe to your PATH.
    pause
    exit /b 1
)

set /p STB_IP="Enter STB IP Address (leave blank if already connected via USB/Wi-Fi): "
if not "!STB_IP!"=="" (
    echo Connecting to !STB_IP!:5555...
    adb connect !STB_IP!:5555
)

echo.
echo Checking connected ADB devices:
adb devices
echo.

echo =====================================================================
echo [PHASE 1/8] Disabling Carrier Telemetry, OTAs ^& Remote Exploits...
echo =====================================================================
adb shell settings put global ota_disable_automatic_update 1
adb shell settings put secure jio_software_update_download 0
adb shell pm uninstall -k --user 0 com.jio.tr069client >nul 2>&1
adb shell pm uninstall -k --user 0 com.rjil.jio.stb.commandreceiver >nul 2>&1
adb shell pm uninstall -k --user 0 com.jio.httpupdate >nul 2>&1
adb shell pm uninstall -k --user 0 com.jio.usbupdate >nul 2>&1
adb shell pm uninstall -k --user 0 com.jio.stbadservice >nul 2>&1
adb shell pm uninstall -k --user 0 com.jio.appoptimizer >nul 2>&1
adb shell pm uninstall -k --user 0 com.rjil.podlogservice >nul 2>&1
adb shell pm uninstall -k --user 0 com.jio.adc.aka >nul 2>&1
adb shell pm uninstall -k --user 0 com.teamviewer.quicksupport.addon.jio_stb >nul 2>&1
adb shell pm uninstall -k --user 0 com.teamviewer.quicksupport.addon.jio >nul 2>&1
adb shell pm uninstall -k --user 0 com.jio.backgroundscheduler >nul 2>&1
adb shell pm uninstall -k --user 0 com.jio.jiosmartsecurityserver >nul 2>&1
adb shell pm uninstall -k --user 0 com.jiostb.inactivitytimer >nul 2>&1
adb shell pm uninstall -k --user 0 com.bluebank.resetservice >nul 2>&1

echo =====================================================================
echo [PHASE 2/8] Removing ^& Freezing Carrier Bloatware ^& Preinstalled OTTs...
echo =====================================================================
for %%p in (com.jio.media.livetv com.jio.myhome.mediasharedmp com.jio.jiocall com.jio.jiocloudpc com.jio.media.jionewsstb com.jio.media.stb.ondemand.patchwall com.jiostb.jiogames com.aksys.jiogamepad com.discoveryplus.tv.jiotv com.etvwin.androidtv com.hoichoi.mitv com.jiotv.sonyliv com.suntv.sunnxt com.zee5.aosp com.amazon.amazonvideo.livingroom com.netflix.ninja com.netflix.partnertoken) do (
    adb shell pm uninstall -k --user 0 %%p >nul 2>&1
)
adb shell pm disable-user --user 0 com.jio.store >nul 2>&1
adb shell pm suspend --user 0 com.jio.store >nul 2>&1
adb shell pm disable-user --user 0 com.jio.stb.catv >nul 2>&1
adb shell pm suspend --user 0 com.jio.stb.catv >nul 2>&1
adb shell pm disable-user --user 0 com.jio.bioscopecontentservice >nul 2>&1
adb shell pm suspend --user 0 com.jio.bioscopecontentservice >nul 2>&1
adb shell pm disable-user --user 0 com.jio.adc.embedded >nul 2>&1
adb shell pm suspend --user 0 com.jio.adc.embedded >nul 2>&1
adb shell pm disable-user --user 0 com.jio.smartmemorymanager >nul 2>&1
adb shell pm suspend --user 0 com.jio.smartmemorymanager >nul 2>&1
adb shell pm disable-user --user 0 com.jio.product.exploremyremote >nul 2>&1
adb shell pm suspend --user 0 com.jio.product.exploremyremote >nul 2>&1
adb shell pm disable-user --user 0 com.jio.stb.bot >nul 2>&1
adb shell pm suspend --user 0 com.jio.stb.bot >nul 2>&1
adb shell pm disable-user --user 0 com.jio.screensaver >nul 2>&1
adb shell pm suspend --user 0 com.jio.screensaver >nul 2>&1
adb shell pm disable-user --user 0 com.jio.systemstats >nul 2>&1
adb shell pm disable-user --user 0 com.jio.stb.hotellauncher >nul 2>&1
adb shell pm disable-user --user 0 com.android.gallery3d >nul 2>&1
adb shell pm disable-user --user 0 com.android.camera2 >nul 2>&1
adb shell pm disable-user --user 0 com.jio.yt >nul 2>&1

echo =====================================================================
echo [PHASE 3/8] Removing Jio Launcher, Locking Monet Home ^& Syncing Old STB State...
echo =====================================================================
adb install -r -g "%~dp0MonetLauncher.apk"
adb shell am force-stop com.iwedia.ui.rjio.launcher.reliance >nul 2>&1
adb shell pm uninstall -k --user 0 com.iwedia.ui.rjio.launcher.reliance >nul 2>&1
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
adb shell settings put secure media_button_receiver \"\"
adb shell settings put secure enabled_notification_listeners com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener:com.klevico.monet/com.klevico.monet.LauncherNotificationListenerService:com.stb.smartremote/com.stb.smartremote.MediaNotificationListener
adb shell settings put global development_settings_enabled 1
adb shell settings put global adb_allowed_connection_time 0
adb shell am start -n com.klevico.monet/.HomeActivity

echo =====================================================================
echo [PHASE 4/8] Enforcing Zero Accessibility for Instant Volume Ramping...
echo =====================================================================
adb shell settings put secure accessibility_enabled 0
adb shell settings put secure enabled_accessibility_services \"\"

echo =====================================================================
echo [PHASE 5/8] Installing Google Cast Receiver ^& Discovery Switch...
echo =====================================================================
adb shell pm enable com.google.android.apps.mediashell >nul 2>&1
adb install -r -g "%~dp0Google_Cast\GoogleCast_v1.68.410410_armeabi-v7a.apk"
adb install -r -g "%~dp0Google_Cast\CastDiscoverySwitch.apk"
adb shell appops set com.stb.casttoggle SYSTEM_ALERT_WINDOW allow
adb shell appops set com.stb.casttoggle RUN_IN_BACKGROUND allow
adb shell appops set com.stb.casttoggle START_FOREGROUND allow
adb shell dumpsys deviceidle whitelist +com.google.android.apps.mediashell >nul
adb shell dumpsys deviceidle whitelist +com.stb.casttoggle >nul
adb shell am set-standby-bucket com.google.android.apps.mediashell active >nul
adb shell am set-standby-bucket com.stb.casttoggle active >nul
adb shell settings put global device_name \"Jio 4K TV\"
adb shell am startservice com.google.android.apps.mediashell/com.google.android.apps.cast.CastReceiverProxyService

echo =====================================================================
echo [PHASE 6/8] Installing SmartRemoteService v2.40, VoiceProxy ^& Wi-Fi Sync...
echo =====================================================================
adb install -r -g "%~dp0Voice_Assistant\SmartRemoteService.apk"
adb push "%~dp0Voice_Assistant\input_helper.dex" /data/local/tmp/input_helper.dex
adb shell chmod 777 /data/local/tmp/input_helper.dex
adb shell pm grant com.stb.smartremote android.permission.RECORD_AUDIO
adb shell pm grant com.stb.smartremote android.permission.READ_LOGS
adb shell pm grant com.stb.smartremote android.permission.WRITE_SECURE_SETTINGS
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
adb shell settings put secure jio_key_block \"\"
adb shell settings put secure jio_block_activity \"\"
adb shell settings put secure voice_recognition_service com.stb.smartremote/.VoiceProxyService
adb shell settings put global wifi_scan_always_enabled 1
adb shell settings put global wifi_scan_throttle_enabled 0
adb shell settings put global wifi_wakeup_enabled 1
adb shell settings put global wifi_sleep_policy 2
adb shell settings put global wifi_on 1
adb shell settings put global network_avoid_bad_wifi 0
adb shell am start -n com.stb.smartremote/.MainActivity
ping -n 3 127.0.0.1 >nul

echo =====================================================================
echo [PHASE 7/8] Installing AdGuard Encrypted Private DNS (Port 853 DoT)...
echo =====================================================================
adb install -r -g "%~dp0AdGuard_DNS\AdGuardDNS.apk"
adb shell pm grant com.adguard.dnstoggle android.permission.WRITE_SECURE_SETTINGS
adb shell appops set com.adguard.dnstoggle SYSTEM_ALERT_WINDOW allow
adb shell appops set com.adguard.dnstoggle RUN_IN_BACKGROUND allow
adb shell dumpsys deviceidle whitelist +com.adguard.dnstoggle >nul
adb shell settings put global private_dns_mode hostname
adb shell settings put global private_dns_specifier dns.adguard-dns.com

echo =====================================================================
echo [PHASE 8/8] Installing Essential Apps (SmartTube, Live TV, Castle)...
echo =====================================================================
if exist "%~dp0smarttube.apk" (
    echo Sideloading SmartTube...
    adb install -r -g "%~dp0smarttube.apk"
    adb shell dumpsys deviceidle whitelist +org.smarttube.stable >nul
)
if exist "%~dp0JTV-v2.0-beta.34.apk" (
    echo Sideloading Universal Live TV...
    adb install -r -g "%~dp0JTV-v2.0-beta.34.apk"
)
if exist "%~dp0castle.apk" (
    echo Sideloading Castle...
    adb install -r -g "%~dp0castle.apk"
)
if exist "%~dp0Play_Store\AuroraStore.apk" (
    echo Sideloading Google Play Store ^(Aurora Store^)...
    adb install -r -g "%~dp0Play_Store\AuroraStore.apk"
    adb shell appops set com.aurora.store REQUEST_INSTALL_PACKAGES allow
    adb shell pm grant com.aurora.store android.permission.READ_EXTERNAL_STORAGE >nul 2>&1
    adb shell pm grant com.aurora.store android.permission.WRITE_EXTERNAL_STORAGE >nul 2>&1
)
if exist "%~dp0ScreenRecorder.apk" (
    echo Sideloading Screen Recorder ^(Pause-Free Architecture^)...
    adb install -r -g "%~dp0ScreenRecorder.apk"
    adb shell settings put global stb_screen_recorder_active 0
    adb shell settings put global stb_screen_recorder_paused 0
    adb shell pm grant com.stb.screenrecorder android.permission.RECORD_AUDIO >nul 2>&1
    adb shell pm grant com.stb.screenrecorder android.permission.WRITE_SECURE_SETTINGS >nul 2>&1
    adb shell pm grant com.stb.screenrecorder android.permission.WRITE_EXTERNAL_STORAGE >nul 2>&1
    adb shell pm grant com.stb.screenrecorder android.permission.READ_EXTERNAL_STORAGE >nul 2>&1
    adb shell appops set com.stb.screenrecorder MANAGE_EXTERNAL_STORAGE allow
    adb shell appops set com.stb.screenrecorder SYSTEM_ALERT_WINDOW allow
    adb shell appops set com.stb.screenrecorder RECORD_AUDIO allow
    adb shell appops set com.stb.screenrecorder PROJECT_MEDIA allow
    adb shell dumpsys deviceidle whitelist +com.stb.screenrecorder >nul
)
if exist "%~dp0AnExplorer.apk" (
    echo Sideloading AnExplorer File Manager...
    adb install -r -g "%~dp0AnExplorer.apk"
)
if exist "%~dp0VLC-Android-3.7.1-armeabi-v7a.apk" (
    echo Sideloading VLC Media Player...
    adb install -r -g "%~dp0VLC-Android-3.7.1-armeabi-v7a.apk"
)
if exist "%~dp0Fossify-Gallery.apk" (
    echo Sideloading Fossify Gallery...
    adb install -r -g "%~dp0Fossify-Gallery.apk"
)
if exist "%~dp0SFTTV_122.apk" (
    echo Sideloading Send Files to TV...
    adb install -r -g "%~dp0SFTTV_122.apk"
)
if exist "%~dp0RustDesk-armv7.apk" (
    echo Sideloading RustDesk Remote Support...
    adb install -r -g "%~dp0RustDesk-armv7.apk"
    adb shell dumpsys deviceidle whitelist +com.carriez.flutter_hbb >nul
)

echo.
echo =====================================================================
echo    Verifying Live Restore State:
echo ---------------------------------------------------------------------
for /f "tokens=*" %%a in ('adb shell "cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME | tail -n 1"') do echo  - Default Home Activity:    %%a ^(MUST BE com.klevico.monet^)
for /f "tokens=*" %%a in ('adb shell settings get secure accessibility_enabled') do echo  - Accessibility Enabled:    %%a ^(MUST BE 0^)
for /f "tokens=*" %%a in ('adb shell settings get secure voice_recognition_service') do echo  - Voice Service:            %%a
for /f "tokens=*" %%a in ('adb shell "dumpsys activity processes com.stb.smartremote | grep curCapability"') do echo  - SmartRemote Capability:   %%a ^(MUST BE --M^)
for /f "tokens=*" %%a in ('adb shell settings get global private_dns_mode') do echo  - Private DNS Mode:         %%a
echo =====================================================================
echo    FULL RECOVERY ^& SETUP RESTORATION COMPLETED! (v2.40)
echo =====================================================================
echo  - Launcher: Monet Home Activity (Active default, screensaver OFF)
echo  - Voice AI: v2.40 ^(EqualizerView, Hotstar Hold-to-Talk ^& Mic Key^)
echo  - Wi-Fi: Fast Boot Scan + TimeKeeper RTC Recovery (No Captive Bypass)
echo  - Google Cast: 32-bit v1.68 Receiver running with Sleep Guard
echo  - Private DNS: Encrypted DoT on Port 853 (dns.adguard-dns.com)
echo  - Screen Recorder: Pause-Free (Record 167, Profile 63, Play/Pause native)
echo  - Accessibility: 0 (Instant volume ramping guaranteed)
echo =====================================================================
echo.
pause
