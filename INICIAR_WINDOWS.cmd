@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0INICIAR.ps1"
if errorlevel 1 echo No pudo arrancar el servidor. Revisa el error anterior.
pause
