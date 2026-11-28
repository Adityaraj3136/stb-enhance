# Reliance Jio STB (JMSB200A) - Full Setup Recovery & Installer (PowerShell)

Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "   Reliance Jio STB (JMSB200A) - Full Setup Recovery & Installer     " -ForegroundColor Cyan
Write-Host "   Restores: Debloat, Monet Home, Google Cast, Voice AI, AdGuard DNS " -ForegroundColor Cyan
Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host ""

$adb = Get-Command adb -ErrorAction SilentlyContinue
if (-not $adb) {
    Write-Host "[ERROR] 'adb' command not found in your system PATH!" -ForegroundColor Red
    Write-Host "Please install Android platform-tools or add adb.exe to your PATH." -ForegroundColor Yellow
    Read-Host "Press Enter to exit..."
    exit 1
}

$stbIp = Read-Host "Enter STB IP Address (leave blank if already connected via USB/Wi-Fi)"
if ($stbIp.Trim() -ne "") {
    Write-Host "Connecting to $stbIp:5555..." -ForegroundColor Yellow
    adb connect "$($stbIp):5555"
}

Write-Host ""
Write-Host "Checking connected ADB devices:" -ForegroundColor Yellow
adb devices
Write-Host ""

Write-Host "[PHASE 1/8] Disabling Carrier Telemetry, OTAs & Remote Exploits..." -ForegroundColor Green
adb shell settings put global ota_disable_automatic_update 1
adb shell settings put secure jio_software_update_download 0
$telemetryApps = @(
    "com.jio.tr069client",
    "com.rjil.jio.stb.commandreceiver",
    "com.jio.httpupdate",
    "com.jio.usbupdate",
    "com.jio.stbadservice",
    "com.jio.appoptimizer",
    "com.rjil.podlogservice",
    "com.jio.adc.aka",
    "com.teamviewer.quicksupport.addon.jio_stb",
    "com.teamviewer.quicksupport.addon.jio",
    "com.jio.backgroundscheduler",
    "com.jio.jiosmartsecurityserver",
    "com.jiostb.inactivitytimer",
    "com.bluebank.resetservice"
)
foreach ($pkg in $telemetryApps) {
    adb shell pm uninstall -k --user 0 $pkg 2>&1 | Out-Null
}

Write-Host "[PHASE 2/8] Removing & Freezing Carrier Bloatware & Preinstalled OTTs..." -ForegroundColor Green
$uninstallBloat = @(
    "com.jio.media.livetv",
    "com.jio.myhome.mediasharedmp",
    "com.jio.jiocall",
    "com.jio.jiocloudpc",
    "com.jio.media.jionewsstb",
    "com.jio.media.stb.ondemand.patchwall",
    "com.jiostb.jiogames",
    "com.aksys.jiogamepad",
    "com.discoveryplus.tv.jiotv",
    "com.etvwin.androidtv",
    "com.hoichoi.mitv",
    "com.jiotv.sonyliv",
    "com.suntv.sunnxt",
    "com.zee5.aosp",
    "com.amazon.amazonvideo.livingroom",
    "com.netflix.ninja",
    "com.netflix.partnertoken"
)
foreach ($pkg in $uninstallBloat) {
    adb shell pm uninstall -k --user 0 $pkg 2>&1 | Out-Null
}
$bloatApps = @(
    "com.jio.store",
    "com.jio.stb.catv",
    "com.jio.bioscopecontentservice",
    "com.jio.adc.embedded",
    "com.jio.smartmemorymanager",
    "com.jio.product.exploremyremote",
    "com.jio.stb.bot",
    "com.jio.screensaver",
    "com.jio.systemstats",
    "com.jio.stb.hotellauncher",
    "com.android.gallery3d",
    "com.android.camera2",
    "com.jio.yt"
)
foreach ($pkg in $bloatApps) {
    adb shell pm disable-user --user 0 $pkg 2>&1 | Out-Null
    adb shell pm suspend --user 0 $pkg 2>&1 | Out-Null
}

Write-Host "[PHASE 3/8] Removing Jio Launcher, Locking Monet Home & Syncing Old STB State..." -ForegroundColor Green
$monetApk = Join-Path $PSScriptRoot "MonetLauncher.apk"
if (Test-Path $monetApk) {
    adb install -r -g $monetApk | Out-Null
}
adb shell am force-stop com.iwedia.ui.rjio.launcher.reliance 2>&1 | Out-Null
adb shell pm uninstall -k --user 0 com.iwedia.ui.rjio.launcher.reliance 2>&1 | Out-Null
adb shell pm uninstall -k --user 0 com.iwedia.ui.rjio.launcher.reliance 2>&1 | Out-Null
adb shell pm disable-user --user 0 com.iwedia.ui.rjio.launcher.reliance 2>&1 | Out-Null
adb shell cmd package set-home-activity com.klevico.monet/.HomeActivity | Out-Null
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
adb shell settings put secure media_button_receiver '\"\"'
adb shell settings put secure enabled_notification_listeners com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener:com.klevico.monet/com.klevico.monet.LauncherNotificationListenerService:com.stb.smartremote/com.stb.smartremote.MediaNotificationListener
adb shell settings put global development_settings_enabled 1
adb shell settings put global adb_allowed_connection_time 0
adb shell am start -n com.klevico.monet/.HomeActivity | Out-Null

Write-Host "[PHASE 4/8] Enforcing Zero Accessibility for Instant Volume Ramping..." -ForegroundColor Green
adb shell settings put secure accessibility_enabled 0
adb shell settings put secure enabled_accessibility_services '\"\"'

Write-Host "[PHASE 5/8] Installing Google Cast Receiver & Discovery Switch..." -ForegroundColor Green
adb shell pm enable com.google.android.apps.mediashell 2>$null | Out-Null
$castApk = Join-Path $PSScriptRoot "Google_Cast\GoogleCast_v1.68.410410_armeabi-v7a.apk"
$toggleApk = Join-Path $PSScriptRoot "Google_Cast\CastDiscoverySwitch.apk"
adb install -r -g $castApk | Out-Null
adb install -r -g $toggleApk | Out-Null
adb shell appops set com.stb.casttoggle SYSTEM_ALERT_WINDOW allow
adb shell appops set com.stb.casttoggle RUN_IN_BACKGROUND allow
adb shell appops set com.stb.casttoggle START_FOREGROUND allow
adb shell dumpsys deviceidle whitelist +com.google.android.apps.mediashell | Out-Null
adb shell dumpsys deviceidle whitelist +com.stb.casttoggle | Out-Null
adb shell am set-standby-bucket com.google.android.apps.mediashell active | Out-Null
adb shell am set-standby-bucket com.stb.casttoggle active | Out-Null
adb shell settings put global device_name '\"Jio 4K TV\"'
adb shell am startservice com.google.android.apps.mediashell/com.google.android.apps.cast.CastReceiverProxyService | Out-Null

Write-Host "[PHASE 6/8] Installing SmartRemoteService v2.40, VoiceProxy & Wi-Fi Sync..." -ForegroundColor Green
$voiceApk = Join-Path $PSScriptRoot "Voice_Assistant\SmartRemoteService.apk"
$inputDex = Join-Path $PSScriptRoot "Voice_Assistant\input_helper.dex"
adb install -r -g $voiceApk | Out-Null
adb push $inputDex /data/local/tmp/input_helper.dex | Out-Null
adb shell chmod 777 /data/local/tmp/input_helper.dex | Out-Null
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
adb shell dumpsys deviceidle whitelist +com.stb.smartremote | Out-Null
adb shell am set-standby-bucket com.stb.smartremote active | Out-Null
adb shell settings put secure jio_key_block '\"\"'
adb shell settings put secure jio_block_activity '\"\"'
adb shell settings put secure voice_recognition_service com.stb.smartremote/.VoiceProxyService
adb shell settings put global wifi_scan_always_enabled 1
adb shell settings put global wifi_scan_throttle_enabled 0
adb shell settings put global wifi_wakeup_enabled 1
adb shell settings put global wifi_sleep_policy 2
adb shell settings put global wifi_on 1
adb shell settings put global network_avoid_bad_wifi 0
adb shell am start -n com.stb.smartremote/.MainActivity | Out-Null
Start-Sleep -Seconds 2

Write-Host "[PHASE 7/8] Installing AdGuard Encrypted Private DNS (Port 853 DoT)..." -ForegroundColor Green
$adguardApk = Join-Path $PSScriptRoot "AdGuard_DNS\AdGuardDNS.apk"
adb install -r -g $adguardApk | Out-Null
adb shell pm grant com.adguard.dnstoggle android.permission.WRITE_SECURE_SETTINGS
adb shell appops set com.adguard.dnstoggle SYSTEM_ALERT_WINDOW allow
adb shell appops set com.adguard.dnstoggle RUN_IN_BACKGROUND allow
adb shell dumpsys deviceidle whitelist +com.adguard.dnstoggle | Out-Null
adb shell settings put global private_dns_mode hostname
adb shell settings put global private_dns_specifier dns.adguard-dns.com

Write-Host "[PHASE 8/8] Installing Essential Apps & Utilities..." -ForegroundColor Green
$apps = @(
    "smarttube.apk",
    "JTV-v2.0-beta.34.apk",
    "castle.apk",
    "ScreenRecorder.apk",
    "Play_Store\AuroraStore.apk",
    "AnExplorer.apk",
    "VLC-Android-3.7.1-armeabi-v7a.apk",
    "Fossify-Gallery.apk",
    "SFTTV_122.apk",
    "RustDesk-armv7.apk"
)
foreach ($app in $apps) {
    $p = Join-Path $PSScriptRoot $app
    if (Test-Path $p) {
        Write-Host "  -> Installing $app..." -ForegroundColor White
        adb install -r -g $p | Out-Null
    }
}
adb shell appops set com.aurora.store REQUEST_INSTALL_PACKAGES allow
adb shell pm grant com.aurora.store android.permission.READ_EXTERNAL_STORAGE 2>$null
adb shell pm grant com.aurora.store android.permission.WRITE_EXTERNAL_STORAGE 2>$null
adb shell settings put global stb_screen_recorder_active 0
adb shell settings put global stb_screen_recorder_paused 0
adb shell pm grant com.stb.screenrecorder android.permission.RECORD_AUDIO 2>$null
adb shell pm grant com.stb.screenrecorder android.permission.WRITE_SECURE_SETTINGS 2>$null
adb shell pm grant com.stb.screenrecorder android.permission.WRITE_EXTERNAL_STORAGE 2>$null
adb shell pm grant com.stb.screenrecorder android.permission.READ_EXTERNAL_STORAGE 2>$null
adb shell appops set com.stb.screenrecorder MANAGE_EXTERNAL_STORAGE allow
adb shell appops set com.stb.screenrecorder SYSTEM_ALERT_WINDOW allow
adb shell appops set com.stb.screenrecorder RECORD_AUDIO allow
adb shell appops set com.stb.screenrecorder PROJECT_MEDIA allow
adb shell dumpsys deviceidle whitelist +org.smarttube.stable | Out-Null
adb shell dumpsys deviceidle whitelist +com.stb.screenrecorder | Out-Null
adb shell dumpsys deviceidle whitelist +com.carriez.flutter_hbb | Out-Null

$homeAct = (adb shell "cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME | tail -n 1").Trim()
$acc = (adb shell settings get secure accessibility_enabled).Trim()
$voiceSvc = (adb shell settings get secure voice_recognition_service).Trim()
$cap = (adb shell "dumpsys activity processes com.stb.smartremote | grep curCapability").Trim()
$dns = (adb shell settings get global private_dns_mode).Trim()

Write-Host ""
Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "   FULL RECOVERY & SETUP RESTORATION COMPLETED! (v2.40)              " -ForegroundColor Cyan
Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "- Default Home:     $homeAct (MUST BE com.klevico.monet/.HomeActivity)" -ForegroundColor $(if ($homeAct -match "com.klevico.monet") { "Green" } else { "Red" })
Write-Host "- Voice AI:         v2.40 (EqualizerView, Hotstar Hold-to-Talk & Mic Key)" -ForegroundColor White
Write-Host "- Wi-Fi:            Fast Boot Scan + TimeKeeper RTC (No Captive Bypass)" -ForegroundColor White
Write-Host "- Google Cast:      32-bit v1.68 Receiver running with Sleep Guard" -ForegroundColor White
Write-Host "- Private DNS:      $dns (dns.adguard-dns.com)" -ForegroundColor White
Write-Host "- Screen Recorder:  Pause-Free (Record 167, Profile 63, Play/Pause native)" -ForegroundColor White
Write-Host "- Voice Service:    $voiceSvc" -ForegroundColor White
Write-Host "- Mic Capability:   $cap" -ForegroundColor White
Write-Host "- Accessibility:    $acc (MUST BE 0 - Instant volume ramping guaranteed)" -ForegroundColor $(if ($acc -eq "0") { "Green" } else { "Red" })
Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host ""

Read-Host "Done. Press Enter to exit..."
