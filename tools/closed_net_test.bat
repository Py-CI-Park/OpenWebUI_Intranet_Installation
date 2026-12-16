@echo off
REM closed_net_test.bat - simulate a closed-network PC for the kit smoke test.
REM Usage : closed_net_test.bat <extracted kit folder>
REM Effect: PATH is cut to Windows only (no Python), proxy points to a dead port,
REM         then install_and_run.bat is called. Changes apply to this process only.
REM Note  : keep running this from outside the kit folder; run tools\smoke_test.py in another window.
if "%~1"=="" (
  echo Usage: closed_net_test.bat ^<extracted kit folder^>
  exit /b 2
)
set "PATH=C:\Windows\System32;C:\Windows;C:\Windows\System32\WindowsPowerShell\v1.0"
set "HTTP_PROXY=http://127.0.0.1:9"
set "HTTPS_PROXY=http://127.0.0.1:9"
set "OPENWEBUI_PYTHON="
set "OPENWEBUI_NOPAUSE=1"
set "OPENWEBUI_NO_BROWSER=1"
set "OPENWEBUI_NO_OLLAMA=1"
cd /d "%~1"
call .\install_and_run.bat
