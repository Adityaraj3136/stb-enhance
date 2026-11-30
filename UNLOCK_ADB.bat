@echo off
:: Created by Sparky
:: DISCLAIMER: For personal/educational use only. Do not misuse.
:: Do not modify or redistribute without permission from the owner [Sparky].
title Reliance Jio STB - Docker-Free TR-069 ADB Unlocker - By Sparky
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0adb_unlock\unlock_adb.ps1"
if %ERRORLEVEL% neq 0 (
    echo.
    echo [Script exited with code %ERRORLEVEL%]
    pause
)
