@echo off
setlocal enabledelayedexpansion
title Reliance Jio STB - Local Backup Utility

echo =====================================================================
echo    Reliance Jio STB (JMSB200A) - Local Settings & State Backup
echo =====================================================================
echo.

set /p STB_IP="Enter STB IP Address (leave blank if already connected via USB/Wi-Fi): "
if not "!STB_IP!"=="" (
    echo Connecting to !STB_IP!:5555...
    adb connect !STB_IP!:5555
)

echo.
echo Running local backup script...
python "%~dp0backup_stb.py"

echo.
echo Backup completed. Check folder: backup_current_state\
pause
