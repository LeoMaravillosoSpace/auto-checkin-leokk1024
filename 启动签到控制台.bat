@echo off
setlocal
cd /d "%~dp0"

rem Web console password: stored in web-password.txt (gitignored) next to this file
set "WEB_PASSWORD="
if exist "web-password.txt" set /p WEB_PASSWORD=<web-password.txt
if "%WEB_PASSWORD%"=="" (
  echo.
  echo   web-password.txt not found or empty.
  echo   Create web-password.txt in this folder, first line = your WEB_PASSWORD.
  echo.
  pause
  exit /b 1
)

rem 0.0.0.0 = reachable from LAN clients; use 127.0.0.1 for local only
set "CHECKIN_WEB_HOST=0.0.0.0"
set "CHECKIN_WEB_PORT=8080"

rem Single-instance guard: if the port is already listening, do not start a second copy
powershell -NoProfile -Command "if (Get-NetTCPConnection -LocalPort %CHECKIN_WEB_PORT% -State Listen -ErrorAction SilentlyContinue) { exit 1 } else { exit 0 }"
if errorlevel 1 (
  echo.
  echo   Already running on port %CHECKIN_WEB_PORT%.
  echo   Console: http://127.0.0.1:%CHECKIN_WEB_PORT%
  echo   Opening it in your browser. Close this window; use the stop script to stop the service.
  echo.
  start "" "http://127.0.0.1:%CHECKIN_WEB_PORT%"
  pause
  exit /b 0
)

echo.
echo   Auto-checkin console: http://127.0.0.1:%CHECKIN_WEB_PORT%
echo   Data dir: %~dp0data
echo   Press Ctrl+C to stop.
echo.

".venv\Scripts\python.exe" -m checkin

pause