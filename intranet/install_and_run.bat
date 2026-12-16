@echo off
setlocal EnableExtensions
cd /d "%~dp0"

REM One-click: install (if needed) and start Open WebUI.
REM Same environment variables as install_openwebui.bat / run_openwebui.bat.

if defined OPENWEBUI_INSTALL_DIR (set "INSTALL_DIR=%OPENWEBUI_INSTALL_DIR%") else set "INSTALL_DIR=%~dp0"
for %%I in ("%INSTALL_DIR%.") do set "INSTALL_DIR=%%~fI"

if exist "%INSTALL_DIR%\venv\Scripts\open-webui.exe" (
  echo [INFO] Already installed - skipping install.
) else (
  set "OPENWEBUI_CHAINED=1"
  call "%~dp0install_openwebui.bat" %*
  if errorlevel 1 (
    endlocal
    exit /b 1
  )
)
call "%~dp0run_openwebui.bat"
endlocal
exit /b %errorlevel%
