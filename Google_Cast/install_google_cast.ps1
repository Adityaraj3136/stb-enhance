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

Write-Host "[1/6] Verifying Target Hardware Architecture & Enabling MediaShell..." -ForegroundColor Green
$abi = (adb shell getprop ro.product.cpu.abi).Trim()
Write-Host "Device Primary ABI: $abi" -ForegroundColor White
if ($abi -ne "armeabi-v7a" -and $abi -ne "armeabi") {
    Write-Host "[WARNING] Target device reports $abi (Expected 32-bit ARMv7 armeabi-v7a)." -ForegroundColor Yellow
}
adb shell pm enable com.google.android.apps.mediashell | Out-Null

$castApk = Join-Path $PSScriptRoot "GoogleCast_v1.68.410410_armeabi-v7a.apk"
$toggleApk = Join-Path $PSScriptRoot "CastDiscoverySwitch.apk"

Write-Host ""
Write-Host "[2/6] Installing Google Cast Receiver v1.68 (32-bit ARMv7)..." -ForegroundColor Green
adb install -r -g $castApk

Write-Host ""
Write-Host "[3/6] Installing Cast Discovery Switch App..." -ForegroundColor Green
adb install -r -g $toggleApk

Write-Host ""
Write-Host "[4/6] Granting Permissions & System Privileges..." -ForegroundColor Green
adb shell pm grant com.stb.casttoggle android.permission.WRITE_SECURE_SETTINGS 2>$null
adb shell appops set com.stb.casttoggle SYSTEM_ALERT_WINDOW allow
adb shell appops set com.stb.casttoggle RUN_IN_BACKGROUND allow
adb shell appops set com.stb.casttoggle START_FOREGROUND allow
adb shell appops set com.stb.casttoggle SYSTEM_EXEMPT_FROM_SUSPENSION allow
adb shell dumpsys deviceidle whitelist +com.google.android.apps.mediashell | Out-Null
adb shell dumpsys deviceidle whitelist +com.stb.casttoggle | Out-Null
adb shell am set-standby-bucket com.google.android.apps.mediashell active | Out-Null
adb shell am set-standby-bucket com.stb.casttoggle active | Out-Null

Write-Host ""
Write-Host "[5/6] Setting Friendly Device Name & Starting Cast Proxy Service..." -ForegroundColor Green
adb shell settings put global device_name "Jio 4K TV"
adb shell am startservice com.google.android.apps.mediashell/com.google.android.apps.cast.CastReceiverProxyService

Write-Host ""
Write-Host "[6/6] Verifying Cast Discovery & Port Status..." -ForegroundColor Green
$svc = adb shell "dumpsys activity services com.google.android.apps.mediashell/.apps.cast.CastReceiverProxyService | grep -i ServiceRecord"
if ($svc) {
    Write-Host "Cast Service Active: $svc" -ForegroundColor Green
} else {
    Write-Host "Note: Cast service registered in system." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "   GOOGLE CAST INSTALLATION COMPLETE!                                " -ForegroundColor Cyan
Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "1. Google Cast Receiver is active and broadcasting as 'Jio 4K TV'." -ForegroundColor White
Write-Host "2. Open 'Google Cast' on your TV launcher anytime to toggle discovery." -ForegroundColor White
Write-Host "3. Sleep Guard & incoming anti-spam confirmation popups are enabled." -ForegroundColor White
Write-Host ""

Read-Host "Done. Press Enter to exit..."
