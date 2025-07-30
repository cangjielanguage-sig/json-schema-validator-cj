@echo off

pushd "%cd%"

cd /d "%~dp0"
if %ERRORLEVEL% neq 0 goto ERROR

set DESCRIPTION=coverage report directory
set DIRECTORY=%~dp0reports/coverage
set COVERAGE_REPORT_DIRECTORY=%DIRECTORY%

if exist "%DIRECTORY%" (
    echo Removing %DESCRIPTION%...
    rmdir /s /q "%DIRECTORY%"
    if %ERRORLEVEL% neq 0 goto ERROR
    echo [OK] %DESCRIPTION% removed
)
echo Creating %DESCRIPTION%...
mkdir "%DIRECTORY%"
if %ERRORLEVEL% neq 0 goto ERROR
echo [OK] %DESCRIPTION% created

set DESCRIPTION=coverage report with tests directory
set DIRECTORY=%~dp0reports/coverage_with_tests
set COVERAGE_REPORT_WITH_TESTS_DIRECTORY=%DIRECTORY%

if exist "%DIRECTORY%" (
    echo Removing %DESCRIPTION%...
    rmdir /s /q "%DIRECTORY%"
    if %ERRORLEVEL% neq 0 goto ERROR
    echo [OK] %DESCRIPTION% removed
)
echo Creating %DESCRIPTION%...
mkdir "%DIRECTORY%"
if %ERRORLEVEL% neq 0 goto ERROR
echo [OK] %DESCRIPTION% created

set PROJECT_NAME=json-schema-validator

echo Building %PROJECT_NAME%...
rem # --verbose
cjpm build
if %ERRORLEVEL% neq 0 goto ERROR
echo [OK] %PROJECT_NAME% build succeeded

echo Testing %PROJECT_NAME%...
rem # --verbose
cjpm test --no-color --show-all-output --no-progress
if %ERRORLEVEL% neq 0 goto ERROR
echo [OK] %PROJECT_NAME% test succeeded

echo Building %PROJECT_NAME% with coverage enabled...
rem # --verbose
cjpm build --coverage
if %ERRORLEVEL% neq 0 goto ERROR
echo [OK] %PROJECT_NAME% build with coverage succeeded

echo Testing %PROJECT_NAME% with coverage enabled...
rem # --verbose
cjpm test --coverage --no-color --no-progress
if %ERRORLEVEL% neq 0 goto ERROR
echo [OK] %PROJECT_NAME% test with coverage succeeded

echo Generating %PROJECT_NAME% coverage report...
cjcov --html-details --branches --verbose --exclude=*_test.cj --output="%COVERAGE_REPORT_DIRECTORY%"
if %ERRORLEVEL% neq 0 goto ERROR
echo [OK] %PROJECT_NAME% coverage report generated

echo Generating %PROJECT_NAME% coverage report (with tests)...
cjcov --html-details --branches --verbose --output="%COVERAGE_REPORT_WITH_TESTS_DIRECTORY%"
if %ERRORLEVEL% neq 0 goto ERROR
echo [OK] %PROJECT_NAME% coverage report (with tests) generated

echo.
echo [STATUS] %PROJECT_NAME% build and tests succeeded
echo.

goto OK

:ERROR
popd
exit /b 1

:OK
popd
