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
$script:AdbPushArgs = if ((adb help 2>&1 | Out-String) -match "-Z:") { @("-Z") } else { @() }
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
    adb -s $targetSerial get-state 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) { adb disconnect $targetSerial 2>$null | Out-Null }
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
if ($LASTEXITCODE -ne 0 -and $targetSerial -match ":") {
    adb disconnect $targetSerial 2>$null | Out-Null
    adb connect $targetSerial 2>$null | Out-Null
    adb -s $targetSerial get-state 2>$null | Out-Null
}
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

$script:PkgVersionMap = $null

function Get-InstalledVersionCode {
    param([string]$Pkg)
    if ($script:PkgVersionMap -and $script:PkgVersionMap.Count -gt 0) {
        if ($script:PkgVersionMap.ContainsKey($Pkg)) { return $script:PkgVersionMap[$Pkg] }
        return -1
    }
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

function Invoke-PushInstallApk {
    param([string]$ApkPath)
    adb push @script:AdbPushArgs $ApkPath /data/local/tmp/_jio_install.apk
    if ($LASTEXITCODE -ne 0) {
        adb shell 'rm -f /data/local/tmp/_jio_install.apk' 2>$null | Out-Null
        return $false
    }
    Write-Host "    Finalizing package install on STB..." -ForegroundColor DarkGray
    adb shell 'out=$(pm install -r -g /data/local/tmp/_jio_install.apk 2>&1); rm -f /data/local/tmp/_jio_install.apk; echo $out; case $out in *Success*) exit 0;; *) exit 1;; esac'
    return ($LASTEXITCODE -eq 0)
}

function Install-ApkIfNeeded {
    param([string]$ApkPath, [string]$Pkg, [int64]$TargetCode, [string]$Label)
    if (-not (Test-Path $ApkPath)) { return $false }
    $cur = Get-InstalledVersionCode -Pkg $Pkg
    if ($cur -lt 0) {
        Write-Host "[+] Installing $Label..." -ForegroundColor Yellow
        return (Invoke-PushInstallApk -ApkPath $ApkPath)
    }
    if ($cur -ge $TargetCode) {
        Write-Host "[SKIP] $Label already up to date (installed vCode $cur >= $TargetCode)." -ForegroundColor DarkGray
        return $false
    }
    Write-Host "[*] Updating $Label (vCode $cur -> $TargetCode)..." -ForegroundColor Yellow
    return (Invoke-PushInstallApk -ApkPath $ApkPath)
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
adb shell 'settings put global ota_disable_automatic_update 1; settings put secure jio_software_update_download 0; settings put global development_settings_enabled 1; settings put global adb_enabled 1; settings put global adb_allowed_connection_time 0; for p in com.jio.tr069client com.rjil.jio.stb.commandreceiver com.jio.httpupdate com.jio.usbupdate com.jio.stbadservice com.jio.appoptimizer com.rjil.podlogservice com.jio.adc.aka com.teamviewer.quicksupport.addon.jio_stb com.teamviewer.quicksupport.addon.jio com.jio.backgroundscheduler com.jio.jiosmartsecurityserver com.jiostb.inactivitytimer com.bluebank.resetservice; do pm path $p >/dev/null 2>&1 && { pm uninstall -k --user 0 $p >/dev/null 2>&1; pm disable-user --user 0 $p >/dev/null 2>&1; echo " [OK] Disabled carrier/OTA service: $p"; }; done'
Write-Host "[OK] Carrier telemetries and force-update daemons disabled." -ForegroundColor Green

Write-Host "`n===============================================================================" -ForegroundColor Cyan
Write-Host "[PHASE 2/10] Disabling System Carrier Bloat (Preserving User & OTT Apps)..." -ForegroundColor Green
Write-Host "===============================================================================" -ForegroundColor Cyan
adb shell 'for p in com.jio.stb.catv com.jio.bioscopecontentservice com.jio.adc.embedded com.jio.smartmemorymanager com.jio.product.exploremyremote com.jio.stb.bot com.jio.screensaver com.jio.systemstats com.android.gallery3d com.android.camera2 com.jio.yt; do pm path $p >/dev/null 2>&1 && { pm disable-user --user 0 $p >/dev/null 2>&1; pm suspend --user 0 $p >/dev/null 2>&1; pm uninstall -k --user 0 $p >/dev/null 2>&1; }; done' 2>$null | Out-Null
$script:PkgVersionMap = @{}
$pkgListOut = (adb shell pm list packages --show-versioncode 2>$null | Out-String)
foreach ($line in ($pkgListOut -split "`r?`n")) {
    if ($line -match "^package:([^\s]+)\s+versionCode:(\d+)") {
        $script:PkgVersionMap[$matches[1]] = [int64]$matches[2]
    }
}
Write-Host "[OK] System carrier bloat disabled (ZEE5, SonyLIV, Netflix & user apps untouched)." -ForegroundColor Green

Write-Host "`n===============================================================================" -ForegroundColor Cyan
Write-Host "[PHASE 3/10] Installing Selected Home Launcher & System UI Optimizations..." -ForegroundColor Green
Write-Host "===============================================================================" -ForegroundColor Cyan
if ($launcherInput -eq "3") {
    $targetLauncherPkg = "com.iwedia.ui.rjio.launcher.reliance"
    $targetHomeComponent = "com.iwedia.ui.rjio.launcher.reliance/com.iwedia.ui.rjio.launcher.ui.intro.IntroActivity"
    Write-Host "Keeping Default Jio Stock Launcher (com.iwedia.ui.rjio.launcher.reliance)..." -ForegroundColor Yellow
    adb shell 'settings put global stb_launcher_mode stock; for j in com.iwedia.ui.rjio.launcher.reliance com.jio.controlcentre com.jio.stbwidget; do cmd package install-existing $j; pm unsuspend --user 0 $j; pm enable $j; done; appops set com.iwedia.ui.rjio.launcher.reliance RUN_IN_BACKGROUND allow; appops set com.iwedia.ui.rjio.launcher.reliance RUN_ANY_IN_BACKGROUND allow; dumpsys deviceidle whitelist +com.iwedia.ui.rjio.launcher.reliance; am set-standby-bucket com.iwedia.ui.rjio.launcher.reliance active' 2>$null | Out-Null
    Write-Host "[OK] Jio Stock Launcher restored & set as default HOME." -ForegroundColor Green
} elseif ($launcherInput -eq "2") {
    $targetLauncherPkg = "com.klevico.monet"
    $targetHomeComponent = "com.klevico.monet/.HomeActivity"
    adb shell 'settings put global stb_launcher_mode custom' 2>$null | Out-Null
    Write-Host "Configuring Monet Launcher..." -ForegroundColor Yellow
    $monetApk = Join-Path $apksDir "MonetLauncher.apk"
    if (Test-Path $monetApk) {
        Install-ApkIfNeeded -ApkPath $monetApk -Pkg "com.klevico.monet" -TargetCode 134 -Label "Monet Launcher (v1.1.0)" | Out-Null
    }
    adb shell 'pm unsuspend --user 0 com.klevico.monet; pm enable com.klevico.monet; pm grant com.klevico.monet android.permission.ACCESS_COARSE_LOCATION; pm grant com.klevico.monet android.permission.READ_EXTERNAL_STORAGE; pm grant com.klevico.monet android.permission.WRITE_EXTERNAL_STORAGE; appops set com.klevico.monet RUN_IN_BACKGROUND allow; appops set com.klevico.monet RUN_ANY_IN_BACKGROUND allow; dumpsys deviceidle whitelist +com.klevico.monet; am set-standby-bucket com.klevico.monet active' 2>$null | Out-Null

    $monetBackup = Join-Path $scriptDir "monet_backup.ab"
    if (Test-Path $monetBackup) {
        Write-Host "Restoring Monet Launcher clean preferences (hidden apps)..." -ForegroundColor Yellow
        $restoreProc = Start-Process -FilePath "adb" -ArgumentList "restore `"$monetBackup`"" -PassThru -NoNewWindow
        adb shell 'i=0; seen=0; while [ $i -lt 80 ]; do out=$(dumpsys window displays windows 2>/dev/null); case $out in *mCurrentFocus=*BackupRestoreConfirmation*) seen=1; input tap 1440 1032; break ;; esac; i=$((i+1)); usleep 50000; done; if [ $seen -eq 1 ]; then j=0; while [ $j -lt 40 ]; do out=$(dumpsys window displays windows 2>/dev/null); case $out in *BackupRestoreConfirmation*) ;; *) break ;; esac; if [ $j -eq 8 ]; then input tap 1440 1032; fi; j=$((j+1)); usleep 80000; done; fi; am force-stop com.klevico.monet; am start -n com.klevico.monet/.HomeActivity' 2>$null | Out-Null
        if ($restoreProc -and -not $restoreProc.HasExited) {
            if (-not $restoreProc.WaitForExit(1500)) {
                Stop-Process -Id $restoreProc.Id -Force -ErrorAction SilentlyContinue
            }
        }
        Write-Host "   [+] Monet Launcher preferences restored (Jio Voice Assistant hidden)." -ForegroundColor Gray
    }
} else {
    $targetLauncherPkg = "com.gathin.tvhome"
    $targetHomeComponent = "com.gathin.tvhome/.MainActivity"
    adb shell 'settings put global stb_launcher_mode custom' 2>$null | Out-Null
    Write-Host "Configuring CleanYourTV Launcher..." -ForegroundColor Yellow
    $cleanYourTvApk = Join-Path $apksDir "CleanYourTV.apk"
    if (Test-Path $cleanYourTvApk) {
        Install-ApkIfNeeded -ApkPath $cleanYourTvApk -Pkg "com.gathin.tvhome" -TargetCode 15 -Label "CleanYourTV Launcher (v3.6)" | Out-Null
    } else {
        Write-Host "[!] CleanYourTV.apk not found in apks\ folder!" -ForegroundColor Yellow
    }
    adb shell 'pm unsuspend --user 0 com.gathin.tvhome; pm enable com.gathin.tvhome; pm grant com.gathin.tvhome android.permission.READ_EXTERNAL_STORAGE; pm grant com.gathin.tvhome android.permission.WRITE_EXTERNAL_STORAGE; appops set com.gathin.tvhome MANAGE_EXTERNAL_STORAGE allow; appops set com.gathin.tvhome RUN_IN_BACKGROUND allow; appops set com.gathin.tvhome RUN_ANY_IN_BACKGROUND allow; dumpsys deviceidle whitelist +com.gathin.tvhome; am set-standby-bucket com.gathin.tvhome active' 2>$null | Out-Null
    $cleanConfig = Join-Path $scriptDir "cleanyourtv_config.json"
    if (Test-Path $cleanConfig) {
        $hasCfg = (adb shell "if [ -f /sdcard/Android/data/com.gathin.tvhome/files/config.json ]; then echo EXISTS; fi" 2>$null | Out-String).Trim()
        if ($hasCfg -ne "EXISTS") {
            Write-Host "Applying CleanYourTV hidden-apps configuration (PartnerToken & CastDialServer hidden)..." -ForegroundColor Yellow
            adb push $cleanConfig /data/local/tmp/cleanyourtv_config.json | Out-Null
            adb shell "content write --uri content://com.gathin.tvhome.theme/config.json < /data/local/tmp/cleanyourtv_config.json && rm -f /data/local/tmp/cleanyourtv_config.json; am force-stop com.gathin.tvhome" 2>$null | Out-Null
            Write-Host "   [+] CleanYourTV hidden-apps configuration applied." -ForegroundColor Gray
        } else {
            Write-Host "[SKIP] Existing CleanYourTV config.json preserved on STB." -ForegroundColor DarkGray
        }
    }
}

Write-Host "Removing conflicting launchers and locking $targetLauncherPkg as default HOME..." -ForegroundColor Yellow
$launcherCleanupCmd = "TARGET=$targetLauncherPkg; COMP=$targetHomeComponent; " + 'SEEN=; for p in com.gathin.tvhome com.klevico.monet com.iwedia.ui.rjio.launcher.reliance com.jio.stb.hotellauncher com.spocky.projeng me.efesser.flauncher com.wolf.firelauncher ca.dstudio.atvlauncher.pro ca.dstudio.atvlauncher.free com.google.android.tvlauncher $(cmd package query-activities --brief -a android.intent.action.MAIN -c android.intent.category.HOME 2>/dev/null | grep / | cut -d/ -f1); do case $SEEN in *:$p:*) continue;; esac; SEEN=$SEEN:$p:; case $p in $TARGET|com.android.tv.settings|com.android.settings|com.android.provision|com.google.android.setupwizard|android) continue;; esac; pm path $p >/dev/null 2>&1 || continue; am force-stop $p >/dev/null 2>&1; cmd role remove-role-holder --user 0 android.app.role.HOME $p >/dev/null 2>&1; pm uninstall $p >/dev/null 2>&1; if pm path $p >/dev/null 2>&1; then if pm list packages -e 2>/dev/null | grep -Fx package:$p >/dev/null 2>&1; then echo " [OK] Disabled conflicting launcher: $p"; fi; pm disable-user --user 0 $p >/dev/null 2>&1; pm suspend --user 0 $p >/dev/null 2>&1; pm uninstall -k --user 0 $p >/dev/null 2>&1; am force-stop $p >/dev/null 2>&1; else echo " [OK] Removed conflicting launcher: $p"; fi; done; cmd role clear-role-holders --user 0 android.app.role.HOME >/dev/null 2>&1; cmd role add-role-holder --user 0 android.app.role.HOME $TARGET >/dev/null 2>&1; cmd package set-home-activity --user 0 $COMP >/dev/null 2>&1 || cmd package set-home-activity $COMP >/dev/null 2>&1'
adb shell $launcherCleanupCmd

Write-Host "Applying snappy UI animations, HDMI CEC & display settings..." -ForegroundColor Yellow
adb shell 'settings put secure screensaver_enabled 0; settings put secure screensaver_activate_on_dock 0; settings put secure screensaver_activate_on_sleep 0; settings put global stb_dream_service 0; settings put global stb_dream_service_timeout 2147483647; settings put secure jio_dream_service 1800000; settings put secure sleep_timeout -1; settings put global stay_on_while_plugged_in 1; settings put system screen_off_timeout 2147483647; settings put secure lockscreen.disabled 1; settings put secure install_non_market_apps 1; settings put secure unknown_sources_default_reversed 1; settings put global window_animation_scale 0.5; settings put global transition_animation_scale 0.5; settings put global animator_duration_scale 0.5; settings put global auto_time 1; settings put global ntp_server time.google.com; settings put global ntp_server_list in.pool.ntp.org,time.google.com; settings put global hdmi_control_enabled 1; settings put global hdmi_control_one_touch_play_enabled 1; settings put global jio_talkback_enabled 0; settings put system sound_effects_enabled 1' 2>$null | Out-Null
if ($launcherInput -eq "2") {
    adb shell 'settings put secure enabled_notification_listeners com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener:com.klevico.monet/com.klevico.monet.LauncherNotificationListenerService:com.stb.smartremote/com.stb.smartremote.MediaNotificationListener; cmd notification allow_listener com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener; cmd notification allow_listener com.klevico.monet/com.klevico.monet.LauncherNotificationListenerService; cmd notification allow_listener com.stb.smartremote/com.stb.smartremote.MediaNotificationListener' 2>$null | Out-Null
    Write-Host "[OK] Monet Launcher locked as default home (Notification Access + 0.5x animations)." -ForegroundColor Green
} elseif ($launcherInput -eq "3") {
    adb shell 'settings put secure enabled_notification_listeners com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener:com.stb.smartremote/com.stb.smartremote.MediaNotificationListener; cmd notification disallow_listener com.klevico.monet/com.klevico.monet.LauncherNotificationListenerService; cmd notification allow_listener com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener; cmd notification allow_listener com.stb.smartremote/com.stb.smartremote.MediaNotificationListener' 2>$null | Out-Null
    Write-Host "[OK] Jio Stock Launcher preserved as default home with snappy 0.5x animations." -ForegroundColor Green
} else {
    adb shell 'settings put secure enabled_notification_listeners com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener:com.stb.smartremote/com.stb.smartremote.MediaNotificationListener; cmd notification disallow_listener com.klevico.monet/com.klevico.monet.LauncherNotificationListenerService; cmd notification allow_listener com.jio.controlcentre/com.jio.controlcentre.services.notification.SystemNotificationListener; cmd notification allow_listener com.stb.smartremote/com.stb.smartremote.MediaNotificationListener' 2>$null | Out-Null
    Write-Host "[OK] CleanYourTV Launcher locked as default home with snappy 0.5x animations." -ForegroundColor Green
}

Write-Host "`n===============================================================================" -ForegroundColor Cyan
Write-Host "[PHASE 4/10] Enforcing Zero Accessibility for Instant Volume Ramping..." -ForegroundColor Green
Write-Host "===============================================================================" -ForegroundColor Cyan
adb shell 'settings put secure accessibility_enabled 0; settings delete secure enabled_accessibility_services' 2>$null | Out-Null
Write-Host "[OK] Accessibility overhead disabled (volume button hold ramps instantly)." -ForegroundColor Green

Write-Host "`n===============================================================================" -ForegroundColor Cyan
Write-Host "[PHASE 5/10] Setting Up Jio SSO Login & Voice Services..." -ForegroundColor Green
Write-Host "===============================================================================" -ForegroundColor Cyan
adb shell pm trim-caches 512M 2>$null | Out-Null
$ssoApk = Join-Path $apksDir "jio_sso_base.apk"
Install-ApkIfNeeded -ApkPath $ssoApk -Pkg "com.media.jio.sso.stb" -TargetCode 6116 -Label "Jio SSO Account (v6.1.16)" | Out-Null
$vaApk = Join-Path $apksDir "voiceassist_base.apk"
Install-ApkIfNeeded -ApkPath $vaApk -Pkg "com.android.app.jio.voiceassist" -TargetCode 482 -Label "Jio Voice Assistant (v4.2.0.1)" | Out-Null
adb shell 'pm unsuspend --user 0 com.media.jio.sso.stb; pm enable com.media.jio.sso.stb; dumpsys deviceidle whitelist +com.media.jio.sso.stb; pm unsuspend --user 0 com.android.app.jio.voiceassist; pm enable com.android.app.jio.voiceassist; pm grant com.android.app.jio.voiceassist android.permission.RECORD_AUDIO; appops set com.android.app.jio.voiceassist RECORD_AUDIO allow; appops set com.android.app.jio.voiceassist RUN_IN_BACKGROUND allow; appops set com.android.app.jio.voiceassist RUN_ANY_IN_BACKGROUND allow; dumpsys deviceidle whitelist +com.android.app.jio.voiceassist; am set-standby-bucket com.android.app.jio.voiceassist active' 2>$null | Out-Null
$backupAb = Join-Path $scriptDir "sso_backup.ab"
if (Test-Path $backupAb) {
    Write-Host "Restoring custom subscriber login session..." -ForegroundColor Yellow
    $ssoProc = Start-Process -FilePath "adb" -ArgumentList "restore `"$backupAb`"" -PassThru -NoNewWindow
    adb shell 'i=0; seen=0; while [ $i -lt 80 ]; do out=$(dumpsys window displays windows 2>/dev/null); case $out in *mCurrentFocus=*BackupRestoreConfirmation*) seen=1; input tap 1440 1032; break ;; esac; i=$((i+1)); usleep 50000; done; if [ $seen -eq 1 ]; then j=0; while [ $j -lt 40 ]; do out=$(dumpsys window displays windows 2>/dev/null); case $out in *BackupRestoreConfirmation*) ;; *) break ;; esac; if [ $j -eq 8 ]; then input tap 1440 1032; fi; j=$((j+1)); usleep 80000; done; fi' 2>$null | Out-Null
    if ($ssoProc -and -not $ssoProc.HasExited) {
        if (-not $ssoProc.WaitForExit(1500)) {
            Stop-Process -Id $ssoProc.Id -Force -ErrorAction SilentlyContinue
        }
    }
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
    adb disconnect $targetSerial 2>$null | Out-Null
    adb connect $targetSerial 2>$null | Out-Null
}
if ((Get-InstalledVersionCode -Pkg "com.stb.smartremote") -lt 64) {
    adb shell 'am force-stop com.stb.smartremote; pm trim-caches 512M' 2>$null | Out-Null
    Start-Sleep -Seconds 1
}
$smartRemoteApk = Join-Path $apksDir "SmartRemoteService.apk"
Install-ApkIfNeeded -ApkPath $smartRemoteApk -Pkg "com.stb.smartremote" -TargetCode 64 -Label "SmartRemoteService (v2.73)" | Out-Null
$inputHelper = Join-Path $scriptDir "input_helper.dex"
if (Test-Path $inputHelper) {
    adb push $inputHelper /data/local/tmp/input_helper.dex | Out-Null
}
adb shell 'pm unsuspend --user 0 com.stb.smartremote; pm enable com.stb.smartremote; chmod 777 /data/local/tmp/input_helper.dex 2>/dev/null; pm grant com.stb.smartremote android.permission.RECORD_AUDIO; pm grant com.stb.smartremote android.permission.READ_LOGS; pm grant com.stb.smartremote android.permission.WRITE_SECURE_SETTINGS; pm grant com.stb.smartremote android.permission.READ_EXTERNAL_STORAGE; pm grant com.stb.smartremote android.permission.WRITE_EXTERNAL_STORAGE; appops set com.stb.smartremote SYSTEM_ALERT_WINDOW allow; appops set com.stb.smartremote MANAGE_EXTERNAL_STORAGE allow; appops set com.stb.smartremote RUN_IN_BACKGROUND allow; appops set com.stb.smartremote RUN_ANY_IN_BACKGROUND allow; appops set com.stb.smartremote START_FOREGROUND allow' 2>$null | Out-Null
adb shell 'appops set com.stb.smartremote PROJECT_MEDIA allow; appops set com.stb.smartremote WRITE_SETTINGS allow; appops set com.stb.smartremote RECORD_AUDIO allow; appops set com.stb.smartremote TAKE_AUDIO_FOCUS allow; appops set com.stb.smartremote WRITE_CLIPBOARD allow; dumpsys deviceidle whitelist +com.stb.smartremote; am set-standby-bucket com.stb.smartremote active; cmd notification allow_listener com.stb.smartremote/com.stb.smartremote.MediaNotificationListener; settings put secure voice_recognition_service com.android.app.jio.voiceassist/com.android.app.jio.voiceassist.voice.VoiceService.VoiceServiceWrapper; settings delete secure jio_key_block; settings delete secure jio_block_activity; settings put global wifi_scan_always_enabled 1; settings put global wifi_scan_throttle_enabled 0; settings put global wifi_wakeup_enabled 1; settings put global wifi_sleep_policy 2; settings put global wifi_on 1; settings put global network_avoid_bad_wifi 0' 2>$null | Out-Null
Write-Host "[OK] Remote Key Mapper v2.73 installed & configured (service starts in Phase 10)." -ForegroundColor Green

Write-Host "`n===============================================================================" -ForegroundColor Cyan
Write-Host "[PHASE 7/10] Installing Google Cast Receiver & Discovery Switch..." -ForegroundColor Green
Write-Host "===============================================================================" -ForegroundColor Cyan
adb get-state 2>$null | Out-Null
if ($LASTEXITCODE -ne 0 -and $targetSerial -match ":") {
    adb disconnect $targetSerial 2>$null | Out-Null
    adb connect $targetSerial 2>$null | Out-Null
}
adb shell 'pm unsuspend --user 0 com.google.android.apps.mediashell; pm enable com.google.android.apps.mediashell' 2>$null | Out-Null
$castApk = Join-Path $apksDir "GoogleCast_v1.68.410410_armeabi-v7a.apk"
Install-ApkIfNeeded -ApkPath $castApk -Pkg "com.google.android.apps.mediashell" -TargetCode 410410110 -Label "Google Cast Receiver (v1.68)" | Out-Null
$switchApk = Join-Path $apksDir "CastDiscoverySwitch.apk"
Install-ApkIfNeeded -ApkPath $switchApk -Pkg "com.stb.casttoggle" -TargetCode 9 -Label "Cast Discovery Switch (v1.8)" | Out-Null
adb shell 'pm enable com.stb.casttoggle; pm grant com.google.android.apps.mediashell android.permission.READ_PHONE_STATE; pm grant com.google.android.apps.mediashell android.permission.READ_EXTERNAL_STORAGE; pm grant com.google.android.apps.mediashell android.permission.WRITE_EXTERNAL_STORAGE; appops set com.google.android.apps.mediashell SYSTEM_ALERT_WINDOW allow; appops set com.google.android.apps.mediashell RUN_IN_BACKGROUND allow; appops set com.google.android.apps.mediashell RUN_ANY_IN_BACKGROUND allow; appops set com.google.android.apps.mediashell START_FOREGROUND allow; appops set com.stb.casttoggle SYSTEM_ALERT_WINDOW allow; appops set com.stb.casttoggle RUN_IN_BACKGROUND allow; appops set com.stb.casttoggle RUN_ANY_IN_BACKGROUND allow; appops set com.stb.casttoggle START_FOREGROUND allow' 2>$null | Out-Null
adb shell 'dumpsys deviceidle whitelist +com.google.android.apps.mediashell; dumpsys deviceidle whitelist +com.stb.casttoggle; am set-standby-bucket com.google.android.apps.mediashell active; am set-standby-bucket com.stb.casttoggle active; settings put global device_name ''Jio 4K TV''; settings put global google_cast_status 1; am startservice com.google.android.apps.mediashell/.CastReceiverProxyService || am startservice com.google.android.apps.mediashell/com.google.android.apps.cast.CastReceiverProxyService' 2>$null | Out-Null
Write-Host "[OK] Google Cast receiver active as 'Jio 4K TV'." -ForegroundColor Green

Write-Host "`n===============================================================================" -ForegroundColor Cyan
Write-Host "[PHASE 8/10] Installing AdGuard Encrypted Private DNS (Port 853 DoT)..." -ForegroundColor Green
Write-Host "===============================================================================" -ForegroundColor Cyan
$dnsApk = Join-Path $apksDir "AdGuardDNS.apk"
if (Test-Path $dnsApk) {
    Install-ApkIfNeeded -ApkPath $dnsApk -Pkg "com.adguard.dnstoggle" -TargetCode 5 -Label "AdGuard DNS Toggle (v2.2)" | Out-Null
    adb shell 'pm enable com.adguard.dnstoggle; pm grant com.adguard.dnstoggle android.permission.WRITE_SECURE_SETTINGS; appops set com.adguard.dnstoggle SYSTEM_ALERT_WINDOW allow; appops set com.adguard.dnstoggle RUN_IN_BACKGROUND allow; appops set com.adguard.dnstoggle RUN_ANY_IN_BACKGROUND allow; appops set com.adguard.dnstoggle START_FOREGROUND allow; dumpsys deviceidle whitelist +com.adguard.dnstoggle; am set-standby-bucket com.adguard.dnstoggle active; settings put global private_dns_mode hostname; settings put global private_dns_specifier dns.adguard-dns.com' 2>$null | Out-Null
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
$jtvApk = Join-Path $apksDir "JTV-v1.5.12.apk"
if (Test-Path $jtvApk) {
    $curJtv = Get-InstalledVersionCode -Pkg "com.fenyx.jtv"
    if ($curJtv -gt 23) {
        Write-Host "[*] Replacing JTV beta (vCode $curJtv) with stable Universal Live TV (JTV v1.5.12)..." -ForegroundColor Yellow
        adb shell pm uninstall com.fenyx.jtv 2>$null | Out-Null
        if ($script:PkgVersionMap -and $script:PkgVersionMap.ContainsKey("com.fenyx.jtv")) { $script:PkgVersionMap.Remove("com.fenyx.jtv") }
        Invoke-PushInstallApk -ApkPath $jtvApk | Out-Null
    } else {
        Install-ApkIfNeeded -ApkPath $jtvApk -Pkg "com.fenyx.jtv" -TargetCode 23 -Label "Universal Live TV (JTV v1.5.12)" | Out-Null
    }
}
$castleApk = Join-Path $apksDir "castle.apk"
Install-ApkIfNeeded -ApkPath $castleApk -Pkg "com.gxnet.castle.indiatv" -TargetCode 38 -Label "Castle TV (v1.1.6)" | Out-Null
$shizukuApk = Join-Path $apksDir "Shizuku.apk"
if (Test-Path $shizukuApk) {
    Install-ApkIfNeeded -ApkPath $shizukuApk -Pkg "moe.shizuku.privileged.api" -TargetCode 1086 -Label "Shizuku (v13.6.0)" | Out-Null
    adb shell 'pm enable moe.shizuku.privileged.api; pm grant moe.shizuku.privileged.api android.permission.WRITE_SECURE_SETTINGS; appops set moe.shizuku.privileged.api RUN_IN_BACKGROUND allow; appops set moe.shizuku.privileged.api RUN_ANY_IN_BACKGROUND allow; appops set moe.shizuku.privileged.api START_FOREGROUND allow; dumpsys deviceidle whitelist +moe.shizuku.privileged.api; am set-standby-bucket moe.shizuku.privileged.api active' 2>$null | Out-Null
}
adb shell 'lib=$(dirname $(pm path moe.shizuku.privileged.api | cut -d: -f2))/lib/arm/libshizuku.so; [ -f "$lib" ] && $lib' 2>$null | Out-Null
$auroraApk = Join-Path $apksDir "AuroraStore.apk"
if (Test-Path $auroraApk) {
    Install-ApkIfNeeded -ApkPath $auroraApk -Pkg "com.aurora.store" -TargetCode 76 -Label "Aurora Store (v4.8.4)" | Out-Null
    adb shell 'pm enable com.aurora.store; appops set com.aurora.store REQUEST_INSTALL_PACKAGES allow; appops set com.aurora.store MANAGE_EXTERNAL_STORAGE allow; appops set com.aurora.store SYSTEM_ALERT_WINDOW allow; appops set com.aurora.store RUN_IN_BACKGROUND allow; appops set com.aurora.store RUN_ANY_IN_BACKGROUND allow; pm grant com.aurora.store moe.shizuku.manager.permission.API_V23; pm grant com.aurora.store android.permission.READ_EXTERNAL_STORAGE; pm grant com.aurora.store android.permission.WRITE_EXTERNAL_STORAGE; dumpsys deviceidle whitelist +com.aurora.store; am set-standby-bucket com.aurora.store active' 2>$null | Out-Null
}
$installerApk = Join-Path $apksDir "UniversalAppInstaller.apk"
if (Test-Path $installerApk) {
    Install-ApkIfNeeded -ApkPath $installerApk -Pkg "com.stb.pkginstaller" -TargetCode 4 -Label "Universal App Installer (v1.3)" | Out-Null
    adb shell 'pm unsuspend --user 0 com.stb.pkginstaller; pm enable com.stb.pkginstaller; appops set com.stb.pkginstaller MANAGE_EXTERNAL_STORAGE allow; appops set com.stb.pkginstaller REQUEST_INSTALL_PACKAGES allow; appops set com.stb.pkginstaller RUN_IN_BACKGROUND allow; appops set com.stb.pkginstaller RUN_ANY_IN_BACKGROUND allow; appops set com.stb.pkginstaller START_FOREGROUND allow; pm grant com.stb.pkginstaller moe.shizuku.manager.permission.API_V23; pm grant com.stb.pkginstaller android.permission.READ_EXTERNAL_STORAGE; pm grant com.stb.pkginstaller android.permission.WRITE_EXTERNAL_STORAGE; dumpsys deviceidle whitelist +com.stb.pkginstaller; am set-standby-bucket com.stb.pkginstaller active; [ -f /data/local/tmp/input_helper.dex ] && app_process -Djava.class.path=/data/local/tmp/input_helper.dex /system/bin com.stb.smartremote.InputHelper --set-preferred-installer' 2>$null | Out-Null
}
$storeApk = Join-Path $apksDir "JioAppStore.apk"
if (Test-Path $storeApk) {
    Install-ApkIfNeeded -ApkPath $storeApk -Pkg "com.stb.appstore" -TargetCode 46 -Label "Jio App Store (v2.44)" | Out-Null
    adb shell 'pm unsuspend --user 0 com.stb.appstore; pm enable com.stb.appstore; appops set com.stb.appstore MANAGE_EXTERNAL_STORAGE allow; appops set com.stb.appstore REQUEST_INSTALL_PACKAGES allow; appops set com.stb.appstore RUN_IN_BACKGROUND allow; appops set com.stb.appstore RUN_ANY_IN_BACKGROUND allow; appops set com.stb.appstore START_FOREGROUND allow; pm grant com.stb.appstore moe.shizuku.manager.permission.API_V23; pm grant com.stb.appstore android.permission.READ_EXTERNAL_STORAGE; pm grant com.stb.appstore android.permission.WRITE_EXTERNAL_STORAGE; dumpsys deviceidle whitelist +com.stb.appstore; am set-standby-bucket com.stb.appstore active' 2>$null | Out-Null
}
Install-ApkIfNeeded -ApkPath (Join-Path $apksDir "AnExplorer.apk") -Pkg "dev.dworks.apps.anexplorer.pro" -TargetCode 64 -Label "AnExplorer File Manager (v3.9)" | Out-Null
Install-ApkIfNeeded -ApkPath (Join-Path $apksDir "MyJio.apk") -Pkg "com.jio.myjiotv" -TargetCode 207 -Label "MyJio / JioCinema (v6.0.38)" | Out-Null
Install-ApkIfNeeded -ApkPath (Join-Path $apksDir "JioTVPlus.apk") -Pkg "com.jio.media.jiotvplus" -TargetCode 321 -Label "JioTV+ (v2.6.7)" | Out-Null
Install-ApkIfNeeded -ApkPath (Join-Path $apksDir "JioHotstar.apk") -Pkg "in.startv.hotstar" -TargetCode 4727 -Label "JioHotstar (v26.10.26.1)" | Out-Null
Install-ApkIfNeeded -ApkPath (Join-Path $apksDir "JioSaavn.apk") -Pkg "com.jio.media.jiobeats" -TargetCode 30000049 -Label "JioSaavn (v5.9.1)" | Out-Null
Write-Host "[OK] Essential apps & tools ready." -ForegroundColor Green

Write-Host "`n===============================================================================" -ForegroundColor Cyan
Write-Host "[PHASE 10/10] Starting SmartRemoteService & Launching Home Launcher..." -ForegroundColor Green
Write-Host "===============================================================================" -ForegroundColor Cyan
adb get-state 2>$null | Out-Null
if ($LASTEXITCODE -ne 0 -and $targetSerial -match ":") {
    adb disconnect $targetSerial 2>$null | Out-Null
    adb connect $targetSerial 2>$null | Out-Null
}
if ($launcherInput -eq "2") {
    adb shell 'am start-foreground-service -n com.stb.smartremote/.RemoteKeyService && am start -n com.klevico.monet/.HomeActivity' 2>$null | Out-Null
    $p10Label = "Monet Launcher"
} elseif ($launcherInput -eq "3") {
    adb shell 'am start-foreground-service -n com.stb.smartremote/.RemoteKeyService && (am start -n com.iwedia.ui.rjio.launcher.reliance/com.iwedia.ui.rjio.launcher.ui.intro.IntroActivity || am start -a android.intent.action.MAIN -c android.intent.category.HOME)' 2>$null | Out-Null
    $p10Label = "Jio Stock Launcher"
} else {
    adb shell 'am start-foreground-service -n com.stb.smartremote/.RemoteKeyService && am start -n com.gathin.tvhome/.MainActivity' 2>$null | Out-Null
    $p10Label = "CleanYourTV Launcher"
}
if ($LASTEXITCODE -eq 0) {
    Write-Host "[OK] SmartRemoteService active & $p10Label opened." -ForegroundColor Green
} else {
    Write-Host "[!] Launch command finished with warnings (check STB connection)." -ForegroundColor Yellow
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
