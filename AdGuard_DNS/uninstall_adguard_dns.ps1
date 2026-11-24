# AdGuard Private DNS Manager Uninstaller (PowerShell)

Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "   AdGuard Private DNS Manager Uninstaller                           " -ForegroundColor Cyan
Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host ""

$stbIp = Read-Host "Enter STB IP Address (leave blank if already connected)"
if ($stbIp.Trim() -ne "") {
    adb connect "$($stbIp):5555"
}

Write-Host "[1/2] Reverting Private DNS to OFF (System Default)..." -ForegroundColor Yellow
adb shell settings put global private_dns_mode off
adb shell settings delete global private_dns_specifier

Write-Host "[2/2] Uninstalling AdGuard DNS Manager APK..." -ForegroundColor Yellow
adb shell pm uninstall com.adguard.dnstoggle

Write-Host ""
Write-Host "AdGuard DNS uninstalled and DNS reverted to stock successfully." -ForegroundColor Green
Read-Host "Press Enter to exit..."
