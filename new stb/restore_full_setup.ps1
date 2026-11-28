param(
    [string]$StbIp = ""
)

$ErrorActionPreference = "Continue"
$NewStbDir = $PSScriptRoot
$RootDir = Split-Path -Parent $PSScriptRoot

Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "   Reliance Jio STB (JMSD200A / JMSB200A) - Full Setup Recovery" -ForegroundColor Cyan
Write-Host "   Includes: Debloat, Monet Home, Google Cast, v2.50 Offline Voice AI" -ForegroundColor Cyan
Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host ""

if (-not (Get-Command adb -ErrorAction SilentlyContinue)) {
    Write-Host "[ERROR] 'adb' command not found in PATH!" -ForegroundColor Red
    exit 1
}

if ([string]::IsNullOrWhiteSpace($StbIp)) {
    $StbIp = Read-Host "Enter STB IP Address (leave blank if already connected via USB/Wi-Fi)"
}
if (-not [string]::IsNullOrWhiteSpace($StbIp)) {
    Write-Host "Connecting to ${StbIp}:5555..."
    adb connect "${StbIp}:5555"
}

adb devices

Write-Host "`n[PHASE 1/8] Disabling Carrier Telemetry, OTAs and Remote Exploits..." -ForegroundColor Yellow
adb shell settings put global ota_disable_automatic_update 1
adb shell settings put secure jio_software_update_download 0
$uninstallPhase1 = @(
    "com.jio.tr069client", "com.rjil.jio.stb.commandreceiver", "com.jio.httpupdate",
    "com.jio.usbupdate", "com.jio.stbadservice", "com.jio.appoptimizer",
    "com.rjil.podlogservice", "com.jio.adc.aka", "com.teamviewer.quicksupport.addon.jio_stb",
    "com.teamviewer.quicksupport.addon.jio", "com.jio.backgroundscheduler",
    "com.jio.jiosmartsecurityserver", "com.jiostb.inactivitytimer", "com.bluebank.resetservice"
)
foreach ($pkg in $uninstallPhase1) { adb shell pm uninstall -k --user 0 $pkg *>$null }

Write-Host "`n[PHASE 2/8] Removing and Freezing Carrier Bloatware and Preinstalled OTTs..." -ForegroundColor Yellow
$uninstallPhase2 = @(
    "com.jio.media.livetv", "com.jio.myhome.mediasharedmp", "com.jio.jiocall",
    "com.jio.jiocloudpc", "com.jio.media.jionewsstb", "com.jio.media.stb.ondemand.patchwall",
    "com.jiostb.jiogames", "com.aksys.jiogamepad", "com.discoveryplus.tv.jiotv",
    "com.etvwin.androidtv", "com.hoichoi.mitv", "com.jiotv.sonyliv",
    "com.suntv.sunnxt", "com.zee5.aosp", "com.amazon.amazonvideo.livingroom",
    "com.netflix.ninja", "com.netflix.partnertoken"
)
foreach ($pkg in $uninstallPhase2) { adb shell pm uninstall -k --user 0 $pkg *>$null }

$freezeAndSuspend = @(
    "com.jio.store", "com.jio.stb.catv", "com.jio.bioscopecontentservice",
    "com.jio.adc.embedded", "com.jio.smartmemorymanager", "com.jio.product.exploremyremote",
    "com.jio.stb.bot", "com.jio.screensaver"
)
foreach ($pkg in $freezeAndSuspend) {
    adb shell pm disable-user --user 0 $pkg *>$null
    adb shell pm suspend --user 0 $pkg *>$null
}
foreach ($pkg in @("com.jio.systemstats", "com.jio.stb.hotellauncher", "com.android.gallery3d", "com.android.camera2", "com.jio.yt")) {
    adb shell pm disable-user --user 0 $pkg *>$null
}

Write-Host "`n[PHASE 3/8] Removing Jio Launcher and Locking Monet Home..." -ForegroundColor Yellow
adb install -r -g (Join-Path $RootDir "MonetLauncher.apk")
adb shell am force-stop com.iwedia.ui.rjio.launcher.reliance *>$null
adb shell pm uninstall -k --user 0 com.iwedia.ui.rjio.launcher.reliance *>$null
adb shell pm disable-user --user 0 com.iwedia.ui.rjio.launcher.reliance *>$null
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
adb shell settings put secure enabled_notification_listeners "com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener:com.klevico.monet/com.klevico.monet.LauncherNotificationListenerService:com.stb.smartremote/com.stb.smartremote.MediaNotificationListener"
adb shell settings put global development_settings_enabled 1
adb shell settings put global adb_allowed_connection_time 0
adb shell am start -n com.klevico.monet/.HomeActivity

Write-Host "`n[PHASE 4/8] Enforcing Zero Accessibility for Instant Volume Ramping..." -ForegroundColor Yellow
adb shell settings put secure accessibility_enabled 0
adb shell "settings put secure enabled_accessibility_services ''"

Write-Host "`n[PHASE 5/8] Installing Google Cast Receiver and Discovery Switch..." -ForegroundColor Yellow
adb shell pm enable com.google.android.apps.mediashell *>$null
adb install -r -g (Join-Path $RootDir "Google_Cast\GoogleCast_v1.68.410410_armeabi-v7a.apk")
adb install -r -g (Join-Path $RootDir "Google_Cast\CastDiscoverySwitch.apk")
adb shell appops set com.stb.casttoggle SYSTEM_ALERT_WINDOW allow
adb shell appops set com.stb.casttoggle RUN_IN_BACKGROUND allow
adb shell appops set com.stb.casttoggle START_FOREGROUND allow
adb shell dumpsys deviceidle whitelist +com.google.android.apps.mediashell *>$null
adb shell dumpsys deviceidle whitelist +com.stb.casttoggle *>$null
adb shell am set-standby-bucket com.google.android.apps.mediashell active *>$null
adb shell am set-standby-bucket com.stb.casttoggle active *>$null
adb shell "settings put global device_name 'Jio 4K TV'"
adb shell am startservice com.google.android.apps.mediashell/com.google.android.apps.cast.CastReceiverProxyService

Write-Host "`n[PHASE 6/8] Installing SmartRemoteService v2.50 (Offline Vosk Voice AI)..." -ForegroundColor Yellow
adb install -r -g (Join-Path $NewStbDir "SmartRemoteService.apk")
adb push (Join-Path $RootDir "Voice_Assistant\input_helper.dex") /data/local/tmp/input_helper.dex
adb shell chmod 777 /data/local/tmp/input_helper.dex
adb shell pm grant com.stb.smartremote android.permission.RECORD_AUDIO
adb shell pm grant com.stb.smartremote android.permission.READ_LOGS
adb shell pm grant com.stb.smartremote android.permission.WRITE_SECURE_SETTINGS
adb shell pm grant com.stb.smartremote android.permission.READ_EXTERNAL_STORAGE
adb shell pm grant com.stb.smartremote android.permission.WRITE_EXTERNAL_STORAGE
foreach ($op in @("MANAGE_EXTERNAL_STORAGE", "SYSTEM_ALERT_WINDOW", "RUN_IN_BACKGROUND", "START_FOREGROUND", "PROJECT_MEDIA", "WRITE_SETTINGS", "RECORD_AUDIO", "TAKE_AUDIO_FOCUS", "WRITE_CLIPBOARD")) {
    adb shell appops set com.stb.smartremote $op allow
}
adb shell dumpsys deviceidle whitelist +com.stb.smartremote *>$null
adb shell am set-standby-bucket com.stb.smartremote active *>$null
adb shell pm enable com.jio.stb.remotediagnose *>$null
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
Start-Sleep -Seconds 2

Write-Host "`n[PHASE 7/8] Installing AdGuard Encrypted Private DNS (Port 853 DoT)..." -ForegroundColor Yellow
adb install -r -g (Join-Path $RootDir "AdGuard_DNS\AdGuardDNS.apk")
adb shell pm grant com.adguard.dnstoggle android.permission.WRITE_SECURE_SETTINGS
adb shell appops set com.adguard.dnstoggle SYSTEM_ALERT_WINDOW allow
adb shell appops set com.adguard.dnstoggle RUN_IN_BACKGROUND allow
adb shell dumpsys deviceidle whitelist +com.adguard.dnstoggle *>$null
adb shell settings put global private_dns_mode hostname
adb shell settings put global private_dns_specifier dns.adguard-dns.com

Write-Host "`n[PHASE 8/8] Installing Essential Apps..." -ForegroundColor Yellow
$optionalApks = @(
    @{ File = "smarttube.apk"; Whitelist = "org.smarttube.stable" },
    @{ File = "JTV-v2.0-beta.34.apk"; Whitelist = $null },
    @{ File = "castle.apk"; Whitelist = $null },
    @{ File = "AnExplorer.apk"; Whitelist = $null },
    @{ File = "VLC-Android-3.7.1-armeabi-v7a.apk"; Whitelist = $null },
    @{ File = "Fossify-Gallery.apk"; Whitelist = $null },
    @{ File = "SFTTV_122.apk"; Whitelist = $null },
    @{ File = "RustDesk-armv7.apk"; Whitelist = "com.carriez.flutter_hbb" }
)
foreach ($item in $optionalApks) {
    $path = Join-Path $RootDir $item.File
    if (Test-Path $path) {
        adb install -r -g $path
        if ($item.Whitelist) { adb shell dumpsys deviceidle whitelist "+$($item.Whitelist)" *>$null }
    }
}
$aurora = Join-Path $RootDir "Play_Store\AuroraStore.apk"
if (Test-Path $aurora) {
    adb install -r -g $aurora
    adb shell appops set com.aurora.store REQUEST_INSTALL_PACKAGES allow
}
$sr = Join-Path $RootDir "ScreenRecorder.apk"
if (Test-Path $sr) {
    adb install -r -g $sr
    adb shell settings put global stb_screen_recorder_active 0
    adb shell settings put global stb_screen_recorder_paused 0
    foreach ($op in @("MANAGE_EXTERNAL_STORAGE", "SYSTEM_ALERT_WINDOW", "RECORD_AUDIO", "PROJECT_MEDIA")) {
        adb shell appops set com.stb.screenrecorder $op allow
    }
    adb shell dumpsys deviceidle whitelist +com.stb.screenrecorder *>$null
}

Write-Host "`n=====================================================================" -ForegroundColor Green
Write-Host "   Verifying Live Restore State:" -ForegroundColor Green
Write-Host "---------------------------------------------------------------------"
$homeAct = (adb shell "cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME | tail -n 1")
$accEn = (adb shell settings get secure accessibility_enabled)
$voiceSvc = (adb shell settings get secure voice_recognition_service)
$cap = (adb shell "dumpsys activity processes com.stb.smartremote | grep curCapability")
$dnsMode = (adb shell settings get global private_dns_mode)
Write-Host " - Default Home Activity:  $homeAct"
Write-Host " - Accessibility Enabled:  $accEn"
Write-Host " - Voice Service:          $voiceSvc"
Write-Host " - SmartRemote Capability: $cap"
Write-Host " - Private DNS Mode:       $dnsMode"
Write-Host "=====================================================================" -ForegroundColor Green
