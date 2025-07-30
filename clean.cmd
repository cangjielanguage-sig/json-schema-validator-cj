@echo off

pushd "%cd%"

cd /d "%~dp0"
if %ERRORLEVEL% neq 0 goto ERROR

powershell -ExecutionPolicy Bypass -File "%~dp0scripts/Remove-Directory.ps1" -directory "%~dp0validator/.cache" -description "validator cache directory"
powershell -ExecutionPolicy Bypass -File "%~dp0scripts/Remove-Directory.ps1" -directory "%~dp0validator/target" -description "validator target directory"
powershell -ExecutionPolicy Bypass -File "%~dp0scripts/Remove-Directory.ps1" -directory "%~dp0validator/cov_output" -description "validator coverage output directory"
powershell -ExecutionPolicy Bypass -File "%~dp0scripts/Remove-Directory.ps1" -directory "%~dp0validator/reports" -description "validator reports directory"
powershell -ExecutionPolicy Bypass -File "%~dp0scripts/Remove-Directory.ps1" -directory "%~dp0validator/reports_with_tests" -description "reports with tests directory"

powershell -ExecutionPolicy Bypass -File "%~dp0scripts/Remove-Directory.ps1" -directory "%~dp0benchmarks/.cache" -description "benchmark cache directory"
powershell -ExecutionPolicy Bypass -File "%~dp0scripts/Remove-Directory.ps1" -directory "%~dp0benchmarks/target" -description "benchmark target directory"

powershell -ExecutionPolicy Bypass -File "%~dp0scripts/Remove-Directory.ps1" -directory "%~dp0examples/hello-json-schema/.cache" -description "hello-json-schema cache directory"
powershell -ExecutionPolicy Bypass -File "%~dp0scripts/Remove-Directory.ps1" -directory "%~dp0examples/hello-json-schema/target" -description "hello-json-schema target directory"

cd /d "%~dp0"
if %ERRORLEVEL% neq 0 goto ERROR

powershell -ExecutionPolicy Bypass -File "%~dp0scripts/Remove-FilesByPattern.ps1" -pattern "*.lock" -description "lock files"
powershell -ExecutionPolicy Bypass -File "%~dp0scripts/Remove-FilesByPattern.ps1" -pattern "*.gcno" -description "gcno files"
powershell -ExecutionPolicy Bypass -File "%~dp0scripts/Remove-FilesByPattern.ps1" -pattern "*.gcda" -description "gcda files"
powershell -ExecutionPolicy Bypass -File "%~dp0scripts/Remove-FilesByPattern.ps1" -pattern "*.macrocall" -description "macrocall files"
powershell -ExecutionPolicy Bypass -File "%~dp0scripts/Remove-FilesByPattern.ps1" -pattern "*.log" -description "log files"

@REM echo Removing %~dp0validator/*.lock
@REM del "%~dp0validator/*.lock"
@REM echo lock files removed

@REM echo Removing %~dp0validator/*.gcno
@REM del "%~dp0validator/*.gcno"
@REM echo gcno files removed

@REM echo Removing %~dp0validator/*.gcda
@REM del "%~dp0validator/*.gcda"
@REM echo gcda files removed

@REM echo Removing %~dp0validator/*.macrocall
@REM del "%~dp0validator/*.macrocall"
@REM echo macrocall files removed

@REM echo Removing %~dp0validator/*.log
@REM del "%~dp0validator/*.log"
@REM echo log files removed

echo.
echo [STATUS] Cleanup succeeded
echo.

goto OK

:ERROR
popd
exit /b 1

:OK
popd
