@echo off
setlocal enabledelayedexpansion
title Smart Voice Assistant Uninstaller

echo =====================================================================
echo    Smart Voice Assistant Uninstaller
echo =====================================================================
echo.

set /p STB_IP="Enter STB IP Address (leave blank if already connected): "
if not "!STB_IP!"=="" (
    adb connect !STB_IP!:5555
)

echo.
echo [1/3] Stopping Voice & RemoteKeyService...
adb shell am force-stop com.stb.smartremote

echo.
echo [2/3] Resetting System Voice Recognition Service...
adb shell settings delete secure voice_recognition_service

echo.
echo [3/3] Uninstalling SmartRemoteService APK...
adb shell pm uninstall com.stb.smartremote
adb shell rm -f /data/local/tmp/input_helper.dex

echo.
echo Voice Assistant uninstalled successfully.
pause
