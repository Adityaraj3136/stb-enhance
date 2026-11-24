# Google Play Store (Aurora Store TV Client) Installer (PowerShell)

Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "   Google Play Store Client (Aurora Store Leanback TV) Installer     " -ForegroundColor Cyan
Write-Host "   Target: Reliance Jio STB (JMSB200A) / Android TV (Android 9/11)   " -ForegroundColor Cyan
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

$storeApk = Join-Path $PSScriptRoot "AuroraStore.apk"

Write-Host "[1/3] Sideloading Aurora Play Store Client APK..." -ForegroundColor Green
adb install -r -g $storeApk

Write-Host ""
Write-Host "[2/3] Granting Package Installation & Storage Permissions..." -ForegroundColor Green
adb shell appops set com.aurora.store REQUEST_INSTALL_PACKAGES allow
adb shell pm grant com.aurora.store android.permission.READ_EXTERNAL_STORAGE 2>$null
adb shell pm grant com.aurora.store android.permission.WRITE_EXTERNAL_STORAGE 2>$null

Write-Host ""
Write-Host "[3/3] Launching Play Store Client on TV..." -ForegroundColor Green
adb shell am start -n com.aurora.store/.ComposeActivity

Write-Host ""
Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "   GOOGLE PLAY STORE INSTALLATION COMPLETE!                          " -ForegroundColor Cyan
Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "1. Open Aurora Store on your TV launcher." -ForegroundColor White
Write-Host "2. Select 'Anonymous' (or log in with your personal Google account)." -ForegroundColor White
Write-Host "3. Search, download, and install any app directly from Google Play." -ForegroundColor White
Write-Host ""

Read-Host "Done. Press Enter to exit..."
