@echo off
REM Script batch para iniciar CloudEduHub-Mini
REM Este archivo funciona incluso si PowerShell tiene restricciones

cd /d "%~dp0"
powershell.exe -ExecutionPolicy Bypass -File "start.ps1"
pause

