@echo off
setlocal enabledelayedexpansion
title Reliance Jio STB - Complete Full Recovery & Setup Restoration

echo =====================================================================
echo    Reliance Jio STB (JMSB200A) - Full Setup Recovery & Installer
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
echo [PHASE 1/8] Disabling Carrier Telemetry, OTAs & Remote Exploits...
echo =====================================================================
adb shell settings put global ota_disable_automatic_update 1
adb shell settings put secure jio_software_update_download 0
adb shell pm uninstall -k --user 0 com.jio.tr069client 2>nul
adb shell pm uninstall -k --user 0 com.rjil.jio.stb.commandreceiver 2>nul
adb shell pm uninstall -k --user 0 com.jio.httpupdate 2>nul
adb shell pm uninstall -k --user 0 com.jio.usbupdate 2>nul
adb shell pm uninstall -k --user 0 com.jio.stbadservice 2>nul
adb shell pm uninstall -k --user 0 com.jio.appoptimizer 2>nul
adb shell pm uninstall -k --user 0 com.rjil.podlogservice 2>nul
adb shell pm uninstall -k --user 0 com.jio.adc.aka 2>nul
adb shell pm uninstall -k --user 0 com.teamviewer.quicksupport.addon.jio_stb 2>nul

echo =====================================================================
echo [PHASE 2/8] Freezing Carrier Bloatware & Background Ad Services...
echo =====================================================================
adb shell pm disable-user --user 0 com.jio.store 2>nul
adb shell pm suspend --user 0 com.jio.store 2>nul
adb shell pm disable-user --user 0 com.jio.media.livetv 2>nul
adb shell pm suspend --user 0 com.jio.media.livetv 2>nul
adb shell pm disable-user --user 0 com.jio.stb.catv 2>nul
adb shell pm suspend --user 0 com.jio.stb.catv 2>nul
adb shell pm disable-user --user 0 com.jio.backgroundscheduler 2>nul
adb shell pm suspend --user 0 com.jio.backgroundscheduler 2>nul
adb shell pm disable-user --user 0 com.jio.bioscopecontentservice 2>nul
adb shell pm suspend --user 0 com.jio.bioscopecontentservice 2>nul
adb shell pm disable-user --user 0 com.jio.adc.embedded 2>nul
adb shell pm suspend --user 0 com.jio.adc.embedded 2>nul
adb shell pm disable-user --user 0 com.jio.smartmemorymanager 2>nul
adb shell pm suspend --user 0 com.jio.smartmemorymanager 2>nul
adb shell pm disable-user --user 0 com.jio.product.exploremyremote 2>nul
adb shell pm suspend --user 0 com.jio.product.exploremyremote 2>nul
adb shell pm disable-user --user 0 com.jio.stb.bot 2>nul
adb shell pm suspend --user 0 com.jio.stb.bot 2>nul
adb shell pm disable-user --user 0 com.jio.screensaver 2>nul
adb shell pm suspend --user 0 com.jio.screensaver 2>nul
adb shell pm disable-user --user 0 com.jio.systemstats 2>nul
adb shell pm disable-user --user 0 com.jio.stb.hotellauncher 2>nul
adb shell pm disable-user --user 0 com.android.gallery3d 2>nul
adb shell pm disable-user --user 0 com.jio.yt 2>nul

echo =====================================================================
echo [PHASE 3/8] Setting Up Monet Home Launcher ^& Eliminating Boot Ads...
echo =====================================================================
adb install -r -g "%~dp0MonetLauncher.apk"
adb shell pm disable-user --user 0 com.iwedia.ui.rjio.launcher.reliance 2>nul
adb shell cmd package set-home-activity com.klevico.monet/.HomeActivity
adb shell settings put secure screensaver_enabled 0
adb shell settings put secure screensaver_activate_on_dock 0
adb shell settings put secure screensaver_activate_on_sleep 0
adb shell settings put global stb_dream_service 0
adb shell settings put system screen_off_timeout 2147483647
adb shell settings put global adb_allowed_connection_time 0
adb shell am start -n com.klevico.monet/.HomeActivity

echo =====================================================================
echo [PHASE 4/8] Enforcing Zero Accessibility for Instant Volume Ramping...
echo =====================================================================
adb shell settings put secure accessibility_enabled 0
adb shell settings put secure enabled_accessibility_services '""'

echo =====================================================================
echo [PHASE 5/8] Installing Google Cast Receiver & Discovery Switch...
echo =====================================================================
adb shell pm enable com.google.android.apps.mediashell 2>nul
adb install -r -g "%~dp0Google_Cast\GoogleCast_v1.68.410410_armeabi-v7a.apk"
adb install -r -g "%~dp0Google_Cast\CastDiscoverySwitch.apk"
adb shell pm grant com.stb.casttoggle android.permission.WRITE_SECURE_SETTINGS 2>nul
adb shell appops set com.stb.casttoggle SYSTEM_ALERT_WINDOW allow
adb shell appops set com.stb.casttoggle RUN_IN_BACKGROUND allow
adb shell appops set com.stb.casttoggle START_FOREGROUND allow
adb shell appops set com.stb.casttoggle SYSTEM_EXEMPT_FROM_SUSPENSION allow
adb shell dumpsys deviceidle whitelist +com.google.android.apps.mediashell >nul
adb shell dumpsys deviceidle whitelist +com.stb.casttoggle >nul
adb shell am set-standby-bucket com.google.android.apps.mediashell active >nul
adb shell am set-standby-bucket com.stb.casttoggle active >nul
adb shell settings put global device_name "Jio 4K TV"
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
adb shell appops set com.stb.smartremote SYSTEM_EXEMPT_FROM_SUSPENSION allow
adb shell appops set com.stb.smartremote PROJECT_MEDIA allow
adb shell appops set com.stb.smartremote WRITE_SETTINGS allow
adb shell appops set com.stb.smartremote RECORD_AUDIO allow
adb shell appops set com.stb.smartremote TAKE_AUDIO_FOCUS allow
adb shell appops set com.stb.smartremote WRITE_CLIPBOARD allow
adb shell dumpsys deviceidle whitelist +com.stb.smartremote >nul
adb shell am set-standby-bucket com.stb.smartremote active >nul
adb shell settings put secure jio_key_block ""
adb shell settings put secure jio_block_activity ""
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
    echo Sideloading Google Play Store (Aurora Store)...
    adb install -r -g "%~dp0Play_Store\AuroraStore.apk"
    adb shell appops set com.aurora.store REQUEST_INSTALL_PACKAGES allow
    adb shell pm grant com.aurora.store android.permission.READ_EXTERNAL_STORAGE 2>nul
    adb shell pm grant com.aurora.store android.permission.WRITE_EXTERNAL_STORAGE 2>nul
)
if exist "%~dp0ScreenRecorder.apk" (
    echo Sideloading Screen Recorder ^(Pause-Free Architecture^)...
    adb install -r -g "%~dp0ScreenRecorder.apk"
    adb shell settings put global stb_screen_recorder_active 0
    adb shell settings put global stb_screen_recorder_paused 0
    adb shell pm grant com.stb.screenrecorder android.permission.RECORD_AUDIO 2>nul
    adb shell pm grant com.stb.screenrecorder android.permission.WRITE_SECURE_SETTINGS 2>nul
    adb shell pm grant com.stb.screenrecorder android.permission.WRITE_EXTERNAL_STORAGE 2>nul
    adb shell pm grant com.stb.screenrecorder android.permission.READ_EXTERNAL_STORAGE 2>nul
    adb shell appops set com.stb.screenrecorder MANAGE_EXTERNAL_STORAGE allow
    adb shell appops set com.stb.screenrecorder SYSTEM_ALERT_WINDOW allow
    adb shell appops set com.stb.screenrecorder RECORD_AUDIO allow
    adb shell appops set com.stb.screenrecorder PROJECT_MEDIA allow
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
)

echo.
echo =====================================================================
echo    Verifying Live Restore State:
echo ---------------------------------------------------------------------
for /f "tokens=*" %%a in ('adb shell settings get secure accessibility_enabled') do echo  - Accessibility Enabled:    %%a ^(MUST BE 0^)
for /f "tokens=*" %%a in ('adb shell settings get secure voice_recognition_service') do echo  - Voice Service:            %%a
for /f "tokens=*" %%a in ('adb shell "dumpsys activity processes com.stb.smartremote | grep curCapability"') do echo  - SmartRemote Capability:   %%a ^(MUST BE --M^)
for /f "tokens=*" %%a in ('adb shell settings get global private_dns_mode') do echo  - Private DNS Mode:         %%a
echo =====================================================================
echo    FULL RECOVERY ^& SETUP RESTORATION COMPLETED! (v2.40)
echo =====================================================================
echo  - Launcher: Monet Home Activity (Active default, screensaver OFF)
echo  - Voice AI: v2.40 (EqualizerView, Hotstar Hold-to-Talk & Mic Key)
echo  - Wi-Fi: Fast Boot Scan + TimeKeeper RTC Recovery (No Captive Bypass)
echo  - Google Cast: 32-bit v1.68 Receiver running with Sleep Guard
echo  - Private DNS: Encrypted DoT on Port 853 (dns.adguard-dns.com)
echo  - Screen Recorder: Pause-Free (Record 167, Profile 63, Play/Pause native)
echo  - Accessibility: 0 (Instant volume ramping guaranteed)
echo =====================================================================
echo.
pause
