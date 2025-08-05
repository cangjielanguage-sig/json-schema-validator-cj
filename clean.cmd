@echo off

pushd "%cd%"

cd /d "%~dp0"
if %ERRORLEVEL% neq 0 goto ERROR

call "%~dp0validator\scripts\clean.cmd"
if %ERRORLEVEL% neq 0 goto ERROR

call "%~dp0examples\hello-world\scripts\clean.cmd"
if %ERRORLEVEL% neq 0 goto ERROR
call "%~dp0examples\quick-start\scripts\clean.cmd"
if %ERRORLEVEL% neq 0 goto ERROR

call "%~dp0benchmarks\bench-cangjie\scripts\clean.cmd"
if %ERRORLEVEL% neq 0 goto ERROR

call "%~dp0benchmarks\bench-java\scripts\clean.cmd"
if %ERRORLEVEL% neq 0 goto ERROR

echo.
echo [STATUS] Cleanup succeeded
echo.

goto OK

:ERROR
popd
exit /b 1

:OK
popd
