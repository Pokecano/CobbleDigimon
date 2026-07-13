@echo off
REM Promote one folder from WIP\MOVES into CobbleDigimon-addon.
REM Example: promote-move.bat giga_destroyer
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0promote-move.ps1" %*
echo.
pause
