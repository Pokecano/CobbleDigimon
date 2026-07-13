@echo off
REM Build a poser for one mon from poser.template.json + its model/animation.
REM Usage:  make-poser.bat metalgreymon      (double-clicking will prompt for the name)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0make-poser.ps1" %*
echo.
pause
