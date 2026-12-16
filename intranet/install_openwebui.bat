@echo off
setlocal EnableExtensions EnableDelayedExpansion
cd /d "%~dp0"

REM =============================================================
REM Open WebUI offline installer (RUN ON THE INTRANET PC, ASCII-only)
REM
REM Usage : install_openwebui.bat [packages_dir]
REM Env   : OPENWEBUI_INSTALL_DIR  install location (default: this folder)
REM         OPENWEBUI_PYTHON       python executable to use (64-bit 3.11/3.12)
REM         OPENWEBUI_OPEN_FIREWALL=1  add inbound firewall rule (needs admin)
REM         OPENWEBUI_NOPAUSE=1    do not wait for a key on exit
REM
REM Nothing is downloaded: pip is forced offline (--no-index).
REM =============================================================

echo.
echo ===============================================
echo  Open WebUI offline installer
echo ===============================================

REM ---- install dir (portable by default) ----
if defined OPENWEBUI_INSTALL_DIR (set "INSTALL_DIR=%OPENWEBUI_INSTALL_DIR%") else set "INSTALL_DIR=%~dp0"
for %%I in ("%INSTALL_DIR%.") do set "INSTALL_DIR=%%~fI"
set "VENV=%INSTALL_DIR%\venv"
set "VPY=%VENV%\Scripts\python.exe"
set "LOG=%INSTALL_DIR%\install.log"
echo [INFO] Install dir : %INSTALL_DIR%

REM ---- locate wheel directory ----
set "PKG="
if not "%~1"=="" if exist "%~1\" set "PKG=%~f1"
if not defined PKG if exist "%~dp0packages\" set "PKG=%~dp0packages"
if not defined PKG if exist "%~dp0openwebui_packages\" set "PKG=%~dp0openwebui_packages"
if not defined PKG (
  echo [ERROR] Wheel folder not found. Expected "%~dp0packages" next to this script.
  echo         Or run: install_openwebui.bat "C:\path\to\packages"
  goto :_abort
)
dir /b "%PKG%\open_webui-*.whl" >nul 2>&1
if errorlevel 1 (
  echo [ERROR] open_webui wheel not found in %PKG%
  goto :_abort
)
echo [INFO] Packages    : %PKG%

REM ---- pick python: OPENWEBUI_PYTHON, bundled python\, py -3.11-64, py -3.12-64, python ----
set "PYEXE="
set "TMPF=%TEMP%\owui_py_%RANDOM%.txt"
if defined OPENWEBUI_PYTHON set "PYEXE=%OPENWEBUI_PYTHON:"=%"
if not defined PYEXE if exist "%~dp0python\" (
  for /d %%D in ("%~dp0python\cpython-*") do if not defined PYEXE if exist "%%~D\python.exe" set "PYEXE=%%~D\python.exe"
)
if not defined PYEXE (
  for %%V in (3.11 3.12) do if not defined PYEXE (
    py -%%V-64 -c "import sys;print(sys.executable)" > "%TMPF%" 2>nul && set /p PYEXE=<"%TMPF%"
  )
)
if not defined PYEXE (
  python -c "import sys;print(sys.executable)" > "%TMPF%" 2>nul && set /p PYEXE=<"%TMPF%"
)
if exist "%TMPF%" del /q "%TMPF%" >nul 2>&1
if not defined PYEXE (
  echo [ERROR] No usable Python found. This kit has no bundled python\ folder;
  echo         install 64-bit Python 3.11 or 3.12, or rebuild the kit without SKIP_PYTHON=1.
  goto :_abort
)
"%PYEXE%" -c "import sys;print(sys.version_info[0]*100+sys.version_info[1],64 if sys.maxsize>2**32 else 32)" > "%TMPF%" 2>nul
set "PYVER="
set "PYBITS="
if exist "%TMPF%" for /f "usebackq tokens=1,2" %%a in ("%TMPF%") do (
  set "PYVER=%%a"
  set "PYBITS=%%b"
)
if exist "%TMPF%" del /q "%TMPF%" >nul 2>&1
if not defined PYVER (
  echo [ERROR] Could not run Python: "%PYEXE%"
  goto :_abort
)
echo [INFO] Python      : %PYEXE%  (cp%PYVER%, %PYBITS%-bit)
if not "%PYBITS%"=="64" (
  echo [ERROR] 64-bit Python is required ^(wheels are win_amd64^). Found %PYBITS%-bit.
  echo         Install 64-bit Python or set OPENWEBUI_PYTHON to its python.exe.
  goto :_abort
)
if "%PYVER%" NEQ "311" if "%PYVER%" NEQ "312" (
  echo [ERROR] open-webui needs Python 3.11 or 3.12. Found cp%PYVER%.
  goto :_abort
)
dir /b "%PKG%\*-cp%PYVER%-*win_amd64.whl" >nul 2>&1
if errorlevel 1 (
  echo [ERROR] This kit has no cp%PYVER% wheels. Kit was built for another Python.
  goto :_abort
)

REM ---- create venv ----
if not exist "%INSTALL_DIR%\" mkdir "%INSTALL_DIR%"
if exist "%VPY%" (
  echo [INFO] Reusing existing venv.
) else (
  echo [STEP 1/3] Creating venv...
  "%PYEXE%" -m venv "%VENV%"
  if errorlevel 1 (
    echo [ERROR] venv creation failed.
    goto :_abort
  )
)

REM ---- offline install ----
set "PIP_NO_INDEX=1"
set "PIP_DISABLE_PIP_VERSION_CHECK=1"
echo [STEP 2/3] Updating pip/setuptools/wheel from local files...
"%VPY%" -m pip install --no-index --find-links "%PKG%" --upgrade pip setuptools wheel --log "%LOG%" -q
if errorlevel 1 echo [WARN] pip/setuptools/wheel update skipped.

set "REQ=open-webui"
if exist "%~dp0VERSION.txt" for /f "usebackq delims=" %%v in ("%~dp0VERSION.txt") do if "!REQ!"=="open-webui" set "REQ=open-webui==%%v"
echo [STEP 3/3] Installing %REQ% (offline, may take several minutes)...
"%VPY%" -m pip install --no-index --find-links "%PKG%" "%REQ%" --log "%LOG%"
if errorlevel 1 (
  echo [ERROR] Install failed. Details: %LOG%
  goto :_abort
)
"%VPY%" -m pip check >nul 2>&1
if errorlevel 1 echo [WARN] pip check reported dependency issues. See: "%VPY%" -m pip check
"%VPY%" -m pip show open-webui 2>nul | findstr /b /c:"Version"

> "%~dp0.install_dir" echo %INSTALL_DIR%

if "%OPENWEBUI_OPEN_FIREWALL%"=="1" (
  netsh advfirewall firewall add rule name="Open WebUI 8080" dir=in action=allow protocol=TCP localport=8080 >nul 2>&1
  if errorlevel 1 (echo [WARN] Firewall rule not added ^(admin rights needed^).) else echo [INFO] Firewall rule added for TCP 8080.
)

echo.
echo ===============================================
echo  Installation complete
echo ===============================================
echo Start with : "%~dp0run_openwebui.bat"
echo URL        : http://localhost:8080  (first signup becomes admin)
echo.
if not defined OPENWEBUI_NOPAUSE if /i not "%OPENWEBUI_CHAINED%"=="1" pause
endlocal
exit /b 0

:_abort
echo.
echo [INFO] Installation aborted.
if not defined OPENWEBUI_NOPAUSE pause
endlocal
exit /b 1
