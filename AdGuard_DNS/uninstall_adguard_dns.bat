@echo off
setlocal enabledelayedexpansion
title AdGuard Private DNS Manager Uninstaller

echo =====================================================================
echo    AdGuard Private DNS Manager Uninstaller
echo =====================================================================
echo.

set /p STB_IP="Enter STB IP Address (leave blank if already connected): "
if not "!STB_IP!"=="" (
    adb connect !STB_IP!:5555
)

echo.
echo [1/2] Reverting Private DNS to OFF (System Default)...
adb shell settings put global private_dns_mode off
adb shell settings delete global private_dns_specifier

echo.
echo [2/2] Uninstalling AdGuard DNS Manager APK...
adb shell pm uninstall com.adguard.dnstoggle

echo.
echo AdGuard DNS uninstalled and DNS reverted to stock.
pause
