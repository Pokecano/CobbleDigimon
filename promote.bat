@echo off
REM Assemble finished WIP Digimon into CobbleDigimon-addon (runs promote.ps1).
REM This includes models, animations, textures, posers, species data, generated
REM resolvers, and any flat xx_yy.json localization files found in each WIP folder.
REM
REM   - no argument = promote every WIP Digimon that has a *.geo.json model
REM   - one argument = promote only that Digimon, for example: promote.bat greymon
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0promote.ps1" %*
echo.
pause
