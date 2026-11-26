@echo off
echo ========================================================
echo Reliance Jio STB (JMSB200A) - Optimization & Debloat Script
echo ========================================================
echo Connecting to STB...
adb connect 192.168.8.167:5555

echo [1/6] Disabling System Updates, OTA & Remote Support...
adb shell settings put global ota_disable_automatic_update 1
adb shell settings put secure jio_software_update_download 0
adb shell pm uninstall -k --user 0 com.jio.tr069client
adb shell pm uninstall -k --user 0 com.rjil.jio.stb.commandreceiver
adb shell pm uninstall -k --user 0 com.jio.httpupdate
adb shell pm uninstall -k --user 0 com.jio.usbupdate
adb shell pm uninstall -k --user 0 com.jio.stbadservice
adb shell pm uninstall -k --user 0 com.jio.appoptimizer
adb shell pm uninstall -k --user 0 com.rjil.podlogservice
adb shell pm uninstall -k --user 0 com.jio.adc.aka
adb shell pm uninstall -k --user 0 com.teamviewer.quicksupport.addon.jio_stb

echo [2/6] Freezing bloatware and background ad services...
adb shell pm disable-user --user 0 com.jio.store
adb shell pm suspend --user 0 com.jio.store
adb shell pm disable-user --user 0 com.jio.media.livetv
adb shell pm suspend --user 0 com.jio.media.livetv
adb shell pm disable-user --user 0 com.jio.stb.catv
adb shell pm suspend --user 0 com.jio.stb.catv
adb shell pm disable-user --user 0 com.jio.backgroundscheduler
adb shell pm suspend --user 0 com.jio.backgroundscheduler
adb shell pm disable-user --user 0 com.jio.bioscopecontentservice
adb shell pm suspend --user 0 com.jio.bioscopecontentservice
adb shell pm disable-user --user 0 com.jio.adc.embedded
adb shell pm suspend --user 0 com.jio.adc.embedded
adb shell pm disable-user --user 0 com.jio.smartmemorymanager
adb shell pm suspend --user 0 com.jio.smartmemorymanager
adb shell pm disable-user --user 0 com.jio.product.exploremyremote
adb shell pm suspend --user 0 com.jio.product.exploremyremote
adb shell pm disable-user --user 0 com.jio.stb.bot
adb shell pm suspend --user 0 com.jio.stb.bot
adb shell pm disable-user --user 0 com.jio.screensaver
adb shell pm suspend --user 0 com.jio.screensaver
adb shell pm disable-user --user 0 com.jio.systemstats
adb shell pm disable-user --user 0 com.android.gallery3d
adb shell pm disable-user --user 0 com.jio.yt

echo [3/6] Disabling Jio Launcher to Eliminate Boot Intro Ads...
adb shell pm disable-user --user 0 com.iwedia.ui.rjio.launcher.reliance
adb shell cmd package set-home-activity com.klevico.monet/.HomeActivity
adb shell am start -n com.klevico.monet/.HomeActivity

echo [4/6] Keeping Accessibility Services OFF for Smooth Volume Ramping...
adb shell settings put secure enabled_accessibility_services '""'
adb shell settings put secure accessibility_enabled 0

echo [5/6] Setting up Smart Remote Service v2.40 (Multi-Key Dispatch ^& VoiceProxy)...
adb install -r -g "%~dp0SmartRemoteService.apk"
adb push "%~dp0Voice_Assistant\input_helper.dex" /data/local/tmp/input_helper.dex
adb shell chmod 777 /data/local/tmp/input_helper.dex
adb shell pm grant com.stb.smartremote android.permission.READ_LOGS
adb shell pm grant com.stb.smartremote android.permission.RECORD_AUDIO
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
adb shell dumpsys deviceidle whitelist +com.stb.smartremote
adb shell am set-standby-bucket com.stb.smartremote active
adb shell settings put secure jio_key_block ""
adb shell settings put secure jio_block_activity ""
adb shell settings put secure voice_recognition_service com.stb.smartremote/.VoiceProxyService
adb shell settings put global wifi_scan_always_enabled 1
adb shell settings put global wifi_scan_throttle_enabled 0
adb shell settings put global wifi_wakeup_enabled 1
adb shell settings put global wifi_sleep_policy 2
adb shell am start -n com.stb.smartremote/.MainActivity

echo [6/6] Optimizations applied successfully!
pause
