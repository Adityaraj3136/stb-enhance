@echo off
setlocal enabledelayedexpansion
title Google Cast & Discovery Switch Uninstaller

echo =====================================================================
echo    Google Cast & Cast Discovery Switch Uninstaller
echo =====================================================================
echo.

set /p STB_IP="Enter STB IP Address (leave blank if already connected): "
if not "!STB_IP!"=="" (
    adb connect !STB_IP!:5555
)

echo.
echo [1/3] Stopping Cast Proxy Service...
adb shell am force-stop com.google.android.apps.mediashell
adb shell am force-stop com.stb.casttoggle

echo.
echo [2/3] Uninstalling Cast Discovery Switch App...
adb shell pm uninstall com.stb.casttoggle

echo.
echo [3/3] Reverting Google Cast Receiver to factory stub...
adb shell pm uninstall com.google.android.apps.mediashell
adb shell cmd package install-existing --user 0 com.google.android.apps.mediashell
adb shell pm enable com.google.android.apps.mediashell

echo.
echo Google Cast uninstalled and reverted to factory stub.
pause
