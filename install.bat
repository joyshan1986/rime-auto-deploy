@echo off
REM Rime Ice one-click installer - double-click to run
REM Invokes install.ps1 with ExecutionPolicy Bypass
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1"
echo.
pause
