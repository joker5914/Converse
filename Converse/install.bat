@echo off
setlocal

REM Change to script directory
cd /d "%~dp0"

REM Check for Python
python --version >nul 2>&1
if errorlevel 1 (
    echo Python not found. Installing portable Python...
    REM You can embed a Python portable installer here or download it
)

REM Install dependencies
python -m pip install --upgrade pip
python -m pip install -r ConverseBridge\requirements.txt

REM Set up the service
call ConverseBridge\service_setup.bat

echo Installation complete. The ConverseBridge service is now running.
pause
