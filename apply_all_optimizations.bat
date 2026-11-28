@echo off
setlocal enabledelayedexpansion
echo ========================================================
echo Reliance Jio STB (JMSB200A/JMSD200A) - Optimization ^& Debloat
echo ========================================================
set /p STB_IP="Enter STB IP Address (leave blank if already connected): "
if not "!STB_IP!"=="" (
    echo Connecting to !STB_IP!:5555...
    adb connect !STB_IP!:5555
)
adb devices

echo [1/6] Disabling System Updates, OTA ^& Remote Support...
adb shell settings put global ota_disable_automatic_update 1
adb shell settings put secure jio_software_update_download 0
adb shell settings put global development_settings_enabled 1
adb shell settings put global adb_allowed_connection_time 0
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

echo [2/6] Freezing bloatware and background ad services...
adb shell pm disable-user --user 0 com.jio.store >nul 2>&1
adb shell pm suspend --user 0 com.jio.store >nul 2>&1
adb shell pm disable-user --user 0 com.jio.media.livetv >nul 2>&1
adb shell pm suspend --user 0 com.jio.media.livetv >nul 2>&1
adb shell pm disable-user --user 0 com.jio.stb.catv >nul 2>&1
adb shell pm suspend --user 0 com.jio.stb.catv >nul 2>&1
adb shell pm disable-user --user 0 com.jio.backgroundscheduler >nul 2>&1
adb shell pm suspend --user 0 com.jio.backgroundscheduler >nul 2>&1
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
adb shell pm disable-user --user 0 com.android.gallery3d >nul 2>&1
adb shell pm disable-user --user 0 com.jio.yt >nul 2>&1

echo [3/6] Disabling Jio Launcher to Eliminate Boot Intro Ads...
adb shell pm disable-user --user 0 com.iwedia.ui.rjio.launcher.reliance
adb shell cmd package set-home-activity com.klevico.monet/.HomeActivity
adb shell am start -n com.klevico.monet/.HomeActivity

echo [4/6] Keeping Accessibility Services OFF for Smooth Volume Ramping...
adb shell settings put secure enabled_accessibility_services \"\"
adb shell settings put secure accessibility_enabled 0

echo [5/6] Setting up Smart Remote Service v2.40 ^(Multi-Key Dispatch ^& VoiceProxy^)...
adb install -r -g "%~dp0SmartRemoteService.apk"
adb push "%~dp0Voice_Assistant\input_helper.dex" /data/local/tmp/input_helper.dex
adb shell chmod 777 /data/local/tmp/input_helper.dex
adb shell pm grant com.stb.smartremote android.permission.READ_LOGS
adb shell pm grant com.stb.smartremote android.permission.RECORD_AUDIO
adb shell pm grant com.stb.smartremote android.permission.WRITE_SECURE_SETTINGS
adb shell appops set com.stb.smartremote SYSTEM_ALERT_WINDOW allow
adb shell appops set com.stb.smartremote RUN_IN_BACKGROUND allow
adb shell appops set com.stb.smartremote START_FOREGROUND allow
adb shell appops set com.stb.smartremote PROJECT_MEDIA allow
adb shell appops set com.stb.smartremote WRITE_SETTINGS allow
adb shell appops set com.stb.smartremote RECORD_AUDIO allow
adb shell appops set com.stb.smartremote TAKE_AUDIO_FOCUS allow
adb shell appops set com.stb.smartremote WRITE_CLIPBOARD allow
adb shell dumpsys deviceidle whitelist +com.stb.smartremote
adb shell am set-standby-bucket com.stb.smartremote active
adb shell settings put secure jio_key_block \"\"
adb shell settings put secure jio_block_activity \"\"
adb shell settings put secure voice_recognition_service com.stb.smartremote/.VoiceProxyService
adb shell settings put global wifi_scan_always_enabled 1
adb shell settings put global wifi_scan_throttle_enabled 0
adb shell settings put global wifi_wakeup_enabled 1
adb shell settings put global wifi_sleep_policy 2
adb shell am start -n com.stb.smartremote/.MainActivity

echo [6/6] Optimizations applied successfully!
pause
