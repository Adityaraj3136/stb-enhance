@echo off
title Reliance Jio STB - Docker-Free TR-069 ADB Unlocker
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0unlock_adb.ps1"
if %ERRORLEVEL% neq 0 (
    echo.
    echo [Script exited with code %ERRORLEVEL%]
    pause
)
