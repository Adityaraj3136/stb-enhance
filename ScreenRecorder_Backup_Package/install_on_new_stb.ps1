# Jio STB Screen Recorder - New STB PowerShell Installer
[CmdletBinding()]
param(
    [string]$DeviceIp = ""
)

Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "      Jio STB Screen Recorder - New STB Automated Installer" -ForegroundColor Cyan
Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host ""

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$ApkDir = Join-Path $ScriptDir "APKs"

# 1. Prompt for IP if not passed
if (-not $DeviceIp) {
    $DeviceIp = Read-Host "Enter target STB IP address (or press ENTER if already connected via ADB/USB)"
}

$AdbArgs = @()
if ($DeviceIp.Trim()) {
    Write-Host "[*] Connecting to STB at $($DeviceIp.Trim()):5555..." -ForegroundColor Yellow
    & adb connect "$($DeviceIp.Trim()):5555"
    $AdbArgs = @("-s", "$($DeviceIp.Trim()):5555")
} else {
    Write-Host "[*] Using default connected ADB device..." -ForegroundColor Yellow
}

Write-Host "`n[*] Checking connected ADB devices:" -ForegroundColor Yellow
& adb devices

# 2. Check APK existence
$ScreenRecorderApk = Join-Path $ApkDir "ScreenRecorder.apk"
$SmartRemoteApk = Join-Path $ApkDir "SmartRemoteService.apk"

if (-not (Test-Path $ScreenRecorderApk)) {
    Write-Error "ScreenRecorder.apk not found in $ApkDir!"
    return
}
if (-not (Test-Path $SmartRemoteApk)) {
    Write-Error "SmartRemoteService.apk not found in $ApkDir!"
    return
}

# 3. Install APKs
Write-Host "`n[*] Installing ScreenRecorder.apk..." -ForegroundColor Green
& adb @AdbArgs install -r -d $ScreenRecorderApk
if ($LASTEXITCODE -ne 0) {
    Write-Error "Failed to install ScreenRecorder.apk"
    return
}

Write-Host "`n[*] Installing SmartRemoteService.apk..." -ForegroundColor Green
& adb @AdbArgs install -r -d $SmartRemoteApk
if ($LASTEXITCODE -ne 0) {
    Write-Error "Failed to install SmartRemoteService.apk"
    return
}

# 4. Grant Permissions for ScreenRecorder
Write-Host "`n[*] Granting permissions for ScreenRecorder..." -ForegroundColor Yellow
& adb @AdbArgs shell "pm grant com.stb.screenrecorder android.permission.RECORD_AUDIO"
& adb @AdbArgs shell "pm grant com.stb.screenrecorder android.permission.WRITE_SECURE_SETTINGS"
& adb @AdbArgs shell "pm grant com.stb.screenrecorder android.permission.WRITE_EXTERNAL_STORAGE"
& adb @AdbArgs shell "pm grant com.stb.screenrecorder android.permission.READ_EXTERNAL_STORAGE"
& adb @AdbArgs shell "cmd appops set com.stb.screenrecorder MANAGE_EXTERNAL_STORAGE allow"
& adb @AdbArgs shell "cmd appops set com.stb.screenrecorder SYSTEM_ALERT_WINDOW allow"
& adb @AdbArgs shell "cmd appops set com.stb.screenrecorder RECORD_AUDIO allow"
& adb @AdbArgs shell "cmd appops set com.stb.screenrecorder PROJECT_MEDIA allow"

# 5. Grant Permissions & AppOps for SmartRemoteService (v2.40)
Write-Host "`n[*] Granting permissions for SmartRemoteService..." -ForegroundColor Yellow
& adb @AdbArgs shell "pm grant com.stb.smartremote android.permission.RECORD_AUDIO"
& adb @AdbArgs shell "pm grant com.stb.smartremote android.permission.WRITE_SECURE_SETTINGS"
& adb @AdbArgs shell "pm grant com.stb.smartremote android.permission.READ_LOGS"
& adb @AdbArgs shell "cmd appops set com.stb.smartremote SYSTEM_ALERT_WINDOW allow"
& adb @AdbArgs shell "cmd appops set com.stb.smartremote RUN_IN_BACKGROUND allow"
& adb @AdbArgs shell "cmd appops set com.stb.smartremote START_FOREGROUND allow"
& adb @AdbArgs shell "cmd appops set com.stb.smartremote SYSTEM_EXEMPT_FROM_SUSPENSION allow"
& adb @AdbArgs shell "cmd appops set com.stb.smartremote PROJECT_MEDIA allow"
& adb @AdbArgs shell "cmd appops set com.stb.smartremote RECORD_AUDIO allow"
& adb @AdbArgs shell "cmd appops set com.stb.smartremote TAKE_AUDIO_FOCUS allow"
& adb @AdbArgs shell "cmd appops set com.stb.smartremote WRITE_CLIPBOARD allow"
& adb @AdbArgs shell "dumpsys deviceidle whitelist +com.stb.smartremote" | Out-Null
& adb @AdbArgs shell "am set-standby-bucket com.stb.smartremote active" | Out-Null

# 6. Global & Voice Settings
Write-Host "`n[*] Initializing Global & Voice Settings..." -ForegroundColor Yellow
& adb @AdbArgs shell "settings put global stb_screen_recorder_active 0"
& adb @AdbArgs shell "settings put global stb_screen_recorder_paused 0"
& adb @AdbArgs shell "settings put secure voice_recognition_service com.stb.smartremote/.VoiceProxyService"
& adb @AdbArgs shell "settings put secure accessibility_enabled 0"
& adb @AdbArgs shell "settings put secure enabled_accessibility_services '\"\"'"

# 7. Start SmartRemoteService via MainActivity (grants Android 11 foreground mic capability --M)
Write-Host "`n[*] Starting SmartRemoteService with foreground mic capability..." -ForegroundColor Green
& adb @AdbArgs shell "am force-stop com.stb.smartremote"
& adb @AdbArgs shell "am start -n com.stb.smartremote/.MainActivity"
Start-Sleep -Seconds 2

# 8. Check Safety Invariants
Write-Host "`n=====================================================================" -ForegroundColor Cyan
Write-Host "[*] Verifying System Safety Invariants:" -ForegroundColor Cyan
Write-Host "---------------------------------------------------------------------" -ForegroundColor Cyan
$acc = (& adb @AdbArgs shell "settings get secure accessibility_enabled").Trim()
Write-Host "    accessibility_enabled: $acc  (MUST BE 0)" -ForegroundColor $(if ($acc -eq "0") { "Green" } else { "Red" })

$inputFilter = & adb @AdbArgs shell "dumpsys input | grep InputFilterEnabled"
Write-Host "    $($inputFilter.Trim()) (MUST BE false)" -ForegroundColor $(if ($inputFilter -match "false") { "Green" } else { "Red" })

$cap = (& adb @AdbArgs shell "dumpsys activity processes com.stb.smartremote | grep curCapability").Trim()
Write-Host "    $cap (MUST BE --M)" -ForegroundColor $(if ($cap -match "--M") { "Green" } else { "Yellow" })
Write-Host "=====================================================================" -ForegroundColor Cyan

# 9. Launch ScreenRecorder UI
Write-Host "`n[SUCCESS] Setup completed successfully (v2.40)!" -ForegroundColor Green
Write-Host "`nRemote Control Shortcut Summary:" -ForegroundColor Yellow
Write-Host "  * RECORD (scanCode 167) / 'R':  Start / Stop Screen Recording"
Write-Host "  * PROFILE (scanCode 63) / 'M':  Toggle Audio Mode during recording:"
Write-Host "      - RED Dot / Text:   Mode 0 - Internal Sound Only (A2DP Hi-Fi Playback)" -ForegroundColor Red
Write-Host "      - GREEN Dot / Text: Mode 1 - Bluetooth Mic + Internal in Recording" -ForegroundColor Green
Write-Host "  * PLAY/PAUSE (scanCode 164):    Untouched for native media playback"
Write-Host "  * MIC / VOICE (scanCode 217):   System & In-App Voice Assistant"
Write-Host ""

& adb @AdbArgs shell "am start -n com.stb.screenrecorder/.MainActivity"
Write-Host "ScreenRecorder opened on TV screen.`n" -ForegroundColor Green
