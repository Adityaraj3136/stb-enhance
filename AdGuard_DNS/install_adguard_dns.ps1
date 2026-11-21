# AdGuard Private DNS Manager Installer (PowerShell)
# Target: Reliance Jio STB JMSB200A / Android TV (Android 9+)

Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "   AdGuard Private DNS Manager (DoT Port 853) Installer              " -ForegroundColor Cyan
Write-Host "   Target: Reliance Jio STB JMSB200A / Android TV (Android 9+)       " -ForegroundColor Cyan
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

$apkPath = Join-Path $PSScriptRoot "AdGuardDNS.apk"

Write-Host "[1/2] Installing AdGuard DNS Manager APK (v2.2 Minimalist)..." -ForegroundColor Green
adb install -r $apkPath

Write-Host ""
Write-Host "[2/2] Granting WRITE_SECURE_SETTINGS permission..." -ForegroundColor Green
adb shell pm grant com.adguard.dnstoggle android.permission.WRITE_SECURE_SETTINGS

Write-Host ""
Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "   INSTALLATION COMPLETE!                                            " -ForegroundColor Cyan
Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "1. Sideloaded AdGuardDNS.apk successfully." -ForegroundColor White
Write-Host "2. Granted android.permission.WRITE_SECURE_SETTINGS." -ForegroundColor White
Write-Host "3. Launching AdGuard DNS on the TV screen now..." -ForegroundColor White
Write-Host ""

adb shell am start -n com.adguard.dnstoggle/.MainActivity

Read-Host "Done. Press Enter to exit..."
