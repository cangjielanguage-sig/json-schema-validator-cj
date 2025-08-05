@echo off

pushd "%cd%"

cd /d "%~dp0"
if %ERRORLEVEL% neq 0 goto ERROR

call "%~dp0clean.cmd"
if %ERRORLEVEL% neq 0 goto ERROR

rem validator
call "%~dp0validator/scripts/build-test.cmd"
if %ERRORLEVEL% neq 0 goto ERROR
call "%~dp0validator/scripts/lint.cmd"
if %ERRORLEVEL% neq 0 goto ERROR

rem examples\hello-json-schema
call "%~dp0examples\hello-world\scripts\build-test.cmd"
if %ERRORLEVEL% neq 0 goto ERROR
call "%~dp0examples\hello-json-schema\scripts\lint.cmd"
if %ERRORLEVEL% neq 0 goto ERROR
rem examples\quick-start
call "%~dp0examples\quick-start\scripts\build-test.cmd"
if %ERRORLEVEL% neq 0 goto ERROR
call "%~dp0examples\quick-start\scripts\lint.cmd"
if %ERRORLEVEL% neq 0 goto ERROR

rem benchmarks\bench-cangjie 
call "%~dp0benchmarks\bench-cangjie\scripts\build-test.cmd"
if %ERRORLEVEL% neq 0 goto ERROR
call "%~dp0benchmarks\bench-cangjie\scripts\lint.cmd"
if %ERRORLEVEL% neq 0 goto ERROR

rem benchmarks\bench-java
call "%~dp0benchmarks\bench-java\scripts\build-test.cmd"
if %ERRORLEVEL% neq 0 goto ERROR

echo.
echo [STATUS] Pre-commit checks succeeded
echo.

goto OK

:ERROR
popd
exit /b 1

:OK
popd
