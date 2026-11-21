# Google Cast & Cast Discovery Switch Installer (PowerShell)
# Target: Reliance Jio STB JMSB200A / Android TV (32-bit ARMv7)

Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "   Google Cast (Chromecast built-in) & Discovery Switch Installer    " -ForegroundColor Cyan
Write-Host "   Target: Reliance Jio STB JMSB200A / Android TV (32-bit ARMv7)     " -ForegroundColor Cyan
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

$castApk = Join-Path $PSScriptRoot "GoogleCast_v1.68.410410_armeabi-v7a.apk"
$toggleApk = Join-Path $PSScriptRoot "CastDiscoverySwitch.apk"

Write-Host "[1/3] Installing Google Cast Receiver v1.68 (32-bit ARMv7)..." -ForegroundColor Green
adb install -r $castApk

Write-Host ""
Write-Host "[2/3] Activating Cast Receiver Proxy Service..." -ForegroundColor Green
adb shell am startservice com.google.android.apps.mediashell/com.google.android.apps.cast.CastReceiverProxyService

Write-Host ""
Write-Host "[3/3] Installing Cast Discovery Switch App (v1.3)..." -ForegroundColor Green
adb install -r $toggleApk

Write-Host ""
Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "   INSTALLATION COMPLETE!                                            " -ForegroundColor Cyan
Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "1. Google Cast Receiver is active on ports 8008 (Eureka) and 8009 (TLS)." -ForegroundColor White
Write-Host "2. Open 'Google Cast' on your TV launcher to toggle discovery ON/OFF." -ForegroundColor White
Write-Host ""

if ($stbIp.Trim() -ne "") {
    Write-Host "Testing Eureka Discovery endpoint (http://${stbIp}:8008/setup/eureka_info)..." -ForegroundColor Yellow
    try {
        $res = Invoke-RestMethod -Uri "http://${stbIp}:8008/setup/eureka_info" -TimeoutSec 3
        Write-Host "Discovery Active! TV Name: $($res.name) (Build Revision: $($res.cast_build_revision))" -ForegroundColor Green
    } catch {
        Write-Host "Warning: Could not query Eureka endpoint directly (ensure TV is awake and connected to the same Wi-Fi)." -ForegroundColor Yellow
    }
}

Read-Host "Done. Press Enter to exit..."
