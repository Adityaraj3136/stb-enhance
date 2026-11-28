# Jio STB - Smart Voice Helper & SSO One-Click Setup PowerShell Script
# Created by Sparky
# DISCLAIMER: For personal/educational use only. Do not misuse.
# Do not modify or redistribute without permission from the owner (Sparky).
$ErrorActionPreference = "Continue"

Write-Host "===============================================================================" -ForegroundColor Cyan
Write-Host "    JIO STB SMART VOICE HELPER & CARRIER UNLOCK - ALL-IN-ONE INSTALLER" -ForegroundColor Cyan
Write-Host "    Target: Reliance Jio STB (JMSB200A / JMSD200A) - Android TV 9 / 11" -ForegroundColor Cyan
Write-Host "    Created by Sparky" -ForegroundColor Yellow
Write-Host "    DISCLAIMER: Do not misuse. Do not modify without permission from owner." -ForegroundColor DarkYellow
Write-Host "===============================================================================" -ForegroundColor Cyan
Write-Host ""

$adbCmd = Get-Command adb -ErrorAction SilentlyContinue
if (-not $adbCmd) {
    Write-Host "[ERROR] 'adb' command not found in your system PATH!" -ForegroundColor Red
    Write-Host "Please install Android platform-tools or add adb.exe to your PATH."
    Read-Host "Press ENTER to exit..."
    exit 1
}

$stbIp = Read-Host "Enter STB IP Address (leave blank if already connected via Wi-Fi/USB)"
if ($stbIp -and $stbIp.Trim() -ne "") {
    Write-Host "Connecting to ${stbIp}:5555..." -ForegroundColor Yellow
    adb connect "${stbIp}:5555"
}

Write-Host "`nChecking connected ADB devices:" -ForegroundColor Yellow
adb devices

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

Write-Host "`n[1/8] Checking factory Jio Voice & SSO components..." -ForegroundColor Green
$ssoPath = adb shell pm path com.media.jio.sso.stb
if (-not $ssoPath -or $ssoPath -notmatch "package:") {
    $ssoApk = Join-Path $scriptDir "apks\jio_sso_base.apk"
    if (Test-Path $ssoApk) {
        Write-Host "Installing missing Jio SSO base package..." -ForegroundColor Yellow
        adb install -r -g $ssoApk
    }
}

$vaApk = Join-Path $scriptDir "apks\voiceassist_base.apk"
if (Test-Path $vaApk) {
    Write-Host "Installing/Updating Jio Voice Assistant base package (v4.2.0.1)..." -ForegroundColor Yellow
    adb install -r -g $vaApk | Out-Null
}

Write-Host "`n[2/8] Restoring Saved Jio SSO Login Session (Cookies & Tokens)..." -ForegroundColor Green
$backupAb = Join-Path $scriptDir "sso_backup.ab"
if (Test-Path $backupAb) {
    Write-Host "Initiating automatic SSO session restore..." -ForegroundColor Yellow
    Start-Process -FilePath "adb" -ArgumentList "restore `"$backupAb`"" -NoNewWindow
    Start-Sleep -Seconds 2
    adb shell input tap 1440 1032
    Write-Host "[OK] Auto-confirmed 'RESTORE MY DATA' on TV screen." -ForegroundColor Green
} else {
    Write-Host "[SKIP] No sso_backup.ab found." -ForegroundColor DarkGray
}

Write-Host "`n[3/8] Installing SmartRemoteService v2.67 (Voice Helper)..." -ForegroundColor Green
$smartRemoteApk = Join-Path $scriptDir "SmartRemoteService.apk"
adb install -r -g $smartRemoteApk

Write-Host "`n[4/8] Deploying Fast Background Input Helper DEX..." -ForegroundColor Green
$inputHelper = Join-Path $scriptDir "input_helper.dex"
if (Test-Path $inputHelper) {
    adb push $inputHelper /data/local/tmp/input_helper.dex
    adb shell chmod 777 /data/local/tmp/input_helper.dex
    Write-Host "[OK] Input helper deployed." -ForegroundColor Green
}

Write-Host "`n[5/8] Granting Critical Runtime & AppOps Permissions..." -ForegroundColor Green
adb shell pm grant com.stb.smartremote android.permission.RECORD_AUDIO
adb shell pm grant com.stb.smartremote android.permission.READ_LOGS
adb shell pm grant com.stb.smartremote android.permission.WRITE_SECURE_SETTINGS
adb shell pm grant com.stb.smartremote android.permission.READ_EXTERNAL_STORAGE 2>$null
adb shell pm grant com.stb.smartremote android.permission.WRITE_EXTERNAL_STORAGE 2>$null

adb shell appops set com.stb.smartremote SYSTEM_ALERT_WINDOW allow
adb shell appops set com.stb.smartremote MANAGE_EXTERNAL_STORAGE allow
adb shell appops set com.stb.smartremote RUN_IN_BACKGROUND allow
adb shell appops set com.stb.smartremote START_FOREGROUND allow
adb shell appops set com.stb.smartremote PROJECT_MEDIA allow
adb shell appops set com.stb.smartremote WRITE_SETTINGS allow
adb shell appops set com.stb.smartremote RECORD_AUDIO allow
adb shell appops set com.stb.smartremote TAKE_AUDIO_FOCUS allow
adb shell appops set com.stb.smartremote WRITE_CLIPBOARD allow

adb shell dumpsys deviceidle whitelist +com.stb.smartremote | Out-Null
adb shell am set-standby-bucket com.stb.smartremote active | Out-Null

Write-Host "`n[6/8] Anchoring Voice Recognition to Jio Backend & Unblocking Carrier Keys..." -ForegroundColor Green
adb shell settings put secure voice_recognition_service com.android.app.jio.voiceassist/com.android.app.jio.voiceassist.voice.VoiceService.VoiceServiceWrapper
adb shell settings delete secure jio_key_block | Out-Null
adb shell settings delete secure jio_block_activity | Out-Null
adb shell settings put global wifi_scan_always_enabled 1
adb shell settings put global wifi_scan_throttle_enabled 0
adb shell settings put global wifi_wakeup_enabled 1
adb shell settings put global wifi_sleep_policy 2

Write-Host "`n[7/8] Ensuring Accessibility is OFF (Zero Latency Volume Ramping)..." -ForegroundColor Green
adb shell settings put secure accessibility_enabled 0
adb shell settings delete secure enabled_accessibility_services | Out-Null

Write-Host "`n[8/8] Starting Voice Helper Remote Services..." -ForegroundColor Green
adb shell am startservice -n com.stb.smartremote/.RemoteKeyService
adb shell am start -n com.stb.smartremote/.MainActivity | Out-Null

Write-Host "`n===============================================================================" -ForegroundColor Cyan
Write-Host "    INSTALLATION COMPLETE! SMART VOICE HELPER IS READY!" -ForegroundColor Green
Write-Host "===============================================================================" -ForegroundColor Cyan
Write-Host "  Features Enabled:" -ForegroundColor White
Write-Host "   - Remote Mic Button: Launches Voice Helper with live EqualizerView." -ForegroundColor Gray
Write-Host "   - Speech Backend: Uses your logged-in Jio SSO session with instant VAD." -ForegroundColor Gray
Write-Host "   - App Voice Search: In-app typing into SmartTube, Hotstar, Castle, JTV, etc." -ForegroundColor Gray
Write-Host "   - Voice Commands: Hindi + English + Hinglish app launching & controls." -ForegroundColor Gray
Write-Host "   - Smooth Volume: Zero accessibility overhead maintains instant volume ramp." -ForegroundColor Gray
Write-Host ""
Read-Host "Press ENTER to exit..."
