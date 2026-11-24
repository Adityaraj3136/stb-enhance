@echo off
setlocal enabledelayedexpansion
title Google Play Store Client Uninstaller

echo =====================================================================
echo    Google Play Store Client (Aurora Store) Uninstaller
echo =====================================================================
echo.

set /p STB_IP="Enter STB IP Address (leave blank if already connected): "
if not "!STB_IP!"=="" (
    adb connect !STB_IP!:5555
)

echo.
echo Uninstalling Aurora Play Store Client...
adb shell pm uninstall com.aurora.store

echo.
echo Aurora Store uninstalled successfully.
pause
