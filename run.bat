@echo off
cd /d "%~dp0"

set "PYEXE=%~dp0.venv\Scripts\python.exe"
if not exist "%PYEXE%" set "PYEXE=%~dp0python\python.exe"
if not exist "%PYEXE%" set "PYEXE=python"
if not defined PORT set "PORT=3001"
set "SKIP_STATIC_HTML_SYNC=1"

echo Starting ComfyUI-API-Modelscope...
echo Visit: http://127.0.0.1:%PORT%/
echo Press Ctrl+C to stop.
echo.

start /b cmd /c "timeout /t 3 /nobreak >nul && start http://127.0.0.1:%PORT%/"
"%PYEXE%" main.py

echo.
echo Server stopped.
pause
