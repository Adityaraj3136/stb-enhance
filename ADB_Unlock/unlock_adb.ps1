# Reliance Jio STB (JMSB200A / JMSD200A) - Docker-Free TR-069 ADB Unlocker
# Uses local CWMP ACS (cwmp_acs.py) + TLS Proxy (pass_front.py) + Fake DNS (fake_dns.py)
# Adapted from ramneet4002/STB-Comprehensive-Guide (pure Python, zero Docker required).

$ErrorActionPreference = "Stop"

Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "   Reliance Jio STB - Pure-Python TR-069 ADB Unlocker (No Docker)    " -ForegroundColor Cyan
Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host ""

$pythonCmd = Get-Command python -ErrorAction SilentlyContinue
if (-not $pythonCmd) {
    Write-Host "[ERROR] 'python' not found in PATH! Install Python 3.x and re-run." -ForegroundColor Red
    Read-Host "Press Enter to exit..."
    exit 1
}

$adbCmd = Get-Command adb -ErrorAction SilentlyContinue
if (-not $adbCmd) {
    Write-Host "[ERROR] 'adb' not found in PATH! Install Android platform-tools and add adb.exe to PATH." -ForegroundColor Red
    Read-Host "Press Enter to exit..."
    exit 1
}

# Verify pycryptodome (needed by pass_front.py for /common/v1/network/check AES response)
& python -c "from Crypto.Cipher import AES" 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "[*] Installing missing 'pycryptodome' package..." -ForegroundColor Yellow
    & python -m pip install pycryptodome
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[ERROR] Failed to install pycryptodome via pip." -ForegroundColor Red
        Read-Host "Press Enter to exit..."
        exit 1
    }
}

# Detect candidate IPv4 LAN addresses (prefer Ethernet adapter for STB router link)
$netIPs = Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue |
    Where-Object { $_.IPAddress -ne "127.0.0.1" -and $_.IPAddress -notlike "169.254.*" } |
    Select-Object InterfaceAlias, IPAddress

$defaultIp = ($netIPs | Where-Object { $_.InterfaceAlias -match "Ethernet" } | Select-Object -First 1).IPAddress
if (-not $defaultIp) {
    $defaultIp = ($netIPs | Select-Object -First 1).IPAddress
}

if ($netIPs) {
    Write-Host "Detected PC IPv4 addresses:" -ForegroundColor Yellow
    foreach ($n in $netIPs) {
        Write-Host ("  - {0,-28} {1}" -f $n.InterfaceAlias, $n.IPAddress) -ForegroundColor White
    }
    Write-Host ""
}

$pcIpInput = Read-Host "Enter your PC Ethernet LAN IP facing the STB [$defaultIp]"
$pcIp = if ([string]::IsNullOrWhiteSpace($pcIpInput)) { $defaultIp } else { $pcIpInput.Trim() }
if ([string]::IsNullOrWhiteSpace($pcIp)) {
    Write-Host "[ERROR] PC LAN IP is required." -ForegroundColor Red
    exit 1
}

$cwmpScript = Join-Path $PSScriptRoot "cwmp_acs.py"
$dnsScript  = Join-Path $PSScriptRoot "fake_dns.py"
$cwmpLog    = Join-Path $PSScriptRoot "cwmp_acs.log"
$frontLog   = Join-Path $PSScriptRoot "pass_front.log"

$cwmpLogStartLines = if (Test-Path $cwmpLog) { (Get-Content $cwmpLog).Count } else { 0 }
$frontLogStartLines = if (Test-Path $frontLog) { (Get-Content $frontLog).Count } else { 0 }

$cwmpProc = $null
$dnsProc  = $null

function Stop-UnlockServers {
    if ($dnsProc -and -not $dnsProc.HasExited) {
        Stop-Process -Id $dnsProc.Id -Force -ErrorAction SilentlyContinue
    }
    if ($cwmpProc -and -not $cwmpProc.HasExited) {
        Stop-Process -Id $cwmpProc.Id -Force -ErrorAction SilentlyContinue
    }
    $scriptEscaped = [regex]::Escape($PSScriptRoot)
    Get-CimInstance Win32_Process -Filter "Name='python.exe'" -ErrorAction SilentlyContinue |
        Where-Object { $_.CommandLine -match $scriptEscaped -and $_.CommandLine -match "pass_front\.py|cwmp_acs\.py|fake_dns\.py" } |
        ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
}

try {
    Write-Host ""
    Write-Host "[1/4] Starting local CWMP ACS (127.0.0.1:7547)..." -ForegroundColor Green
    $cwmpProc = Start-Process -FilePath "python" -ArgumentList "`"$cwmpScript`"" -WorkingDirectory $PSScriptRoot -WindowStyle Hidden -PassThru
    Start-Sleep -Seconds 1

    Write-Host "[2/4] Starting Fake DNS (:53 -> $pcIp) + TLS Proxy (:8443, :9443)..." -ForegroundColor Green
    $dnsOut = Join-Path $PSScriptRoot "fake_dns.log"
    $dnsErr = Join-Path $PSScriptRoot "fake_dns_err.log"
    $dnsProc = Start-Process -FilePath "python" -ArgumentList "`"$dnsScript`" $pcIp" -WorkingDirectory $PSScriptRoot -RedirectStandardOutput $dnsOut -RedirectStandardError $dnsErr -WindowStyle Hidden -PassThru
    Start-Sleep -Seconds 2

    if ($cwmpProc.HasExited -or $dnsProc.HasExited) {
        Write-Host "[ERROR] A server exited unexpectedly. Check cwmp_acs.log / fake_dns.log (is port 53 or 7547 already in use?)." -ForegroundColor Red
        if (Test-Path $dnsOut) { Get-Content $dnsOut | Select-Object -Last 20 }
        exit 1
    }

    Write-Host ""
    Write-Host "=====================================================================" -ForegroundColor Yellow
    Write-Host " NOW CONFIGURE ROUTER + JIO STB:" -ForegroundColor Yellow
    Write-Host "=====================================================================" -ForegroundColor Yellow
    Write-Host " 1. Connect PC Ethernet & STB Ethernet to the SAME router, and" -ForegroundColor White
    Write-Host "    DISABLE INTERNET on that router (WAN off / unplugged)." -ForegroundColor White
    Write-Host " 2. On Jio STB: Jio Settings -> Network -> Ethernet -> IP settings" -ForegroundColor White
    Write-Host "    -> Static -> keep STB IP / Gateway / Prefix," -ForegroundColor White
    Write-Host "    -> set DNS 1 = $pcIp" -ForegroundColor Cyan
    Write-Host " 3. RESTART the Jio STB (System -> Restart or power cycle)." -ForegroundColor White
    Write-Host "=====================================================================" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "[3/4] Waiting for TR-069 CWMP Inform & USBDebugging=true unlock..." -ForegroundColor Green
    Write-Host "      (Press Ctrl+C to abort, or press Enter once ADB is unlocked manually)" -ForegroundColor DarkGray

    $unlocked = $false
    $detectedStbIp = $null
    while (-not $unlocked) {
        Start-Sleep -Seconds 2
        if (Test-Path $cwmpLog) {
            $newCwmpLines = Get-Content $cwmpLog | Select-Object -Skip $cwmpLogStartLines
            if ($newCwmpLines -match "\*\*\* SUCCESS on set_usb_only! \*\*\*") {
                $unlocked = $true
                Write-Host "[OK] TR-069 SetParameterValues(USBDebugging=true) SUCCEEDED!" -ForegroundColor Green
            }
        }
        if (-not $detectedStbIp -and (Test-Path $frontLog)) {
            $newFrontLines = Get-Content $frontLog | Select-Object -Skip $frontLogStartLines
            foreach ($line in $newFrontLines) {
                if ($line -match "(\d+\.\d+\.\d+\.\d+):\d+\s+>>>") {
                    $detectedStbIp = $matches[1]
                    Write-Host "[*] Detected STB CWMP connection from: $detectedStbIp" -ForegroundColor Cyan
                    break
                }
            }
        }
        try {
            if ([Console]::KeyAvailable) {
                $k = [Console]::ReadKey($true)
                if ($k.Key -eq "Enter") { break }
            }
        } catch { }
    }

    Write-Host ""
    $promptLabel = if ($detectedStbIp) { "Enter Jio STB IP Address [$detectedStbIp]" } else { "Enter Jio STB IP Address" }
    $stbIpInput = Read-Host $promptLabel
    $stbIp = if ([string]::IsNullOrWhiteSpace($stbIpInput)) { $detectedStbIp } else { $stbIpInput.Trim() }
    if ([string]::IsNullOrWhiteSpace($stbIp)) {
        Write-Host "[ERROR] STB IP is required to connect ADB." -ForegroundColor Red
        exit 1
    }

    Write-Host ""
    Write-Host "[4/4] Connecting ADB to ${stbIp}:5555..." -ForegroundColor Green
    & adb connect "${stbIp}:5555"
    $devState = (& adb devices | Select-String "${stbIp}:5555")
    if ($devState -match "unauthorized") {
        Write-Host ""
        Write-Host "[ACTION REQUIRED ON TV] Check '[x] Always allow from this computer' and select OK!" -ForegroundColor Yellow
        Read-Host "Press Enter after clicking OK on the TV"
    }

    $target = "${stbIp}:5555"
    $finalState = (& adb devices | Select-String $target)
    if ($finalState -notmatch "\tdevice$") {
        Write-Host "[WARN] STB is not in 'device' state yet: $finalState" -ForegroundColor Red
    } else {
        & adb -s $target shell "settings put global development_settings_enabled 1 && settings put global adb_allowed_connection_time 0"
        $adbOn  = (& adb -s $target shell settings get global adb_enabled).Trim()
        $devOn  = (& adb -s $target shell settings get global development_settings_enabled).Trim()
        $adbExp = (& adb -s $target shell settings get global adb_allowed_connection_time).Trim()
        Write-Host ""
        Write-Host "=====================================================================" -ForegroundColor Cyan
        Write-Host " ADB UNLOCK & PERSISTENCE VERIFIED ON $target" -ForegroundColor Cyan
        Write-Host "=====================================================================" -ForegroundColor Cyan
        Write-Host "  - adb_enabled:                 $adbOn (expected: 1)" -ForegroundColor White
        Write-Host "  - development_settings_enabled:$devOn (expected: 1)" -ForegroundColor White
        Write-Host "  - adb_allowed_connection_time: $adbExp (expected: 0)" -ForegroundColor White
        Write-Host ""
    }
}
finally {
    Write-Host "[*] Stopping temporary DNS / CWMP / TLS servers..." -ForegroundColor Yellow
    Stop-UnlockServers
}

Write-Host "=====================================================================" -ForegroundColor Yellow
Write-Host " IMPORTANT POST-UNLOCK STEPS:" -ForegroundColor Yellow
Write-Host " 1. On STB, switch Ethernet IP settings back from Static to DHCP." -ForegroundColor White
Write-Host " 2. Keep router internet OFF until you run ..\restore_full_setup.bat" -ForegroundColor White
Write-Host "    (so Jio TR-069/FOTA cannot push updates or re-lock ADB)." -ForegroundColor White
Write-Host "=====================================================================" -ForegroundColor Yellow
Read-Host "Press Enter to exit..."
