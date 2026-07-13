@echo off
REM Double-click this to push CobbleDigimon into your Minecraft instance (runs deploy.ps1).
REM Close Minecraft first (the game overwrites options.txt when it exits).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0deploy.ps1"
echo.
pause
