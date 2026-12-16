@echo off
setlocal EnableExtensions EnableDelayedExpansion
cd /d "%~dp0"

REM =============================================================
REM Open WebUI intranet kit builder  (RUN ON AN INTERNET-CONNECTED PC)
REM
REM Usage : download_packages.bat [version|latest] [pytag]
REM   version : open-webui version on PyPI (default: latest)
REM   pytag   : target CPython tag of the INTRANET PC (default: 311)
REM             open-webui currently supports 311 and 312 only.
REM Env   : OPENWEBUI_KIT_OUT  output folder (default: internet\release)
REM         SKIP_MODELS=1      skip embedding model + tiktoken download
REM         SKIP_PYTHON=1      skip bundled Python download
REM         OPENWEBUI_NOPAUSE=1 do not wait for a key on error
REM
REM Output: <out>\OpenWebUI_Intranet_<ver>_py<tag>_win64.zip (+ .sha256)
REM
REM Wheels are downloaded for win_amd64 + the target Python, so this
REM script can run with ANY Python 3.x (even 32-bit or another minor).
REM =============================================================

set "OWUI_VER=%~1"
set "PYTAG=%~2"
if "%OWUI_VER%"=="" set "OWUI_VER=latest"
if "%PYTAG%"=="" set "PYTAG=311"
set "PYDOT=3.%PYTAG:~1%"

echo.
echo ===============================================
echo  Open WebUI Intranet Kit Builder
echo ===============================================

REM --- STEP 1: python
echo [STEP 1/8] Checking Python...
python --version >nul 2>&1
if errorlevel 1 (
  echo [ERROR] Python not found in PATH. Install Python 3.x and retry.
  goto :_abort
)
for /f "tokens=2" %%i in ('python --version 2^>^&1') do echo [INFO] Builder Python: %%i

REM --- STEP 2: resolve version
echo [STEP 2/8] Resolving open-webui version...
if /I "%OWUI_VER%"=="latest" (
  for /f "usebackq delims=" %%v in (`python -c "import json,urllib.request as u;print(json.load(u.urlopen('https://pypi.org/pypi/open-webui/json',timeout=30))['info']['version'])"`) do set "OWUI_VER=%%v"
)
if /I "%OWUI_VER%"=="latest" (
  echo [ERROR] Could not resolve latest version from PyPI. Pass a version explicitly.
  goto :_abort
)
echo [INFO] open-webui version : %OWUI_VER%
echo [INFO] Target             : CPython %PYDOT% (cp%PYTAG%), win_amd64

REM --- STEP 3: stage dir
set "KIT_NAME=OpenWebUI_Intranet_%OWUI_VER%_py%PYTAG%_win64"
if defined OPENWEBUI_KIT_OUT (set "OUT_DIR=%OPENWEBUI_KIT_OUT%") else set "OUT_DIR=%~dp0release"
set "STAGE=%OUT_DIR%\%KIT_NAME%"
set "PKG_DIR=%STAGE%\packages"
echo [STEP 3/8] Preparing %STAGE%
if exist "%STAGE%" rmdir /s /q "%STAGE%"
mkdir "%PKG_DIR%"
if errorlevel 1 (
  echo [ERROR] Cannot create %PKG_DIR%
  goto :_abort
)

REM --- STEP 4: download wheels only (no sdists -> offline install never needs a compiler)
echo [STEP 4/8] Downloading wheels (this can take a while, several GB)...
python -m pip download "open-webui==%OWUI_VER%" pip setuptools wheel ^
  --dest "%PKG_DIR%" --platform win_amd64 --python-version %PYDOT% ^
  --implementation cp --abi cp%PYTAG% --only-binary=:all: --disable-pip-version-check
if errorlevel 1 (
  echo [ERROR] pip download failed. See messages above.
  goto :_abort
)

REM --- STEP 5: default RAG embedding model (HuggingFace). SKIP_MODELS=1 to skip.
if "%SKIP_MODELS%"=="1" (
  echo [STEP 5/8] Skipped embedding model download ^(SKIP_MODELS=1^).
) else (
  echo [STEP 5/8] Downloading default RAG embedding model...
  set "HFV=%OUT_DIR%\_hfvenv"
  if not exist "!HFV!\Scripts\python.exe" python -m venv "!HFV!"
  "!HFV!\Scripts\python.exe" -m pip install -q --only-binary=:all: huggingface_hub truststore --disable-pip-version-check >nul 2>&1
  if errorlevel 1 (
    REM 32-bit builder python has no hf-xet wheel: install hub without it (plain HTTP download still works)
    "!HFV!\Scripts\python.exe" -m pip install -q --no-deps huggingface_hub --disable-pip-version-check
    "!HFV!\Scripts\python.exe" -m pip install -q --only-binary=:all: click truststore httpx httpx2 filelock fsspec packaging pyyaml tqdm typing_extensions --disable-pip-version-check
  )
  "!HFV!\Scripts\python.exe" -c "import truststore;truststore.inject_into_ssl();from huggingface_hub import snapshot_download as s;s('sentence-transformers/all-MiniLM-L6-v2',cache_dir=r'%STAGE%\models',allow_patterns=['*.json','*.txt','*.md','model.safetensors','1_Pooling/*']);import shutil;shutil.rmtree(r'%STAGE%\models\models--sentence-transformers--all-MiniLM-L6-v2\trees',ignore_errors=True)"
  if errorlevel 1 echo [WARN] Model download failed. Document upload/RAG will not work offline.
  REM NOTE: the trees folder (hub tree manifest) is removed on purpose. huggingface_hub 1.x compares it with the snapshot
  REM       and rejects a partial download as incomplete when OFFLINE_MODE is on.
  "!HFV!\Scripts\python.exe" -c "import truststore,hashlib,os,urllib.request as u;truststore.inject_into_ssl();url='https://openaipublic.blob.core.windows.net/encodings/cl100k_base.tiktoken';d=r'%STAGE%\models\tiktoken';os.makedirs(d,exist_ok=True);open(os.path.join(d,hashlib.sha1(url.encode()).hexdigest()),'wb').write(u.urlopen(url,timeout=120).read())"
  if errorlevel 1 echo [WARN] tiktoken cl100k_base download failed. Token-based text splitter will not work offline.
)

REM --- STEP 6: bundled CPython (python-build-standalone via uv) so the intranet PC needs no Python.
REM            SKIP_PYTHON=1 to skip (then the intranet PC must have 64-bit Python %PYDOT%).
if "%SKIP_PYTHON%"=="1" (
  echo [STEP 6/8] Skipped bundled Python ^(SKIP_PYTHON=1^).
) else (
  echo [STEP 6/8] Downloading standalone Python %PYDOT% x64 ...
  set "UVV=%OUT_DIR%\_uvvenv"
  if not exist "!UVV!\Scripts\python.exe" python -m venv "!UVV!"
  "!UVV!\Scripts\python.exe" -m pip install -q uv --disable-pip-version-check
  set "UV_PYTHON_INSTALL_DIR=%STAGE%\python"
  set "UV_PYTHON_BIN_DIR=%OUT_DIR%\_uvbin"
  "!UVV!\Scripts\uv.exe" python install cpython-%PYDOT%-windows-x86_64-none
  if errorlevel 1 (
    echo [ERROR] Standalone Python download failed. Re-run, or use SKIP_PYTHON=1.
    goto :_abort
  )
  REM remove the minor-version junction (cpython-3.11-...) so only the real folder is zipped
  rmdir "%STAGE%\python\cpython-%PYDOT%-windows-x86_64-none" >nul 2>&1
)

REM --- STEP 7: assemble kit
echo [STEP 7/8] Assembling kit...
copy /y "%~dp0..\intranet\*.bat" "%STAGE%\" >nul
copy /y "%~dp0..\intranet\README.md" "%STAGE%\README.md" >nul 2>&1
> "%STAGE%\VERSION.txt" echo %OWUI_VER%
>> "%STAGE%\VERSION.txt" echo cp%PYTAG%

REM --- STEP 8: zip + checksum  (bsdtar handles zip64, Compress-Archive does not)
echo [STEP 8/8] Creating zip + SHA256...
set "ZIP=%OUT_DIR%\%KIT_NAME%.zip"
if exist "%ZIP%" del /q "%ZIP%"
pushd "%OUT_DIR%"
tar -a -c -f "%KIT_NAME%.zip" "%KIT_NAME%"
if errorlevel 1 (
  popd
  echo [ERROR] tar failed to create zip.
  goto :_abort
)
popd
powershell -NoProfile -Command "(Get-FileHash -Algorithm SHA256 -LiteralPath '%ZIP%').Hash.ToLower() + '  %KIT_NAME%.zip'" > "%ZIP%.sha256"

echo.
echo ===============================================
echo  Done
echo ===============================================
echo [INFO] Kit zip : %ZIP%
for %%A in ("%ZIP%") do echo [INFO] Size    : %%~zA bytes
type "%ZIP%.sha256"
echo.
echo Next: copy the zip to the intranet PC, extract, run install_and_run.bat
endlocal
exit /b 0

:_abort
echo.
echo [INFO] Aborted.
if not defined OPENWEBUI_NOPAUSE pause
endlocal
exit /b 1
