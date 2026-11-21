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

# 5. Grant Permissions for SmartRemoteService
Write-Host "`n[*] Granting permissions for SmartRemoteService..." -ForegroundColor Yellow
& adb @AdbArgs shell "pm grant com.stb.smartremote android.permission.WRITE_SECURE_SETTINGS"
& adb @AdbArgs shell "pm grant com.stb.smartremote android.permission.READ_LOGS"
& adb @AdbArgs shell "cmd appops set com.stb.smartremote SYSTEM_ALERT_WINDOW allow"

# 6. Global Settings
Write-Host "`n[*] Initializing Global Settings..." -ForegroundColor Yellow
& adb @AdbArgs shell "settings put global stb_screen_recorder_active 0"
& adb @AdbArgs shell "settings put global stb_screen_recorder_paused 0"

# 7. Start SmartRemoteService
Write-Host "`n[*] Starting SmartRemoteService foreground service..." -ForegroundColor Green
& adb @AdbArgs shell "am force-stop com.stb.smartremote"
& adb @AdbArgs shell "am start-foreground-service -n com.stb.smartremote/.RemoteKeyService"

# 8. Check Safety Invariants
Write-Host "`n=====================================================================" -ForegroundColor Cyan
Write-Host "[*] Verifying System Safety Invariants:" -ForegroundColor Cyan
Write-Host "---------------------------------------------------------------------" -ForegroundColor Cyan
$acc = (& adb @AdbArgs shell "settings get secure accessibility_enabled").Trim()
Write-Host "    accessibility_enabled: $acc  (MUST BE 0)" -ForegroundColor $(if ($acc -eq "0") { "Green" } else { "Red" })

$inputFilter = & adb @AdbArgs shell "dumpsys input | grep InputFilterEnabled"
Write-Host "    $($inputFilter.Trim()) (MUST BE false)" -ForegroundColor $(if ($inputFilter -match "false") { "Green" } else { "Red" })
Write-Host "=====================================================================" -ForegroundColor Cyan

# 9. Launch ScreenRecorder UI
Write-Host "`n[SUCCESS] Setup completed successfully!" -ForegroundColor Green
Write-Host "`nRemote Control Shortcut Summary:" -ForegroundColor Yellow
Write-Host "  * RECORD (scanCode 167) / 'R': Start / Stop Screen Recording"
Write-Host "  * PLAY/PAUSE (scanCode 164):   Pause / Resume Screen Recording"
Write-Host "  * MIC (scanCode 217) / 'M':    Toggle Audio Mode during recording:"
Write-Host "      - RED Dot / Text:   Mode 0 - Internal Sound Only (A2DP Hi-Fi Playback)" -ForegroundColor Red
Write-Host "      - GREEN Dot / Text: Mode 1 - Bluetooth Mic + Internal in Recording" -ForegroundColor Green
Write-Host ""

& adb @AdbArgs shell "am start -n com.stb.screenrecorder/.MainActivity"
Write-Host "ScreenRecorder opened on TV screen.`n" -ForegroundColor Green
