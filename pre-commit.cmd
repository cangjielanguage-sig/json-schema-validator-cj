@echo off

pushd "%cd%"

cd /d "%~dp0"
if %ERRORLEVEL% neq 0 goto ERROR

call "%~dp0clean.cmd"
if %ERRORLEVEL% neq 0 goto ERROR

call "%~dp0validator/build-test.cmd"
if %ERRORLEVEL% neq 0 goto ERROR

rem TODO: implement remaining part of the script
rem call "%~dp0validator/lint.cmd"

rem call "%~dp0benchmarks/build-test.cmd"
rem call "%~dp0benchmarks/lint.cmd"

rem call "%~dp0examples/hello-json-schema/build-test.cmd"
rem call "%~dp0examples/hello-json-schema/lint.cmd"

echo.
echo [STATUS] Pre-commit checks succeeded
echo.

goto OK

:ERROR
popd
exit /b 1

:OK
popd
