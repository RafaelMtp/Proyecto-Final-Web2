@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0CONFIGURAR.ps1"
if errorlevel 1 echo No se completo la configuracion. Revisa el error anterior.
pause
