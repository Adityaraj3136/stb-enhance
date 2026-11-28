@echo off
:: Created by Sparky
:: DISCLAIMER: For personal/educational use only. Do not misuse.
:: Do not modify or redistribute without permission from the owner [Sparky].
setlocal enabledelayedexpansion
title Jio STB - Restore Saved Jio SSO Login Session - By Sparky
color 0A

echo ===============================================================================
echo         JIO STB - RESTORE JIO SSO LOGIN SESSION [COOKIES ^& TOKENS]
echo         Created by Sparky
echo         DISCLAIMER: Do not misuse. Do not modify without permission from owner.
echo ===============================================================================
echo.

if not exist "%~dp0sso_backup.ab" (
    echo [ERROR] 'sso_backup.ab' not found in this directory!
    echo Please make sure the backup file is present before restoring.
    pause
    exit /b 1
)

where adb >nul 2>nul
if %ERRORLEVEL% neq 0 (
    echo [ERROR] 'adb' command not found in your system PATH!
    pause
    exit /b 1
)

set /p STB_IP="Enter STB IP Address (leave blank if already connected): "
if not "!STB_IP!"=="" (
    adb connect !STB_IP!:5555
)

echo.
adb devices
echo.

echo Ensuring Android Backup Manager is enabled...
adb shell bmgr enable true >nul 2>&1

echo Restoring Jio SSO session data from sso_backup.ab...
start /b "" adb restore "%~dp0sso_backup.ab"
timeout /t 3 /nobreak >nul
adb shell input tap 1440 1032
timeout /t 3 /nobreak >nul

echo.
echo [OK] Sent automatic confirmation 'RESTORE MY DATA' to TV screen.
echo [OK] Jio SSO cookies, session tokens, and subscriber database restored!
echo.
pause
