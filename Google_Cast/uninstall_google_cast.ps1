# Google Cast & Cast Discovery Switch Uninstaller (PowerShell)

Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "   Google Cast & Cast Discovery Switch Uninstaller                   " -ForegroundColor Cyan
Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host ""

$stbIp = Read-Host "Enter STB IP Address (leave blank if already connected)"
if ($stbIp.Trim() -ne "") {
    adb connect "$($stbIp):5555"
}

Write-Host "[1/3] Stopping Cast Services..." -ForegroundColor Yellow
adb shell am force-stop com.google.android.apps.mediashell
adb shell am force-stop com.stb.casttoggle

Write-Host "[2/3] Uninstalling Cast Discovery Switch App..." -ForegroundColor Yellow
adb shell pm uninstall com.stb.casttoggle

Write-Host "[3/3] Reverting Google Cast Receiver to factory stub..." -ForegroundColor Yellow
adb shell pm uninstall com.google.android.apps.mediashell
adb shell cmd package install-existing --user 0 com.google.android.apps.mediashell
adb shell pm enable com.google.android.apps.mediashell

Write-Host ""
Write-Host "Google Cast uninstalled and reverted to factory stub successfully." -ForegroundColor Green
Read-Host "Press Enter to exit..."
