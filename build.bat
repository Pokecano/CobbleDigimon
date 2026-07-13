@echo off
REM Double-click this to build the distributable zips (runs build.ps1).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0build.ps1"
echo.
pause
