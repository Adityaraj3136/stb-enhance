# Reliance Jio STB - Windows PC Offline Dependency Downloader (Run ONCE with Internet)
# Created by Sparky
# DISCLAIMER: For personal/educational use only. Do not misuse.
# Do not modify or redistribute without permission from the owner (Sparky).
$ErrorActionPreference = "Continue"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$toolsDir = Join-Path $scriptDir "tools"
$apksDir = Join-Path $scriptDir "apks"
$unlockDir = if (Test-Path (Join-Path $scriptDir "ADB_Unlock")) {
    Join-Path $scriptDir "ADB_Unlock"
} else {
    Join-Path $scriptDir "adb_unlock"
}

Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "   Reliance Jio STB - PC Dependency Downloader (Windows / Online)   " -ForegroundColor Cyan
Write-Host "   Created by Sparky                                                 " -ForegroundColor Yellow
Write-Host "   Run this ONCE with internet before running UNLOCK_ADB offline.    " -ForegroundColor DarkGray
Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host ""

$hasError = $false

# 1. ADB (Bundled Portable / System / Auto-Download official Google platform-tools)
Write-Host "[1/4] Checking ADB (Android Platform-Tools)..." -ForegroundColor Green
$bundledAdb = Join-Path $toolsDir "platform-tools\adb.exe"
if (Test-Path $bundledAdb) {
    Write-Host " [OK] Bundled portable ADB found: $bundledAdb" -ForegroundColor Green
} elseif (Get-Command adb -ErrorAction SilentlyContinue) {
    $sysAdb = (Get-Command adb).Source
    Write-Host " [OK] System ADB found in PATH: $sysAdb" -ForegroundColor Green
} else {
    Write-Host " [*] Downloading official Google platform-tools for Windows..." -ForegroundColor Yellow
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        if (-not (Test-Path $toolsDir)) { New-Item -ItemType Directory -Path $toolsDir -Force | Out-Null }
        $zip = Join-Path $env:TEMP "platform-tools-windows.zip"
        Invoke-WebRequest -Uri "https://dl.google.com/android/repository/platform-tools-latest-windows.zip" -OutFile $zip -UseBasicParsing
        Expand-Archive -Path $zip -DestinationPath $toolsDir -Force
        Remove-Item $zip -Force -ErrorAction SilentlyContinue
        if (Test-Path $bundledAdb) {
            Write-Host " [OK] Google platform-tools downloaded to $toolsDir\platform-tools" -ForegroundColor Green
        } else {
            Write-Host " [ERROR] Extraction completed, but adb.exe was not found." -ForegroundColor Red
            $hasError = $true
        }
    } catch {
        Write-Host " [ERROR] Failed to download platform-tools: $($_.Exception.Message)" -ForegroundColor Red
        $hasError = $true
    }
}
Write-Host ""

# 2. Python 3
Write-Host "[2/4] Checking Python 3..." -ForegroundColor Green
$pyExe = $null
if (Get-Command python -ErrorAction SilentlyContinue) {
    $pyExe = "python"
} elseif (Get-Command py -ErrorAction SilentlyContinue) {
    $pyExe = "py"
}

if (-not $pyExe) {
    Write-Host " [!] Python 3 was not found in PATH." -ForegroundColor Yellow
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        $ans = (Read-Host "Install Python 3.12 via winget now? (Y/n)").Trim()
        if ([string]::IsNullOrWhiteSpace($ans) -or $ans -match "^[Yy]$") {
            winget install -e --id Python.Python.3.12 --accept-source-agreements --accept-package-agreements
            # Refresh PATH for current session
            $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")
            if (Get-Command python -ErrorAction SilentlyContinue) { $pyExe = "python" }
            elseif (Get-Command py -ErrorAction SilentlyContinue) { $pyExe = "py" }
        }
    } else {
        Write-Host " [ERROR] Install Python 3 from https://www.python.org/downloads/ (check 'Add python.exe to PATH')." -ForegroundColor Red
    }
}

if ($pyExe) {
    $pyVer = (& $pyExe --version 2>&1 | Out-String).Trim()
    Write-Host " [OK] Python detected: $pyVer ($pyExe)" -ForegroundColor Green
} else {
    Write-Host " [ERROR] Python 3 is required for UNLOCK_ADB.bat." -ForegroundColor Red
    $hasError = $true
}
Write-Host ""

# 3. pycryptodome (required by pass_front.py for offline AES netcheck spoof)
Write-Host "[3/4] Checking/installing 'pycryptodome'..." -ForegroundColor Green
if ($pyExe) {
    & $pyExe -c "from Crypto.Cipher import AES" 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host " [OK] pycryptodome already installed." -ForegroundColor Green
    } else {
        Write-Host " [*] Installing pycryptodome via pip..." -ForegroundColor Yellow
        & $pyExe -m pip install --upgrade pip 2>$null | Out-Null
        & $pyExe -m pip install pycryptodome
        & $pyExe -c "from Crypto.Cipher import AES" 2>$null
        if ($LASTEXITCODE -eq 0) {
            Write-Host " [OK] pycryptodome installed and verified." -ForegroundColor Green
        } else {
            Write-Host " [ERROR] Failed to install pycryptodome." -ForegroundColor Red
            $hasError = $true
        }
    }
} else {
    Write-Host " [SKIP] Cannot install pycryptodome without Python 3." -ForegroundColor DarkGray
}
Write-Host ""

# 4. Verify required local unlock & setup files
Write-Host "[4/4] Verifying local unlock & setup files..." -ForegroundColor Green
$requiredUnlock = @("cwmp_acs.py", "fake_dns.py", "pass_front.py", "acs_chain.pem")
foreach ($f in $requiredUnlock) {
    $p = Join-Path $unlockDir $f
    if (Test-Path $p) {
        Write-Host " [OK] $f" -ForegroundColor Green
    } else {
        Write-Host " [MISSING] $p" -ForegroundColor Red
        $hasError = $true
    }
}

$coreFiles = @(
    @{ Path = (Join-Path $scriptDir "configs\input_helper.dex"); Label = "configs\input_helper.dex" },
    @{ Path = (Join-Path $apksDir "SmartRemoteService.apk"); Label = "apks\SmartRemoteService.apk" },
    @{ Path = (Join-Path $apksDir "CleanYourTV.apk"); Label = "apks\CleanYourTV.apk" },
    @{ Path = (Join-Path $apksDir "MonetLauncher.apk"); Label = "apks\MonetLauncher.apk" },
    @{ Path = (Join-Path $apksDir "JioAppStore.apk"); Label = "apks\JioAppStore.apk" },
    @{ Path = (Join-Path $apksDir "UniversalAppInstaller.apk"); Label = "apks\UniversalAppInstaller.apk" },
    @{ Path = (Join-Path $apksDir "AdGuardDNS.apk"); Label = "apks\AdGuardDNS.apk" },
    @{ Path = (Join-Path $apksDir "CastDiscoverySwitch.apk"); Label = "apks\CastDiscoverySwitch.apk" },
    @{ Path = (Join-Path $apksDir "Shizuku.apk"); Label = "apks\Shizuku.apk" },
    @{ Path = (Join-Path $apksDir "smarttube.apk"); Label = "apks\smarttube.apk" },
    @{ Path = (Join-Path $apksDir "JTV-v2.0-beta.37.apk"); Label = "apks\JTV-v2.0-beta.37.apk" },
    @{ Path = (Join-Path $apksDir "castle.apk"); Label = "apks\castle.apk" }
)
foreach ($item in $coreFiles) {
    if (Test-Path $item.Path) {
        Write-Host " [OK] $($item.Label)" -ForegroundColor Green
    } else {
        Write-Host " [WARN] Missing optional/setup file: $($item.Label)" -ForegroundColor Yellow
    }
}
Write-Host ""

if ($hasError) {
    Write-Host "=====================================================================" -ForegroundColor Red
    Write-Host "  One or more required dependencies failed. Check errors above." -ForegroundColor Red
    Write-Host "=====================================================================" -ForegroundColor Red
    Read-Host "Press ENTER to exit..."
    exit 1
}

Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "  READY FOR OFFLINE UNLOCK!" -ForegroundColor Green
Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "  You can now disconnect from the internet (offline router/WAN off)" -ForegroundColor White
Write-Host "  and run: UNLOCK_ADB.bat" -ForegroundColor Yellow
Write-Host "  After unlock, reconnect to internet and run: 1_CLICK_FULL_SETUP.bat" -ForegroundColor White
Write-Host "=====================================================================" -ForegroundColor Cyan
Read-Host "Press ENTER to exit..."
