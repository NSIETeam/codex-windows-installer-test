@echo off
setlocal
chcp 65001 >nul
set "CODEX_BUNDLE_DIR=%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1"
set "RC=%errorlevel%"
if /I "%~1"=="/S" goto :end
echo.
pause
:end
exit /b %RC%
