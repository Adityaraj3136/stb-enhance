# Google Play Store Client (Aurora Store) Uninstaller (PowerShell)

Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "   Google Play Store Client (Aurora Store) Uninstaller               " -ForegroundColor Cyan
Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host ""

$stbIp = Read-Host "Enter STB IP Address (leave blank if already connected)"
if ($stbIp.Trim() -ne "") {
    adb connect "$($stbIp):5555"
}

Write-Host "Uninstalling Aurora Play Store Client..." -ForegroundColor Yellow
adb shell pm uninstall com.aurora.store

Write-Host ""
Write-Host "Aurora Store uninstalled successfully." -ForegroundColor Green
Read-Host "Press Enter to exit..."
