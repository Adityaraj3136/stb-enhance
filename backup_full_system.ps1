# Reliance Jio STB (JMSB200A) - Local Settings & State Backup (PowerShell)

Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "   Reliance Jio STB (JMSB200A) - Local Settings & State Backup       " -ForegroundColor Cyan
Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host ""

$stbIp = Read-Host "Enter STB IP Address (leave blank if already connected via USB/Wi-Fi)"
if ($stbIp.Trim() -ne "") {
    adb connect "$($stbIp):5555"
}

$pyScript = Join-Path $PSScriptRoot "backup_stb.py"
python $pyScript

Write-Host ""
Write-Host "Backup completed. Check directory: backup_current_state\" -ForegroundColor Green
Read-Host "Press Enter to exit..."
