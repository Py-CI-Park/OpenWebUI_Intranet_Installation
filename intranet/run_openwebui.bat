@echo off
setlocal EnableExtensions EnableDelayedExpansion
cd /d "%~dp0"

REM =============================================================
REM Open WebUI runner (offline-safe, ASCII-only)
REM
REM Usage : run_openwebui.bat [port]
REM Env   : OPENWEBUI_INSTALL_DIR  install location (default: where installer put it)
REM         OPENWEBUI_HOST         bind address (default 127.0.0.1;
REM                                use 0.0.0.0 to share on the intranet)
REM         OPENWEBUI_PORT         port (default 8080)
REM         OPENWEBUI_NO_BROWSER=1 do not open a browser tab
REM         OPENWEBUI_NO_OLLAMA=1  do not try to start Ollama
REM =============================================================

if defined OPENWEBUI_INSTALL_DIR (
  set "INSTALL_DIR=%OPENWEBUI_INSTALL_DIR%"
) else if exist "%~dp0.install_dir" (
  set /p INSTALL_DIR=<"%~dp0.install_dir"
) else (
  set "INSTALL_DIR=%~dp0"
)
for %%I in ("%INSTALL_DIR%.") do set "INSTALL_DIR=%%~fI"
set "VPY=%INSTALL_DIR%\venv\Scripts\python.exe"
set "OWUI=%INSTALL_DIR%\venv\Scripts\open-webui.exe"

if not exist "%OWUI%" (
  echo [ERROR] Open WebUI is not installed at %INSTALL_DIR%
  echo         Run install_openwebui.bat first.
  goto :_abort
)

set "HOST=%OPENWEBUI_HOST%"
if "%HOST%"=="" set "HOST=127.0.0.1"
set "PORT=%~1"
if "%PORT%"=="" set "PORT=%OPENWEBUI_PORT%"
if "%PORT%"=="" set "PORT=8080"

REM ---- port check ----
netstat -ano | findstr /r /c:":%PORT% .*LISTENING" >nul 2>&1
if not errorlevel 1 (
  echo [ERROR] Port %PORT% is already in use. Pick another: run_openwebui.bat 8081
  goto :_abort
)

REM ---- never reach out to the internet ----
set "DATA_DIR=%INSTALL_DIR%\data"
if not exist "%DATA_DIR%\" mkdir "%DATA_DIR%"
set "OFFLINE_MODE=true"
set "HF_HUB_OFFLINE=1"
set "TRANSFORMERS_OFFLINE=1"
set "ENABLE_VERSION_UPDATE_CHECK=false"
set "ANONYMIZED_TELEMETRY=false"
set "DO_NOT_TRACK=true"
set "SCARF_NO_ANALYTICS=true"
set "PYTHONUTF8=1"
REM keep local traffic (Ollama, localhost) off any corporate proxy
set "NO_PROXY=127.0.0.1,localhost,::1,%NO_PROXY%"
set "no_proxy=%NO_PROXY%"
if exist "%~dp0models\" set "SENTENCE_TRANSFORMERS_HOME=%~dp0models"
if exist "%~dp0models\tiktoken\" set "TIKTOKEN_CACHE_DIR=%~dp0models\tiktoken"

REM ---- Ollama (optional) ----
if not "%OPENWEBUI_NO_OLLAMA%"=="1" (
  curl --noproxy "*" -s -m 2 http://127.0.0.1:11434/api/version >nul 2>&1
  if errorlevel 1 (
    where ollama >nul 2>&1
    if not errorlevel 1 (
      echo [INFO] Starting Ollama...
      start "" /min ollama serve
      timeout /t 4 /nobreak >nul
    ) else (
      echo [WARN] Ollama not detected on 127.0.0.1:11434. Add a connection in Admin Settings later.
    )
  ) else (
    echo [INFO] Ollama is running.
  )
)

echo.
echo [INFO] Open WebUI starting on http://%HOST%:%PORT%   (data: %DATA_DIR%)
if "%HOST%"=="0.0.0.0" echo [WARN] Listening on all interfaces. Create the admin account first!
echo [INFO] First start can take a minute. Press Ctrl+C to stop.
if not "%OPENWEBUI_NO_BROWSER%"=="1" start "" cmd /c "timeout /t 20 /nobreak >nul & start http://127.0.0.1:%PORT%"

cd /d "%DATA_DIR%"
"%OWUI%" serve --host %HOST% --port %PORT%
set "RC=%errorlevel%"
if not "%RC%"=="0" (
  echo [ERROR] Open WebUI exited with code %RC%.
  goto :_abort
)
endlocal
exit /b 0

:_abort
if not defined OPENWEBUI_NOPAUSE pause
endlocal
exit /b 1
