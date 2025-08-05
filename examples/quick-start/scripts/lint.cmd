@echo off

powershell.exe -ExecutionPolicy Bypass -File "%~dp0Invoke-Lint.ps1"
if %ERRORLEVEL% neq 0 goto ERROR

goto OK

:ERROR
exit /b 1

:OK