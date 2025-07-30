@echo off

pushd "%cd%"

cd /d "%~dp0../clean.cmd"
if %ERRORLEVEL% neq 0 goto ERROR

goto OK

:ERROR
popd
exit /b 1

:OK
popd
