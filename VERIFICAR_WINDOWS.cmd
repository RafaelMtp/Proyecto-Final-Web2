@echo off
pushd "%~dp0"
dotnet build "%~dp0Proyecto_Final_Web2.sln" -c Release --nologo
if errorlevel 1 (echo Hay errores. Revisa los mensajes anteriores.) else (echo Compilacion correcta.)
popd
pause
