@echo off
setlocal
REM Install NSSM if not already present
if not exist "nssm.exe" (
    echo Downloading NSSM...
    REM Download NSSM portable here or bundle in repo
)

REM Create service
nssm install ConverseBridge "python" "%~dp0\run_bridge.py"
nssm start ConverseBridge

echo Service installed and started.
