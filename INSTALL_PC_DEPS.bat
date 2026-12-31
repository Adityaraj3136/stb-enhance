@echo off
title Jio STB - PC Offline Dependency Downloader
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0INSTALL_PC_DEPS.ps1"
if errorlevel 1 pause
