@echo off
setlocal
cd /d "%~dp0"

powershell -NoProfile -Command ^
  "$p = Get-CimInstance Win32_Process -Filter \"Name='python.exe'\" | Where-Object { $_.CommandLine -like '*-m checkin*' -and ($_.CommandLine -like '*auto-checkin-main*' -or $_.CommandLine -like '*.venv\Scripts\python.exe*') };" ^
  "if (-not $p) { Write-Host 'auto-checkin is not running.'; exit 0 };" ^
  "$p | Sort-Object ProcessId -Descending | ForEach-Object { Write-Host ('Stopping PID ' + $_.ProcessId); Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }"

pause
