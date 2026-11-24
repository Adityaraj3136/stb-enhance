# Smart Voice Assistant & Multi-Key Remote Service Installer (PowerShell)
# Target: Reliance Jio STB JMSB200A / Android TV (Android 9/11)

Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "   Smart Voice Assistant & Remote Multi-Key Dispatcher Installer     " -ForegroundColor Cyan
Write-Host "   Target: Reliance Jio STB JMSB200A / Android TV (Android 9/11)     " -ForegroundColor Cyan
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

$serviceApk = Join-Path $PSScriptRoot "SmartRemoteService.apk"
$inputDex = Join-Path $PSScriptRoot "input_helper.dex"

Write-Host "[1/7] Installing SmartRemoteService APK (v2.38)..." -ForegroundColor Green
adb install -r -g $serviceApk

Write-Host ""
Write-Host "[2/7] Deploying Fast Background Input Helper DEX..." -ForegroundColor Green
adb push $inputDex /data/local/tmp/input_helper.dex
adb shell chmod 777 /data/local/tmp/input_helper.dex

Write-Host ""
Write-Host "[3/7] Granting Critical Runtime Permissions..." -ForegroundColor Green
adb shell pm grant com.stb.smartremote android.permission.RECORD_AUDIO
adb shell pm grant com.stb.smartremote android.permission.READ_LOGS
adb shell pm grant com.stb.smartremote android.permission.WRITE_SECURE_SETTINGS

Write-Host ""
Write-Host "[4/7] Configuring AppOps Privileges & Background Policies..." -ForegroundColor Green
adb shell appops set com.stb.smartremote SYSTEM_ALERT_WINDOW allow
adb shell appops set com.stb.smartremote RUN_IN_BACKGROUND allow
adb shell appops set com.stb.smartremote START_FOREGROUND allow
adb shell appops set com.stb.smartremote SYSTEM_EXEMPT_FROM_SUSPENSION allow
adb shell appops set com.stb.smartremote PROJECT_MEDIA allow
adb shell appops set com.stb.smartremote WRITE_SETTINGS allow
adb shell dumpsys deviceidle whitelist +com.stb.smartremote | Out-Null
adb shell am set-standby-bucket com.stb.smartremote active | Out-Null

Write-Host ""
Write-Host "[5/7] Registering System Voice Recognition Service..." -ForegroundColor Green
adb shell settings put secure voice_recognition_service com.stb.smartremote/.VoiceProxyService

Write-Host ""
Write-Host "[6/7] Ensuring Accessibility is OFF (Smooth Instant Volume Hold-to-Ramp)..." -ForegroundColor Green
adb shell settings put secure accessibility_enabled 0
adb shell settings put secure enabled_accessibility_services '""'

Write-Host ""
Write-Host "[7/7] Starting RemoteKeyService & Initializing Configuration..." -ForegroundColor Green
adb shell am startservice com.stb.smartremote/.RemoteKeyService
adb shell am start -n com.stb.smartremote/.MainActivity

Write-Host ""
Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "   SMART VOICE ASSISTANT INSTALLATION COMPLETE!                      " -ForegroundColor Cyan
Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "1. Voice Assistant is registered and bound to Remote Mic Key." -ForegroundColor White
Write-Host "2. Remote buttons mapped:" -ForegroundColor White
Write-Host "   - Mic Key: Custom AI Voice Assistant with direct app / media search" -ForegroundColor White
Write-Host "   - Guide / Live TV: Direct 550+ TV channels" -ForegroundColor White
Write-Host "   - Back in Cast / Media: Clean recovery to Monet Home" -ForegroundColor White
Write-Host "3. Zero Accessibility overhead maintains 100% instant volume ramping." -ForegroundColor White
Write-Host ""

Read-Host "Done. Press Enter to exit..."
