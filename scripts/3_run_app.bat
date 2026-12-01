@echo off
cd /d "%~dp0.."
set "ROOT_DIR=%CD%"
title AutoClipper Dashboard
echo ========================================================
echo Launching AutoClipper Web Dashboard
echo ========================================================
echo.

:: Automatically free space on C: drive from previous Gradio temp files
if exist "%LOCALAPPDATA%\Temp\gradio" (
    echo Freeing stray Gradio cache from C: drive...
    rd /s /q "%LOCALAPPDATA%\Temp\gradio" 2>nul
)

:: Lock ALL temporary and staging directories 100% to project directory
set "TEMP=%ROOT_DIR%\temp"
set "TMP=%ROOT_DIR%\temp"
set "TMPDIR=%ROOT_DIR%\temp"
set "GRADIO_TEMP_DIR=%ROOT_DIR%\temp\gradio"
set "HF_HOME=%ROOT_DIR%\cache\huggingface"
set "TORCH_HOME=%ROOT_DIR%\cache\torch"

if not exist "%ROOT_DIR%\temp\gradio" mkdir "%ROOT_DIR%\temp\gradio"

echo Temp and Cache Location: %TEMP%
echo.

.venv\Scripts\python.exe app.py

echo.
pause
