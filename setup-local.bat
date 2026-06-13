@echo off
setlocal
cd /d "%~dp0"

echo ============================================
echo   Infinite Canvas local setup
echo ============================================
echo.

python --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Python was not found in PATH.
    pause
    exit /b 1
)

if not exist ".venv\Scripts\python.exe" (
    echo [1/3] Creating .venv...
    python -m venv .venv
    if errorlevel 1 goto :failed
) else (
    echo [1/3] Reusing .venv...
)

echo [2/3] Installing bundled dependencies...
".venv\Scripts\python.exe" -m pip install --no-index --find-links=packages -r requirements.txt
if errorlevel 1 (
    echo Bundled install failed, trying the configured package index...
    ".venv\Scripts\python.exe" -m pip install -r requirements.txt
    if errorlevel 1 goto :failed
)

echo [3/3] Installing Uvicorn WebSocket support...
".venv\Scripts\python.exe" -m pip install "uvicorn[standard]"
if errorlevel 1 goto :failed

echo.
echo [OK] Setup complete. Run run.bat to start:
echo      http://127.0.0.1:3001/
pause
exit /b 0

:failed
echo.
echo [ERROR] Setup failed. Review the messages above.
pause
exit /b 1
