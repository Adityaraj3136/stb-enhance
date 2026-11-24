# Smart Voice Assistant Uninstaller (PowerShell)

Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "   Smart Voice Assistant Uninstaller                                 " -ForegroundColor Cyan
Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host ""

$stbIp = Read-Host "Enter STB IP Address (leave blank if already connected)"
if ($stbIp.Trim() -ne "") {
    adb connect "$($stbIp):5555"
}

Write-Host "[1/3] Stopping Voice & RemoteKeyService..." -ForegroundColor Yellow
adb shell am force-stop com.stb.smartremote

Write-Host "[2/3] Resetting System Voice Recognition Service..." -ForegroundColor Yellow
adb shell settings delete secure voice_recognition_service

Write-Host "[3/3] Uninstalling SmartRemoteService APK..." -ForegroundColor Yellow
adb shell pm uninstall com.stb.smartremote
adb shell rm -f /data/local/tmp/input_helper.dex

Write-Host ""
Write-Host "Voice Assistant uninstalled successfully." -ForegroundColor Green
Read-Host "Press Enter to exit..."
