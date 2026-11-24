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

Write-Host "[1/4] Installing AdGuard DNS Manager APK (v2.2 Minimalist)..." -ForegroundColor Green
adb install -r -g $apkPath

Write-Host ""
Write-Host "[2/4] Granting WRITE_SECURE_SETTINGS & AppOps Permissions..." -ForegroundColor Green
adb shell pm grant com.adguard.dnstoggle android.permission.WRITE_SECURE_SETTINGS
adb shell appops set com.adguard.dnstoggle SYSTEM_ALERT_WINDOW allow
adb shell appops set com.adguard.dnstoggle RUN_IN_BACKGROUND allow
adb shell dumpsys deviceidle whitelist +com.adguard.dnstoggle | Out-Null

Write-Host ""
Write-Host "[3/4] Activating Encrypted DNS-over-TLS (dns.adguard-dns.com)..." -ForegroundColor Green
adb shell settings put global private_dns_mode hostname
adb shell settings put global private_dns_specifier dns.adguard-dns.com

Write-Host ""
Write-Host "[4/4] Verifying System DNS State..." -ForegroundColor Green
$mode = (adb shell settings get global private_dns_mode).Trim()
$spec = (adb shell settings get global private_dns_specifier).Trim()
Write-Host "Private DNS Mode: $mode" -ForegroundColor White
Write-Host "DNS Specifier:    $spec" -ForegroundColor White

Write-Host ""
Write-Host "Launching AdGuard DNS UI on TV..." -ForegroundColor Yellow
adb shell am start -n com.adguard.dnstoggle/.MainActivity

Write-Host ""
Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "   ADGUARD DNS INSTALLATION COMPLETE!                                " -ForegroundColor Cyan
Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "1. Private DNS is active using encrypted DNS-over-TLS (Port 853)." -ForegroundColor White
Write-Host "2. Ads, telemetry, and tracking queries are filtered box-wide." -ForegroundColor White
Write-Host "3. Open 'AdGuard DNS' on your TV launcher to switch DNS providers." -ForegroundColor White
Write-Host ""

Read-Host "Done. Press Enter to exit..."
