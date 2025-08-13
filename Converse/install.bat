@echo off
setlocal ENABLEDELAYEDEXPANSION

net session >nul 2>&1
if %errorlevel% NEQ 0 (
echo Run this installer as Administrator.
pause
exit /b 1
)

set BASE=%ProgramData%\Converse
set PYVER=3.10.14
set PYEMB=python-!PYVER!-embed-amd64
set PYDIR=%BASE%%PYEMB%
set PYEXE=%PYDIR%\python.exe
set NSSM=%~dp0ConverseBridge\nssm\nssm.exe
set SRC=%~dp0

echo Creating install folder at %BASE%
if not exist "%BASE%" mkdir "%BASE%"

echo Copying bridge files
xcopy /E /I /Y "%SRC%ConverseBridge" "%BASE%\ConverseBridge" >nul

echo Downloading portable Python %PYVER% if missing
if not exist "%PYEXE%" (
powershell -Command "Invoke-WebRequest -Uri https://www.python.org/ftp/python/%PYVER%/%PYEMB%.zip -OutFile '%BASE%%PYEMB%.zip'"
powershell -Command "Expand-Archive -Path '%BASE%%PYEMB%.zip' -DestinationPath '%PYDIR%' -Force"
del "%BASE%%PYEMB%.zip"
)

echo Enabling site in embeddable runtime
if exist "%PYDIR%\python310._pth" (
powershell -Command "(Get-Content '%PYDIR%\python310._pth') -replace '^\s*#\s*import site','import site' | Set-Content '%PYDIR%\python310._pth'"
)

echo Bootstrapping pip
powershell -Command "Invoke-WebRequest -Uri https://bootstrap.pypa.io/get-pip.py -OutFile '%BASE%\get-pip.py'"
"%PYEXE%" "%BASE%\get-pip.py"
del "%BASE%\get-pip.py"

echo Upgrading pip and wheel
"%PYEXE%" -m pip install --upgrade pip wheel

echo Installing Python dependencies
"%PYEXE%" -m pip install -r "%BASE%\ConverseBridge\requirements.txt"

echo Creating logs folder
if not exist "%BASE%\logs" mkdir "%BASE%\logs"

echo Installing LibreTranslate service
"%NSSM%" stop LibreTranslateLocal >nul 2>&1
"%NSSM%" remove LibreTranslateLocal confirm >nul 2>&1
"%NSSM%" install LibreTranslateLocal "%PYEXE%" "-m" "libretranslate" "--host" "127.0.0.1" "--port" "5000" "--disable-files-translation" "--frontend-language-source" "en"
"%NSSM%" set LibreTranslateLocal AppDirectory "%BASE%"
"%NSSM%" set LibreTranslateLocal DisplayName "Converse LibreTranslate"
"%NSSM%" set LibreTranslateLocal AppStdout "%BASE%\logs\LibreTranslate.out.log"
"%NSSM%" set LibreTranslateLocal AppStderr "%BASE%\logs\LibreTranslate.err.log"
"%NSSM%" set LibreTranslateLocal AppExit Default Restart
"%NSSM%" set LibreTranslateLocal AppRestartDelay 5000
"%NSSM%" set LibreTranslateLocal Start SERVICE_AUTO_START

echo Installing Converse Bridge service
"%NSSM%" stop ConverseBridge >nul 2>&1
"%NSSM%" remove ConverseBridge confirm >nul 2>&1
"%NSSM%" install ConverseBridge "%BASE%\ConverseBridge\dist\ConverseBridge.exe"
"%NSSM%" set ConverseBridge AppDirectory "%BASE%\ConverseBridge\dist"
"%NSSM%" set ConverseBridge DisplayName "Converse Bridge"
"%NSSM%" set ConverseBridge AppStdout "%BASE%\logs\Bridge.out.log"
"%NSSM%" set ConverseBridge AppStderr "%BASE%\logs\Bridge.err.log"
"%NSSM%" set ConverseBridge AppExit Default Restart
"%NSSM%" set ConverseBridge AppRestartDelay 5000
"%NSSM%" set ConverseBridge Start SERVICE_AUTO_START

echo Starting services
"%NSSM%" start LibreTranslateLocal
"%NSSM%" start ConverseBridge

echo Waiting for LibreTranslate
powershell -Command "Start-Sleep -Seconds 4"

echo Test call to LibreTranslate
powershell -Command "try { iwr -UseBasicParsing http://127.0.0.1:5000/translate -Method Post -Body '{"q":"Hola","source":"es","target":"en","format":"text"}' -ContentType 'application/json' | Write-Host } catch { Write-Host 'LibreTranslate starting. First call can take time.' }"

echo Done. Services installed:
echo Converse LibreTranslate
echo Converse Bridge
pause
exit /b 0

uninstall.bat
@echo off
setlocal
set NSSM=%ProgramData%\Converse\ConverseBridge\nssm\nssm.exe

echo Stopping services
"%NSSM%" stop ConverseBridge >nul 2>&1
"%NSSM%" stop LibreTranslateLocal >nul 2>&1

echo Removing services
"%NSSM%" remove ConverseBridge confirm >nul 2>&1
"%NSSM%" remove LibreTranslateLocal confirm >nul 2>&1

echo Removing files
rmdir /S /Q "%ProgramData%\Converse"

echo Uninstalled
pause
