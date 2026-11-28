@echo off
:: Created by Sparky
:: DISCLAIMER: For personal/educational use only. Do not misuse.
:: Do not modify or redistribute without permission from the owner [Sparky].
setlocal enabledelayedexpansion
title Jio STB - Backup Live Jio SSO Login Session - By Sparky
color 0E

echo ===============================================================================
echo         JIO STB - BACKUP JIO SSO LOGIN SESSION [COOKIES ^& TOKENS]
echo         Created by Sparky
echo         DISCLAIMER: Do not misuse. Do not modify without permission from owner.
echo ===============================================================================
echo.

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

echo Requesting live backup of Jio SSO cookies and session database...
start /b "" adb backup -f "%~dp0sso_backup.ab" -noapk com.media.jio.sso.stb
timeout /t 3 /nobreak >nul
adb shell input tap 1440 1032

timeout /t 4 /nobreak >nul
for %%A in ("%~dp0sso_backup.ab") do set "BACKUP_SIZE=%%~zA"
if defined BACKUP_SIZE if !BACKUP_SIZE! gtr 0 (
    echo.
    echo [OK] Auto-confirmed 'BACK UP MY DATA' on TV screen.
    echo [OK] Successfully saved current Jio SSO session [!BACKUP_SIZE! bytes] to:
    echo      %~dp0sso_backup.ab
) else (
    echo [ERROR] Backup failed or is 0 bytes. Make sure the STB screen is awake.
)

echo.
pause
