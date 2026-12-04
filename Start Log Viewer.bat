@echo off
setlocal
cd /d "%~dp0"
where node >nul 2>&1
if errorlevel 1 (
  echo Node.js 18 or newer is required. Install Node.js, then double-click this file again.
  pause
  exit /b 1
)

REM Reuse an already-running viewer when possible.
powershell -NoProfile -ExecutionPolicy Bypass -Command "try { Invoke-WebRequest -UseBasicParsing http://127.0.0.1:8787 -TimeoutSec 2 ^| Out-Null; exit 0 } catch { exit 1 }" >nul 2>&1
if not errorlevel 1 (
  start "" "http://127.0.0.1:8787"
  exit /b 0
)

REM Start the local server in a minimized console window.
start "GraniteStack Log Viewer server" /min cmd /k "cd /d ""%~dp0"" && node server.js"

REM Wait briefly for the server to respond before opening Chrome/default browser.
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ready=$false; for($i=0;$i -lt 20;$i++){ try { Invoke-WebRequest -UseBasicParsing http://127.0.0.1:8787 -TimeoutSec 1 ^| Out-Null; $ready=$true; break } catch { Start-Sleep -Milliseconds 500 } }; if(-not $ready){ exit 1 }" >nul 2>&1
if errorlevel 1 (
  echo The server did not start. Check the minimized server window for an error.
  pause
  exit /b 1
)
start "" "http://127.0.0.1:8787"
