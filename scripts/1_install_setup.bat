@echo off
setlocal enabledelayedexpansion
cd /d "%~dp0.."
set "ROOT_DIR=%CD%"
title AutoClipper - One-Click Installer

echo =====================================================================
echo    AutoClipper - All-in-One Environment and Dependency Installer
echo =====================================================================
echo.

:: Keep all temp files and pip cache inside the project folder
if not exist "%ROOT_DIR%\temp\pip_cache" mkdir "%ROOT_DIR%\temp\pip_cache"
set "TEMP=%ROOT_DIR%\temp"
set "TMP=%ROOT_DIR%\temp"
set "TMPDIR=%ROOT_DIR%\temp"
set "PIP_CACHE_DIR=%ROOT_DIR%\temp\pip_cache"

echo [1/5] Detecting compatible Python installation...
set "PY_CMD="

py -3.11 --version >nul 2>&1
if !errorlevel! equ 0 (
    set "PY_CMD=py -3.11"
    goto :PYTHON_FOUND
)

py -3.10 --version >nul 2>&1
if !errorlevel! equ 0 (
    set "PY_CMD=py -3.10"
    goto :PYTHON_FOUND
)

py -3.12 --version >nul 2>&1
if !errorlevel! equ 0 (
    set "PY_CMD=py -3.12"
    goto :PYTHON_FOUND
)

python --version >nul 2>&1
if !errorlevel! equ 0 (
    set "PY_CMD=python"
    goto :PYTHON_FOUND
)

py --version >nul 2>&1
if !errorlevel! equ 0 (
    set "PY_CMD=py"
    goto :PYTHON_FOUND
)

:PYTHON_FOUND
if not defined PY_CMD (
    echo [ERROR] No compatible Python installation found!
    echo Please install Python 3.10 or 3.11 from https://www.python.org/downloads/
    echo Make sure to check "Add Python to PATH" during installation.
    pause
    exit /b 1
)

echo [OK] Using Python: !PY_CMD!
!PY_CMD! --version
echo.

echo [2/5] Setting up isolated Python virtual environment (.venv)...
if not exist .venv\Scripts\python.exe (
    echo Creating .venv...
    !PY_CMD! -m venv .venv
    if !errorlevel! neq 0 (
        echo [ERROR] Failed to create virtual environment in .venv
        pause
        exit /b 1
    )
    echo [OK] Virtual environment created successfully.
) else (
    echo [OK] Virtual environment already exists (.venv).
)
.venv\Scripts\python.exe -m pip install --upgrade pip
echo.

echo [3/5] Checking GPU and installing PyTorch + CUDA libraries...
nvidia-smi >nul 2>&1
if !errorlevel! equ 0 (
    echo [NVIDIA GPU DETECTED]
    nvidia-smi --query-gpu=name,memory.total --format=csv,noheader
    echo.
    echo Installing CUDA-enabled PyTorch and NVIDIA cuBLAS/cuDNN libraries...
    .venv\Scripts\pip.exe install torch --index-url https://download.pytorch.org/whl/cu124
    .venv\Scripts\pip.exe install nvidia-cublas-cu12 nvidia-cudnn-cu12
    echo [OK] GPU acceleration libraries installed in .venv.
) else (
    echo [INFO] No NVIDIA GPU detected. Installing standard CPU PyTorch...
    .venv\Scripts\pip.exe install torch
)
echo.

echo [4/5] Installing core packages from requirements.txt...
.venv\Scripts\pip.exe install -r requirements.txt
if !errorlevel! neq 0 (
    echo [WARNING] Some packages reported warnings. Verifying essential packages...
    .venv\Scripts\pip.exe install faster-whisper yt-dlp opencv-python gradio requests
)
echo [OK] Python packages installed.
echo.

echo [5/5] Checking and installing portable FFmpeg (if missing)...
set "FFMPEG_FOUND="

where ffmpeg >nul 2>&1
if !errorlevel! equ 0 (
    set "FFMPEG_FOUND=system_path"
    goto :FFMPEG_READY
)

if exist "tools\ffmpeg\bin\ffmpeg.exe" (
    set "FFMPEG_FOUND=tools\ffmpeg\bin\ffmpeg.exe"
    goto :FFMPEG_READY
)

for /d %%D in (ffmpeg* tools\ffmpeg*) do (
    if exist "%%D\bin\ffmpeg.exe" set "FFMPEG_FOUND=%%D\bin\ffmpeg.exe"
    if exist "%%D\ffmpeg.exe" set "FFMPEG_FOUND=%%D\ffmpeg.exe"
    for /d %%N in ("%%D\ffmpeg*") do (
        if exist "%%N\bin\ffmpeg.exe" set "FFMPEG_FOUND=%%N\bin\ffmpeg.exe"
    )
)

:FFMPEG_READY
if defined FFMPEG_FOUND (
    echo [OK] FFmpeg detected: !FFMPEG_FOUND!
    goto :SETUP_DONE
)

echo FFmpeg not found. Downloading portable FFmpeg release (~90 MB)...
if not exist "tools\ffmpeg" mkdir "tools\ffmpeg"
powershell -NoProfile -ExecutionPolicy Bypass -Command "try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $zip = 'temp\ffmpeg_release.zip'; Invoke-WebRequest -Uri 'https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip' -OutFile $zip -UseBasicParsing; Expand-Archive -Path $zip -DestinationPath 'temp\ffmpeg_extract' -Force; $binDir = Get-ChildItem -Path 'temp\ffmpeg_extract' -Recurse -Filter 'ffmpeg.exe' | Select-Object -First 1 -ExpandProperty DirectoryName; if ($binDir) { New-Item -ItemType Directory -Path 'tools\ffmpeg\bin' -Force | Out-Null; Copy-Item -Path (Join-Path $binDir '*.exe') -Destination 'tools\ffmpeg\bin\' -Force; Write-Host '[OK] Portable FFmpeg installed to tools\ffmpeg\bin\'; } else { exit 1 }; Remove-Item -Path $zip, 'temp\ffmpeg_extract' -Recurse -Force -ErrorAction SilentlyContinue; } catch { Write-Host '[ERROR] FFmpeg auto-download failed:' $_.Exception.Message; exit 1 }"
if !errorlevel! neq 0 (
    echo [WARNING] Automatic FFmpeg download failed.
    echo Please download FFmpeg manually from https://www.gyan.dev/ffmpeg/builds/
    echo and place ffmpeg.exe and ffprobe.exe inside: tools\ffmpeg\bin\
)

:SETUP_DONE
echo.
echo =====================================================================
echo    SETUP COMPLETE!
echo    - Run 'scripts\2_test_gpu_nvenc.bat' to verify GPU NVENC hardware encoding
echo    - Run 'scripts\3_run_app.bat' (or 'scripts\run.bat') to launch AutoClipper
echo =====================================================================
echo.
pause
