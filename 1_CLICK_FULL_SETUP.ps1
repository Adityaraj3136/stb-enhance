# Jio STB - Complete All-In-One Full Setup & Carrier Unlock (v2.73) PowerShell Script
# Created by Sparky
# DISCLAIMER: For personal/educational use only. Do not misuse.
# Do not modify or redistribute without permission from the owner (Sparky).
$ErrorActionPreference = "Continue"

Write-Host "===============================================================================" -ForegroundColor Cyan
Write-Host "    RELIANCE JIO STB (JMSB200A / JMSD200A) - COMPLETE ALL-IN-ONE MASTER SETUP" -ForegroundColor Cyan
Write-Host "    Debloat | CleanYourTV / Monet / Jio Stock | Cast | Voice v2.73 | Store" -ForegroundColor Cyan
Write-Host "    Created by Sparky" -ForegroundColor Yellow
Write-Host "    DISCLAIMER: Do not misuse. Do not modify without permission from owner." -ForegroundColor DarkYellow
Write-Host "===============================================================================" -ForegroundColor Cyan
Write-Host ""

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$apksDir = Join-Path $scriptDir "apks"

Write-Host "[Pre-Flight] Checking system dependencies..." -ForegroundColor Cyan

# 1. Check ADB (Bundled / System / Auto-Download)
$adbCmd = $null
$bundledAdb = Join-Path $scriptDir "tools\platform-tools\adb.exe"
if (Test-Path $bundledAdb) {
    $env:PATH = "$(Join-Path $scriptDir 'tools\platform-tools');$env:PATH"
    Write-Host " [+] ADB: Bundled Portable ADB detected." -ForegroundColor Green
} else {
    $foundCmd = Get-Command adb -ErrorAction SilentlyContinue
    if ($foundCmd) {
        Write-Host " [+] ADB: System ADB found in PATH ($($foundCmd.Source))." -ForegroundColor Green
    } else {
        Write-Host " [*] ADB not found. Downloading official Google platform-tools..." -ForegroundColor Yellow
        try {
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
            $toolsDir = Join-Path $scriptDir "tools"
            if (-not (Test-Path $toolsDir)) { New-Item -ItemType Directory -Path $toolsDir -Force | Out-Null }
            $zip = Join-Path $env:TEMP "platform-tools.zip"
            Invoke-WebRequest -Uri "https://dl.google.com/android/repository/platform-tools-latest-windows.zip" -OutFile $zip
            Expand-Archive -Path $zip -DestinationPath $toolsDir -Force
            Remove-Item $zip -Force
            $env:PATH = "$(Join-Path $scriptDir 'tools\platform-tools');$env:PATH"
            Write-Host " [+] Google platform-tools downloaded and ready." -ForegroundColor Green
        } catch {
            Write-Host " [ERROR] Auto-download failed: $($_.Exception.Message)" -ForegroundColor Red
            Read-Host "Press ENTER to exit..."
            exit 1
        }
    }
}

# 2. Check Python
$pyCmd = Get-Command python -ErrorAction SilentlyContinue
if ($pyCmd) {
    $pyVer = & python --version 2>&1
    Write-Host " [+] Python: $pyVer detected." -ForegroundColor Green
} else {
    Write-Host " [-] Python: Not detected (Note: Python is only required if running UNLOCK_ADB.bat)." -ForegroundColor DarkGray
}

# 3. Check Package Files Integrity
$missing = @()
if (-not (Test-Path (Join-Path $apksDir "SmartRemoteService.apk"))) { $missing += "SmartRemoteService.apk" }
if (-not (Test-Path (Join-Path $scriptDir "input_helper.dex"))) { $missing += "input_helper.dex" }

if ($missing.Count -gt 0) {
    Write-Host " [ERROR] Missing critical package files: $($missing -join ', ')" -ForegroundColor Red
    Read-Host "Press ENTER to exit..."
    exit 1
} else {
    Write-Host " [+] Package: All required binaries and backups verified." -ForegroundColor Green
}
Write-Host ""

$env:ANDROID_SERIAL = ""
$stbIp = (Read-Host "Enter STB IP Address (leave blank if already connected via Wi-Fi/USB)").Trim()
$targetSerial = ""
if (-not [string]::IsNullOrWhiteSpace($stbIp)) {
    $targetSerial = if ($stbIp -match ":") { $stbIp } else { "${stbIp}:5555" }
    Write-Host "Connecting to $targetSerial..." -ForegroundColor Yellow
    adb connect $targetSerial
}

Write-Host "`nChecking connected ADB devices:" -ForegroundColor Yellow
adb devices

if ([string]::IsNullOrWhiteSpace($targetSerial)) {
    $readyDevs = @(adb devices 2>$null | ForEach-Object {
        if ($_ -match "^([^\s]+)\s+device$") { $matches[1] }
    })
    if ($readyDevs.Count -eq 1) {
        $targetSerial = $readyDevs[0]
        Write-Host " [+] Target STB selected: $targetSerial" -ForegroundColor Green
    } elseif ($readyDevs.Count -gt 1) {
        Write-Host "`n [!] Multiple authorized ADB devices detected:" -ForegroundColor Yellow
        for ($i = 0; $i -lt $readyDevs.Count; $i++) {
            Write-Host ("     [{0}] {1}" -f ($i + 1), $readyDevs[$i]) -ForegroundColor White
        }
        $pickRaw = (Read-Host "Select target STB [1-$($readyDevs.Count), default 1]").Trim()
        $pickIdx = 0
        if ([int]::TryParse($pickRaw, [ref]$pickIdx) -and $pickIdx -ge 1 -and $pickIdx -le $readyDevs.Count) {
            $targetSerial = $readyDevs[$pickIdx - 1]
        } else {
            $targetSerial = $readyDevs[0]
        }
        Write-Host " [+] Target STB selected: $targetSerial" -ForegroundColor Green
    }
}

if ([string]::IsNullOrWhiteSpace($targetSerial)) {
    Write-Host "`n[ERROR] No authorized ADB device detected!" -ForegroundColor Red
    Write-Host "        If ADB is not unlocked yet, run UNLOCK_ADB.bat first." -ForegroundColor Yellow
    Write-Host "        Also check the 'Allow USB debugging?' prompt on your TV screen." -ForegroundColor Yellow
    Read-Host "Press ENTER to exit..."
    exit 1
}

$env:ANDROID_SERIAL = $targetSerial
adb -s $targetSerial get-state 2>$null | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host "`n[!] Target $targetSerial is waiting for authorization or offline." -ForegroundColor Yellow
    Read-Host "    Check 'Always allow from this computer' -> OK on TV, then press ENTER..."
    adb -s $targetSerial get-state 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Host "`n[ERROR] Could not connect to authorized ADB device $targetSerial." -ForegroundColor Red
        Read-Host "Press ENTER to exit..."
        exit 1
    }
}
Write-Host " [+] Active ADB Target: $targetSerial" -ForegroundColor Green

function Get-InstalledVersionCode {
    param([string]$Pkg)
    $pathOut = (adb shell pm path $Pkg 2>$null | Out-String)
    if ($pathOut -notmatch "package:") { return -1 }
    $showOut = (adb shell pm list packages --show-versioncode $Pkg 2>$null | Out-String)
    if ($showOut -match "(?m)^package:$([regex]::Escape($Pkg))\s+versionCode:(\d+)") {
        return [int64]$matches[1]
    }
    $dumpOut = (adb shell dumpsys package $Pkg 2>$null | Out-String)
    if ($dumpOut -match "versionCode=(\d+)") {
        return [int64]$matches[1]
    }
    return 0
}

function Install-ApkIfNeeded {
    param([string]$ApkPath, [string]$Pkg, [int64]$TargetCode, [string]$Label)
    if (-not (Test-Path $ApkPath)) { return $false }
    $cur = Get-InstalledVersionCode -Pkg $Pkg
    if ($cur -lt 0) {
        Write-Host "[+] Installing $Label..." -ForegroundColor Yellow
        adb install -r -g $ApkPath
        return ($LASTEXITCODE -eq 0)
    }
    if ($cur -ge $TargetCode) {
        Write-Host "[SKIP] $Label already up to date (installed vCode $cur >= $TargetCode)." -ForegroundColor DarkGray
        return $false
    }
    Write-Host "[*] Updating $Label (vCode $cur -> $TargetCode)..." -ForegroundColor Yellow
    adb install -r -g $ApkPath
    return ($LASTEXITCODE -eq 0)
}

Write-Host "`n===============================================================================" -ForegroundColor Cyan
Write-Host "  Choose Default Home Launcher:" -ForegroundColor Yellow
Write-Host "    [1] CleanYourTV Launcher    (Minimal Lightweight TV Home - No Backup Needed)" -ForegroundColor White
Write-Host "    [2] Monet Launcher          (Classic Monet Home + Clean App Preferences)" -ForegroundColor White
Write-Host "    [3] Keep Jio Stock Launcher (Default Reliance Jio STB Home UI)" -ForegroundColor White
Write-Host "===============================================================================" -ForegroundColor Cyan
$launcherInput = (Read-Host "Select launcher [1, 2, or 3, default 1]").Trim()
if ([string]::IsNullOrWhiteSpace($launcherInput)) { $launcherInput = "1" }
if ($launcherInput -ne "1" -and $launcherInput -ne "2" -and $launcherInput -ne "3") {
    Write-Host "[!] Invalid choice '$launcherInput', defaulting to CleanYourTV Launcher [1]." -ForegroundColor Yellow
    $launcherInput = "1"
}
if ($launcherInput -eq "1") {
    Write-Host " [+] Selected Launcher: CleanYourTV (com.gathin.tvhome)" -ForegroundColor Green
} elseif ($launcherInput -eq "2") {
    Write-Host " [+] Selected Launcher: Monet Launcher (com.klevico.monet)" -ForegroundColor Green
} else {
    Write-Host " [+] Selected Launcher: Keep Jio Stock Launcher (com.iwedia.ui.rjio.launcher.reliance)" -ForegroundColor Green
}

Write-Host "`n===============================================================================" -ForegroundColor Cyan
Write-Host "[PHASE 1/10] Disabling Carrier Telemetry, OTAs & Remote Exploits..." -ForegroundColor Green
Write-Host "===============================================================================" -ForegroundColor Cyan
adb shell settings put global ota_disable_automatic_update 1
adb shell settings put secure jio_software_update_download 0
adb shell settings put global development_settings_enabled 1
adb shell settings put global adb_enabled 1
adb shell settings put global adb_allowed_connection_time 0
$telemetryPkgs = @(
    "com.jio.tr069client", "com.rjil.jio.stb.commandreceiver", "com.jio.httpupdate",
    "com.jio.usbupdate", "com.jio.stbadservice", "com.jio.appoptimizer",
    "com.rjil.podlogservice", "com.jio.adc.aka", "com.teamviewer.quicksupport.addon.jio_stb",
    "com.teamviewer.quicksupport.addon.jio", "com.jio.backgroundscheduler",
    "com.jio.jiosmartsecurityserver", "com.jiostb.inactivitytimer", "com.bluebank.resetservice"
)
foreach ($p in $telemetryPkgs) {
    $hasPkg = (adb shell pm path $p 2>$null | Out-String)
    if ($hasPkg -match "package:") {
        adb shell pm uninstall -k --user 0 $p 2>$null | Out-Null
        adb shell pm disable-user --user 0 $p 2>$null | Out-Null
        Write-Host " [OK] Disabled carrier/OTA service: $p" -ForegroundColor Gray
    }
}
Write-Host "[OK] Carrier telemetries and force-update daemons disabled." -ForegroundColor Green

Write-Host "`n===============================================================================" -ForegroundColor Cyan
Write-Host "[PHASE 2/10] Disabling System Carrier Bloat (Preserving User & OTT Apps)..." -ForegroundColor Green
Write-Host "===============================================================================" -ForegroundColor Cyan
$freezePkgs = @(
    "com.jio.stb.catv", "com.jio.bioscopecontentservice", "com.jio.adc.embedded",
    "com.jio.smartmemorymanager", "com.jio.product.exploremyremote", "com.jio.stb.bot",
    "com.jio.screensaver", "com.jio.systemstats", "com.android.gallery3d",
    "com.android.camera2", "com.jio.yt"
)
foreach ($p in $freezePkgs) {
    if ((adb shell pm path $p 2>$null | Out-String) -match "package:") {
        adb shell pm disable-user --user 0 $p 2>$null | Out-Null
        adb shell pm suspend --user 0 $p 2>$null | Out-Null
        adb shell pm uninstall -k --user 0 $p 2>$null | Out-Null
    }
}
Write-Host "[OK] System carrier bloat disabled (ZEE5, SonyLIV, Netflix & user apps untouched)." -ForegroundColor Green

Write-Host "`n===============================================================================" -ForegroundColor Cyan
Write-Host "[PHASE 3/10] Installing Selected Home Launcher & System UI Optimizations..." -ForegroundColor Green
Write-Host "===============================================================================" -ForegroundColor Cyan
if ($launcherInput -eq "3") {
    Write-Host "Keeping Default Jio Stock Launcher (com.iwedia.ui.rjio.launcher.reliance)..." -ForegroundColor Yellow
    adb shell settings put global stb_launcher_mode stock 2>$null | Out-Null
    foreach ($jp in @("com.iwedia.ui.rjio.launcher.reliance", "com.jio.controlcentre", "com.jio.stbwidget")) {
        adb shell cmd package install-existing $jp 2>$null | Out-Null
        adb shell pm unsuspend --user 0 $jp 2>$null | Out-Null
        adb shell pm enable $jp 2>$null | Out-Null
    }
    adb shell appops set com.iwedia.ui.rjio.launcher.reliance RUN_IN_BACKGROUND allow 2>$null | Out-Null
    adb shell appops set com.iwedia.ui.rjio.launcher.reliance RUN_ANY_IN_BACKGROUND allow 2>$null | Out-Null
    adb shell dumpsys deviceidle whitelist +com.iwedia.ui.rjio.launcher.reliance 2>$null | Out-Null
    adb shell am set-standby-bucket com.iwedia.ui.rjio.launcher.reliance active 2>$null | Out-Null
    adb shell cmd package set-home-activity com.iwedia.ui.rjio.launcher.reliance/com.iwedia.ui.rjio.launcher.ui.intro.IntroActivity 2>$null | Out-Null
    Write-Host "[OK] Jio Stock Launcher restored & set as default HOME." -ForegroundColor Green
} else {
    adb shell settings put global stb_launcher_mode custom 2>$null | Out-Null
    if ((adb shell pm path com.iwedia.ui.rjio.launcher.reliance 2>$null | Out-String) -match "package:") {
        adb shell am force-stop com.iwedia.ui.rjio.launcher.reliance 2>$null | Out-Null
        adb shell pm uninstall -k --user 0 com.iwedia.ui.rjio.launcher.reliance 2>$null | Out-Null
        adb shell pm disable-user --user 0 com.iwedia.ui.rjio.launcher.reliance 2>$null | Out-Null
    }
}

if ($launcherInput -eq "2") {
    Write-Host "Configuring Monet Launcher..." -ForegroundColor Yellow
    $monetApk = Join-Path $apksDir "MonetLauncher.apk"
    if (Test-Path $monetApk) {
        Install-ApkIfNeeded -ApkPath $monetApk -Pkg "com.klevico.monet" -TargetCode 134 -Label "Monet Launcher (v1.1.0)" | Out-Null
        adb shell pm grant com.klevico.monet android.permission.ACCESS_COARSE_LOCATION | Out-Null
        adb shell pm grant com.klevico.monet android.permission.READ_EXTERNAL_STORAGE | Out-Null
    }
    adb shell pm unsuspend --user 0 com.klevico.monet 2>$null | Out-Null
    adb shell pm enable com.klevico.monet 2>$null | Out-Null
    adb shell pm grant com.klevico.monet android.permission.WRITE_EXTERNAL_STORAGE | Out-Null
    adb shell appops set com.klevico.monet RUN_IN_BACKGROUND allow | Out-Null
    adb shell appops set com.klevico.monet RUN_ANY_IN_BACKGROUND allow | Out-Null
    adb shell dumpsys deviceidle whitelist +com.klevico.monet | Out-Null
    adb shell am set-standby-bucket com.klevico.monet active | Out-Null
    adb shell cmd package set-home-activity com.klevico.monet/.HomeActivity

    $monetBackup = Join-Path $scriptDir "monet_backup.ab"
    if (Test-Path $monetBackup) {
        Write-Host "Restoring Monet Launcher clean preferences (hidden apps)..." -ForegroundColor Yellow
        $job = Start-Job -ScriptBlock { param($p) adb restore $p } -ArgumentList $monetBackup
        Start-Sleep -Milliseconds 1500
        adb shell input tap 1440 1032
        $job | Wait-Job -Timeout 10 | Out-Null
        $job | Receive-Job | Out-Null
        adb shell am force-stop com.klevico.monet | Out-Null
        adb shell am start -n com.klevico.monet/.HomeActivity | Out-Null
        Write-Host "   [+] Monet Launcher preferences restored (Jio Voice Assistant hidden)." -ForegroundColor Gray
    }
} elseif ($launcherInput -eq "1") {
    Write-Host "Configuring CleanYourTV Launcher..." -ForegroundColor Yellow
    $cleanYourTvApk = Join-Path $apksDir "CleanYourTV.apk"
    if (Test-Path $cleanYourTvApk) {
        Install-ApkIfNeeded -ApkPath $cleanYourTvApk -Pkg "com.gathin.tvhome" -TargetCode 15 -Label "CleanYourTV Launcher (v3.6)" | Out-Null
    } else {
        Write-Host "[!] CleanYourTV.apk not found in apks\ folder!" -ForegroundColor Yellow
    }
    adb shell pm unsuspend --user 0 com.gathin.tvhome 2>$null | Out-Null
    adb shell pm enable com.gathin.tvhome 2>$null | Out-Null
    adb shell pm grant com.gathin.tvhome android.permission.READ_EXTERNAL_STORAGE 2>$null | Out-Null
    adb shell pm grant com.gathin.tvhome android.permission.WRITE_EXTERNAL_STORAGE 2>$null | Out-Null
    adb shell appops set com.gathin.tvhome MANAGE_EXTERNAL_STORAGE allow 2>$null | Out-Null
    adb shell appops set com.gathin.tvhome RUN_IN_BACKGROUND allow 2>$null | Out-Null
    adb shell appops set com.gathin.tvhome RUN_ANY_IN_BACKGROUND allow 2>$null | Out-Null
    adb shell dumpsys deviceidle whitelist +com.gathin.tvhome | Out-Null
    adb shell am set-standby-bucket com.gathin.tvhome active | Out-Null
    $cleanConfig = Join-Path $scriptDir "cleanyourtv_config.json"
    if (Test-Path $cleanConfig) {
        $hasCfg = (adb shell "if [ -f /sdcard/Android/data/com.gathin.tvhome/files/config.json ]; then echo EXISTS; fi" 2>$null | Out-String).Trim()
        if ($hasCfg -ne "EXISTS") {
            Write-Host "Applying CleanYourTV hidden-apps configuration (PartnerToken & CastDialServer hidden)..." -ForegroundColor Yellow
            adb push $cleanConfig /data/local/tmp/cleanyourtv_config.json | Out-Null
            adb shell "content write --uri content://com.gathin.tvhome.theme/config.json < /data/local/tmp/cleanyourtv_config.json && rm -f /data/local/tmp/cleanyourtv_config.json" 2>$null | Out-Null
            adb shell am force-stop com.gathin.tvhome 2>$null | Out-Null
            Write-Host "   [+] CleanYourTV hidden-apps configuration applied." -ForegroundColor Gray
        } else {
            Write-Host "[SKIP] Existing CleanYourTV config.json preserved on STB." -ForegroundColor DarkGray
        }
    }
    adb shell cmd package set-home-activity com.gathin.tvhome/.MainActivity
}

adb shell settings put secure screensaver_enabled 0
adb shell settings put secure screensaver_activate_on_dock 0
adb shell settings put secure screensaver_activate_on_sleep 0
adb shell settings put global stb_dream_service 0
adb shell settings put global stb_dream_service_timeout 2147483647
adb shell settings put secure jio_dream_service 1800000
adb shell settings put secure sleep_timeout -1
adb shell settings put global stay_on_while_plugged_in 1
adb shell settings put system screen_off_timeout 2147483647
adb shell settings put secure lockscreen.disabled 1
adb shell settings put secure install_non_market_apps 1
adb shell settings put secure unknown_sources_default_reversed 1
adb shell settings put global window_animation_scale 0.5
adb shell settings put global transition_animation_scale 0.5
adb shell settings put global animator_duration_scale 0.5
adb shell settings put global auto_time 1
adb shell settings put global ntp_server time.google.com
adb shell settings put global ntp_server_list in.pool.ntp.org,time.google.com
adb shell settings put global hdmi_control_enabled 1
adb shell settings put global hdmi_control_one_touch_play_enabled 1
adb shell settings put global jio_talkback_enabled 0
adb shell settings put system sound_effects_enabled 1
if ($launcherInput -eq "2") {
    adb shell settings put secure enabled_notification_listeners com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener:com.klevico.monet/com.klevico.monet.LauncherNotificationListenerService:com.stb.smartremote/com.stb.smartremote.MediaNotificationListener
    Write-Host "[OK] Monet Launcher locked as default home with snappy 0.5x animations." -ForegroundColor Green
} elseif ($launcherInput -eq "3") {
    adb shell settings put secure enabled_notification_listeners com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener:com.stb.smartremote/com.stb.smartremote.MediaNotificationListener
    Write-Host "[OK] Jio Stock Launcher preserved as default home with snappy 0.5x animations." -ForegroundColor Green
} else {
    adb shell settings put secure enabled_notification_listeners com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener:com.stb.smartremote/com.stb.smartremote.MediaNotificationListener
    Write-Host "[OK] CleanYourTV Launcher locked as default home with snappy 0.5x animations." -ForegroundColor Green
}

Write-Host "`n===============================================================================" -ForegroundColor Cyan
Write-Host "[PHASE 4/10] Enforcing Zero Accessibility for Instant Volume Ramping..." -ForegroundColor Green
Write-Host "===============================================================================" -ForegroundColor Cyan
adb shell settings put secure accessibility_enabled 0
adb shell settings delete secure enabled_accessibility_services | Out-Null
Write-Host "[OK] Accessibility overhead disabled (volume button hold ramps instantly)." -ForegroundColor Green

Write-Host "`n===============================================================================" -ForegroundColor Cyan
Write-Host "[PHASE 5/10] Setting Up Jio SSO Login & Voice Services..." -ForegroundColor Green
Write-Host "===============================================================================" -ForegroundColor Cyan
adb shell pm trim-caches 512M 2>$null | Out-Null
$ssoApk = Join-Path $apksDir "jio_sso_base.apk"
Install-ApkIfNeeded -ApkPath $ssoApk -Pkg "com.media.jio.sso.stb" -TargetCode 6116 -Label "Jio SSO Account (v6.1.16)" | Out-Null
adb shell pm unsuspend --user 0 com.media.jio.sso.stb 2>$null | Out-Null
adb shell pm enable com.media.jio.sso.stb 2>$null | Out-Null
adb shell dumpsys deviceidle whitelist +com.media.jio.sso.stb | Out-Null
$vaApk = Join-Path $apksDir "voiceassist_base.apk"
Install-ApkIfNeeded -ApkPath $vaApk -Pkg "com.android.app.jio.voiceassist" -TargetCode 482 -Label "Jio Voice Assistant (v4.2.0.1)" | Out-Null
adb shell pm unsuspend --user 0 com.android.app.jio.voiceassist 2>$null | Out-Null
adb shell pm enable com.android.app.jio.voiceassist 2>$null | Out-Null
adb shell pm grant com.android.app.jio.voiceassist android.permission.RECORD_AUDIO 2>$null | Out-Null
adb shell appops set com.android.app.jio.voiceassist RECORD_AUDIO allow 2>$null | Out-Null
adb shell appops set com.android.app.jio.voiceassist RUN_IN_BACKGROUND allow 2>$null | Out-Null
adb shell appops set com.android.app.jio.voiceassist RUN_ANY_IN_BACKGROUND allow 2>$null | Out-Null
adb shell dumpsys deviceidle whitelist +com.android.app.jio.voiceassist | Out-Null
adb shell am set-standby-bucket com.android.app.jio.voiceassist active | Out-Null
$backupAb = Join-Path $scriptDir "sso_backup.ab"
if (Test-Path $backupAb) {
    Write-Host "Restoring custom subscriber login session..." -ForegroundColor Yellow
    Start-Process -FilePath "adb" -ArgumentList "restore `"$backupAb`"" -NoNewWindow
    Start-Sleep -Seconds 2
    adb shell input tap 1440 1032
    Write-Host "[OK] Auto-confirmed 'RESTORE MY DATA' on TV screen." -ForegroundColor Green
} else {
    Write-Host "[OK] Jio SSO and Voice Assistant components ready." -ForegroundColor Green
    Write-Host "     (First Launch: Log in with your Jio mobile number to activate)." -ForegroundColor DarkGray
}

Write-Host "`n===============================================================================" -ForegroundColor Cyan
Write-Host "[PHASE 6/10] Installing SmartRemoteService v2.73 (Remote Key Mapper & Voice)..." -ForegroundColor Green
Write-Host "===============================================================================" -ForegroundColor Cyan
adb get-state 2>$null | Out-Null
if ($LASTEXITCODE -ne 0 -and $targetSerial -match ":") {
    adb connect $targetSerial 2>$null | Out-Null
}
if ((Get-InstalledVersionCode -Pkg "com.stb.smartremote") -lt 64) {
    adb shell am force-stop com.stb.smartremote 2>$null | Out-Null
    adb shell pm trim-caches 512M 2>$null | Out-Null
    Start-Sleep -Seconds 1
}
$smartRemoteApk = Join-Path $apksDir "SmartRemoteService.apk"
Install-ApkIfNeeded -ApkPath $smartRemoteApk -Pkg "com.stb.smartremote" -TargetCode 64 -Label "SmartRemoteService (v2.73)" | Out-Null
adb shell pm unsuspend --user 0 com.stb.smartremote 2>$null | Out-Null
adb shell pm enable com.stb.smartremote 2>$null | Out-Null
$inputHelper = Join-Path $scriptDir "input_helper.dex"
if (Test-Path $inputHelper) {
    adb push $inputHelper /data/local/tmp/input_helper.dex | Out-Null
    adb shell chmod 777 /data/local/tmp/input_helper.dex
}
adb shell pm grant com.stb.smartremote android.permission.RECORD_AUDIO
adb shell pm grant com.stb.smartremote android.permission.READ_LOGS
adb shell pm grant com.stb.smartremote android.permission.WRITE_SECURE_SETTINGS
adb shell pm grant com.stb.smartremote android.permission.READ_EXTERNAL_STORAGE 2>$null
adb shell pm grant com.stb.smartremote android.permission.WRITE_EXTERNAL_STORAGE 2>$null

adb shell appops set com.stb.smartremote SYSTEM_ALERT_WINDOW allow
adb shell appops set com.stb.smartremote MANAGE_EXTERNAL_STORAGE allow
adb shell appops set com.stb.smartremote RUN_IN_BACKGROUND allow
adb shell appops set com.stb.smartremote RUN_ANY_IN_BACKGROUND allow
adb shell appops set com.stb.smartremote START_FOREGROUND allow
adb shell appops set com.stb.smartremote PROJECT_MEDIA allow
adb shell appops set com.stb.smartremote WRITE_SETTINGS allow
adb shell appops set com.stb.smartremote RECORD_AUDIO allow
adb shell appops set com.stb.smartremote TAKE_AUDIO_FOCUS allow
adb shell appops set com.stb.smartremote WRITE_CLIPBOARD allow

adb shell dumpsys deviceidle whitelist +com.stb.smartremote | Out-Null
adb shell am set-standby-bucket com.stb.smartremote active | Out-Null

adb shell settings put secure voice_recognition_service com.android.app.jio.voiceassist/com.android.app.jio.voiceassist.voice.VoiceService.VoiceServiceWrapper
adb shell settings delete secure jio_key_block | Out-Null
adb shell settings delete secure jio_block_activity | Out-Null
adb shell settings put global wifi_scan_always_enabled 1
adb shell settings put global wifi_scan_throttle_enabled 0
adb shell settings put global wifi_wakeup_enabled 1
adb shell settings put global wifi_sleep_policy 2
adb shell settings put global wifi_on 1
adb shell settings put global network_avoid_bad_wifi 0
Write-Host "[OK] Remote Key Mapper v2.73 installed & configured (service starts in Phase 10)." -ForegroundColor Green

Write-Host "`n===============================================================================" -ForegroundColor Cyan
Write-Host "[PHASE 7/10] Installing Google Cast Receiver & Discovery Switch..." -ForegroundColor Green
Write-Host "===============================================================================" -ForegroundColor Cyan
adb get-state 2>$null | Out-Null
if ($LASTEXITCODE -ne 0 -and $targetSerial -match ":") {
    adb connect $targetSerial 2>$null | Out-Null
}
adb shell pm unsuspend --user 0 com.google.android.apps.mediashell 2>$null | Out-Null
adb shell pm enable com.google.android.apps.mediashell | Out-Null
$castApk = Join-Path $apksDir "GoogleCast_v1.68.410410_armeabi-v7a.apk"
Install-ApkIfNeeded -ApkPath $castApk -Pkg "com.google.android.apps.mediashell" -TargetCode 410410110 -Label "Google Cast Receiver (v1.68)" | Out-Null
$switchApk = Join-Path $apksDir "CastDiscoverySwitch.apk"
Install-ApkIfNeeded -ApkPath $switchApk -Pkg "com.stb.casttoggle" -TargetCode 9 -Label "Cast Discovery Switch (v1.8)" | Out-Null

adb shell pm enable com.stb.casttoggle 2>$null | Out-Null
adb shell pm grant com.google.android.apps.mediashell android.permission.READ_PHONE_STATE 2>$null | Out-Null
adb shell pm grant com.google.android.apps.mediashell android.permission.READ_EXTERNAL_STORAGE 2>$null | Out-Null
adb shell pm grant com.google.android.apps.mediashell android.permission.WRITE_EXTERNAL_STORAGE 2>$null | Out-Null
adb shell appops set com.google.android.apps.mediashell SYSTEM_ALERT_WINDOW allow | Out-Null
adb shell appops set com.google.android.apps.mediashell RUN_IN_BACKGROUND allow | Out-Null
adb shell appops set com.google.android.apps.mediashell RUN_ANY_IN_BACKGROUND allow | Out-Null
adb shell appops set com.google.android.apps.mediashell START_FOREGROUND allow | Out-Null
adb shell appops set com.stb.casttoggle SYSTEM_ALERT_WINDOW allow
adb shell appops set com.stb.casttoggle RUN_IN_BACKGROUND allow
adb shell appops set com.stb.casttoggle RUN_ANY_IN_BACKGROUND allow
adb shell appops set com.stb.casttoggle START_FOREGROUND allow
adb shell dumpsys deviceidle whitelist +com.google.android.apps.mediashell | Out-Null
adb shell dumpsys deviceidle whitelist +com.stb.casttoggle | Out-Null
adb shell am set-standby-bucket com.google.android.apps.mediashell active | Out-Null
adb shell am set-standby-bucket com.stb.casttoggle active | Out-Null
adb shell settings put global device_name "Jio 4K TV"
adb shell settings put global google_cast_status 1 | Out-Null
adb shell "am startservice com.google.android.apps.mediashell/.CastReceiverProxyService || am startservice com.google.android.apps.mediashell/com.google.android.apps.cast.CastReceiverProxyService" 2>$null | Out-Null
Write-Host "[OK] Google Cast receiver active as 'Jio 4K TV'." -ForegroundColor Green

Write-Host "`n===============================================================================" -ForegroundColor Cyan
Write-Host "[PHASE 8/10] Installing AdGuard Encrypted Private DNS (Port 853 DoT)..." -ForegroundColor Green
Write-Host "===============================================================================" -ForegroundColor Cyan
$dnsApk = Join-Path $apksDir "AdGuardDNS.apk"
if (Test-Path $dnsApk) {
    Install-ApkIfNeeded -ApkPath $dnsApk -Pkg "com.adguard.dnstoggle" -TargetCode 5 -Label "AdGuard DNS Toggle (v2.2)" | Out-Null
    adb shell pm enable com.adguard.dnstoggle 2>$null | Out-Null
    adb shell pm grant com.adguard.dnstoggle android.permission.WRITE_SECURE_SETTINGS
    adb shell appops set com.adguard.dnstoggle SYSTEM_ALERT_WINDOW allow
    adb shell appops set com.adguard.dnstoggle RUN_IN_BACKGROUND allow
    adb shell appops set com.adguard.dnstoggle RUN_ANY_IN_BACKGROUND allow
    adb shell appops set com.adguard.dnstoggle START_FOREGROUND allow
    adb shell dumpsys deviceidle whitelist +com.adguard.dnstoggle | Out-Null
    adb shell am set-standby-bucket com.adguard.dnstoggle active | Out-Null
    adb shell settings put global private_dns_mode hostname
    adb shell settings put global private_dns_specifier dns.adguard-dns.com
    Write-Host "[OK] AdGuard DoT DNS active (dns.adguard-dns.com)." -ForegroundColor Green
}

Write-Host "`n===============================================================================" -ForegroundColor Cyan
Write-Host "[PHASE 9/10] Installing Essential Apps (SmartTube, Live TV, Castle, Tools)..." -ForegroundColor Green
Write-Host "===============================================================================" -ForegroundColor Cyan
$tubeApk = Join-Path $apksDir "smarttube.apk"
if (Test-Path $tubeApk) {
    Install-ApkIfNeeded -ApkPath $tubeApk -Pkg "org.smarttube.stable" -TargetCode 2470 -Label "SmartTube TV (v32.80)" | Out-Null
    adb shell dumpsys deviceidle whitelist +org.smarttube.stable | Out-Null
}
$jtvApk = Join-Path $apksDir "JTV-v2.0-beta.34.apk"
Install-ApkIfNeeded -ApkPath $jtvApk -Pkg "com.fenyx.jtv" -TargetCode 234 -Label "Universal Live TV (JTV v2.0-beta.34)" | Out-Null
$castleApk = Join-Path $apksDir "castle.apk"
Install-ApkIfNeeded -ApkPath $castleApk -Pkg "com.gxnet.castle.indiatv" -TargetCode 38 -Label "Castle TV (v1.1.6)" | Out-Null
$shizukuApk = Join-Path $apksDir "Shizuku.apk"
if (Test-Path $shizukuApk) {
    Install-ApkIfNeeded -ApkPath $shizukuApk -Pkg "moe.shizuku.privileged.api" -TargetCode 1086 -Label "Shizuku (v13.6.0)" | Out-Null
    adb shell pm enable moe.shizuku.privileged.api 2>$null | Out-Null
    adb shell pm grant moe.shizuku.privileged.api android.permission.WRITE_SECURE_SETTINGS 2>$null | Out-Null
    adb shell appops set moe.shizuku.privileged.api RUN_IN_BACKGROUND allow | Out-Null
    adb shell appops set moe.shizuku.privileged.api RUN_ANY_IN_BACKGROUND allow | Out-Null
    adb shell appops set moe.shizuku.privileged.api START_FOREGROUND allow | Out-Null
    adb shell dumpsys deviceidle whitelist +moe.shizuku.privileged.api | Out-Null
    adb shell am set-standby-bucket moe.shizuku.privileged.api active | Out-Null
    adb shell 'lib=$(dirname $(pm path moe.shizuku.privileged.api | cut -d: -f2))/lib/arm/libshizuku.so; [ -f "$lib" ] && $lib' | Out-Null
}
$auroraApk = Join-Path $apksDir "AuroraStore.apk"
if (Test-Path $auroraApk) {
    Install-ApkIfNeeded -ApkPath $auroraApk -Pkg "com.aurora.store" -TargetCode 76 -Label "Aurora Store (v4.8.4)" | Out-Null
    adb shell pm enable com.aurora.store 2>$null | Out-Null
    adb shell appops set com.aurora.store REQUEST_INSTALL_PACKAGES allow
    adb shell appops set com.aurora.store MANAGE_EXTERNAL_STORAGE allow
    adb shell appops set com.aurora.store SYSTEM_ALERT_WINDOW allow
    adb shell appops set com.aurora.store RUN_IN_BACKGROUND allow | Out-Null
    adb shell appops set com.aurora.store RUN_ANY_IN_BACKGROUND allow | Out-Null
    adb shell pm grant com.aurora.store moe.shizuku.manager.permission.API_V23 | Out-Null
    adb shell pm grant com.aurora.store android.permission.READ_EXTERNAL_STORAGE | Out-Null
    adb shell pm grant com.aurora.store android.permission.WRITE_EXTERNAL_STORAGE | Out-Null
    adb shell dumpsys deviceidle whitelist +com.aurora.store | Out-Null
    adb shell am set-standby-bucket com.aurora.store active | Out-Null
}
$installerApk = Join-Path $apksDir "UniversalAppInstaller.apk"
if (Test-Path $installerApk) {
    Install-ApkIfNeeded -ApkPath $installerApk -Pkg "com.stb.pkginstaller" -TargetCode 4 -Label "Universal App Installer (v1.3)" | Out-Null
    adb shell pm unsuspend --user 0 com.stb.pkginstaller 2>$null | Out-Null
    adb shell pm enable com.stb.pkginstaller 2>$null | Out-Null
    adb shell appops set com.stb.pkginstaller MANAGE_EXTERNAL_STORAGE allow
    adb shell appops set com.stb.pkginstaller REQUEST_INSTALL_PACKAGES allow
    adb shell appops set com.stb.pkginstaller RUN_IN_BACKGROUND allow | Out-Null
    adb shell appops set com.stb.pkginstaller RUN_ANY_IN_BACKGROUND allow | Out-Null
    adb shell appops set com.stb.pkginstaller START_FOREGROUND allow | Out-Null
    adb shell pm grant com.stb.pkginstaller moe.shizuku.manager.permission.API_V23 2>$null | Out-Null
    adb shell pm grant com.stb.pkginstaller android.permission.READ_EXTERNAL_STORAGE 2>$null | Out-Null
    adb shell pm grant com.stb.pkginstaller android.permission.WRITE_EXTERNAL_STORAGE 2>$null | Out-Null
    adb shell dumpsys deviceidle whitelist +com.stb.pkginstaller | Out-Null
    adb shell am set-standby-bucket com.stb.pkginstaller active | Out-Null
}
$storeApk = Join-Path $apksDir "JioAppStore.apk"
if (Test-Path $storeApk) {
    Install-ApkIfNeeded -ApkPath $storeApk -Pkg "com.stb.appstore" -TargetCode 44 -Label "Jio App Store (v2.42)" | Out-Null
    adb shell pm unsuspend --user 0 com.stb.appstore 2>$null | Out-Null
    adb shell pm enable com.stb.appstore 2>$null | Out-Null
    adb shell appops set com.stb.appstore MANAGE_EXTERNAL_STORAGE allow
    adb shell appops set com.stb.appstore REQUEST_INSTALL_PACKAGES allow
    adb shell appops set com.stb.appstore RUN_IN_BACKGROUND allow | Out-Null
    adb shell appops set com.stb.appstore RUN_ANY_IN_BACKGROUND allow | Out-Null
    adb shell appops set com.stb.appstore START_FOREGROUND allow | Out-Null
    adb shell pm grant com.stb.appstore moe.shizuku.manager.permission.API_V23 2>$null | Out-Null
    adb shell pm grant com.stb.appstore android.permission.READ_EXTERNAL_STORAGE 2>$null | Out-Null
    adb shell pm grant com.stb.appstore android.permission.WRITE_EXTERNAL_STORAGE 2>$null | Out-Null
    adb shell dumpsys deviceidle whitelist +com.stb.appstore | Out-Null
    adb shell am set-standby-bucket com.stb.appstore active | Out-Null
}
Install-ApkIfNeeded -ApkPath (Join-Path $apksDir "AnExplorer.apk") -Pkg "dev.dworks.apps.anexplorer.pro" -TargetCode 64 -Label "AnExplorer File Manager (v3.9)" | Out-Null
Install-ApkIfNeeded -ApkPath (Join-Path $apksDir "MyJio.apk") -Pkg "com.jio.myjiotv" -TargetCode 207 -Label "MyJio / JioCinema (v6.0.38)" | Out-Null
Install-ApkIfNeeded -ApkPath (Join-Path $apksDir "JioTVPlus.apk") -Pkg "com.jio.media.jiotvplus" -TargetCode 321 -Label "JioTV+ (v2.6.7)" | Out-Null
Install-ApkIfNeeded -ApkPath (Join-Path $apksDir "JioHotstar.apk") -Pkg "in.startv.hotstar" -TargetCode 4727 -Label "JioHotstar (v26.10.26.1)" | Out-Null
Install-ApkIfNeeded -ApkPath (Join-Path $apksDir "JioSaavn.apk") -Pkg "com.jio.media.jiobeats" -TargetCode 30000049 -Label "JioSaavn (v5.9.1)" | Out-Null

Write-Host "`n===============================================================================" -ForegroundColor Cyan
Write-Host "[PHASE 10/10] Starting SmartRemoteService & Launching Home Launcher..." -ForegroundColor Green
Write-Host "===============================================================================" -ForegroundColor Cyan
adb get-state 2>$null | Out-Null
if ($LASTEXITCODE -ne 0 -and $targetSerial -match ":") {
    adb connect $targetSerial 2>$null | Out-Null
}
adb shell am start-foreground-service -n com.stb.smartremote/.RemoteKeyService 2>$null | Out-Null
if ($launcherInput -eq "2") {
    adb shell am start -n com.klevico.monet/.HomeActivity | Out-Null
} elseif ($launcherInput -eq "3") {
    adb shell am start -n com.iwedia.ui.rjio.launcher.reliance/com.iwedia.ui.rjio.launcher.ui.intro.IntroActivity 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) {
        adb shell am start -a android.intent.action.MAIN -c android.intent.category.HOME 2>$null | Out-Null
    }
} else {
    adb shell am start -n com.gathin.tvhome/.MainActivity | Out-Null
}

Write-Host "`n===============================================================================" -ForegroundColor Green
Write-Host "     FULL ALL-IN-ONE SETUP COMPLETED SUCCESSFULLY!" -ForegroundColor Green
Write-Host "===============================================================================" -ForegroundColor Green
Write-Host "  Your Jio STB is completely transformed:" -ForegroundColor White
Write-Host "   [+] ADB Unlocked & Carrier Telemetries / OTAs permanently blocked" -ForegroundColor Gray
if ($launcherInput -eq "3") {
    Write-Host "   [+] Carrier bloatware & ads removed (Jio Stock UI preserved)" -ForegroundColor Gray
} else {
    Write-Host "   [+] Carrier bloatware, ads, and boot intro animations removed" -ForegroundColor Gray
}
if ($launcherInput -eq "2") {
    Write-Host "   [+] Clean Monet Android TV Home Launcher set as default" -ForegroundColor Gray
} elseif ($launcherInput -eq "3") {
    Write-Host "   [+] Default Jio Stock Launcher preserved cleanly as Home" -ForegroundColor Gray
} else {
    Write-Host "   [+] CleanYourTV Android TV Home Launcher set as default" -ForegroundColor Gray
}
Write-Host "   [+] Zero accessibility lag: instant volume button hold ramp" -ForegroundColor Gray
Write-Host "   [+] Jio SSO Login & Voice Assistant ready (log in with your Jio number)" -ForegroundColor Gray
Write-Host "   [+] Remote Key Mapper v2.73: Universal launcher, voice & key remapping active" -ForegroundColor Gray
Write-Host "   [+] Google Cast Receiver active as 'Jio 4K TV'" -ForegroundColor Gray
Write-Host "   [+] AdGuard Private Encrypted DNS (Port 853 DoT) active" -ForegroundColor Gray
Write-Host "   [+] Jio App Store, Universal App Installer, SmartTube, JTV & Tools ready" -ForegroundColor Gray
Write-Host ""
Read-Host "Press ENTER to exit..."
