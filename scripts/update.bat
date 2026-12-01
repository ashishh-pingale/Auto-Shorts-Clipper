@echo off
setlocal enabledelayedexpansion
cd /d "%~dp0.."
set "ROOT_DIR=%CD%"
title AutoClipper - Updater

echo =====================================================================
echo    AutoClipper - Updating to Latest Version
echo =====================================================================
echo.

if not exist "%ROOT_DIR%\temp\pip_cache" mkdir "%ROOT_DIR%\temp\pip_cache"
set "TEMP=%ROOT_DIR%\temp"
set "TMP=%ROOT_DIR%\temp"
set "TMPDIR=%ROOT_DIR%\temp"
set "PIP_CACHE_DIR=%ROOT_DIR%\temp\pip_cache"

if not exist ".git" (
    echo [ERROR] This folder was not cloned with Git.
    echo Please download the latest release from:
    echo https://github.com/ashishh-pingale/Auto-Shorts-Clipper
    pause
    exit /b 1
)

where git >nul 2>&1
if !errorlevel! neq 0 (
    echo [ERROR] Git is not installed or not in PATH.
    echo Please install Git from https://git-scm.com/ or download the latest ZIP from GitHub.
    pause
    exit /b 1
)

echo [1/2] Pulling latest changes from GitHub (main)...
git pull origin main
if !errorlevel! neq 0 (
    echo [ERROR] git pull failed. If you modified local files, commit or stash them first.
    pause
    exit /b 1
)
echo.

if exist ".venv\Scripts\pip.exe" (
    echo [2/2] Updating Python dependencies from requirements.txt...
    .venv\Scripts\pip.exe install -r requirements.txt
) else (
    echo [INFO] .venv not found. Run 'scripts\1_install_setup.bat' to set up the environment.
)

echo.
if exist "version.txt" (
    set /p NEW_VER=<version.txt
    echo [OK] AutoClipper is now at version !NEW_VER!
)
echo Run 'scripts\3_run_app.bat' (or 'scripts\run.bat') to launch.
echo.
pause
