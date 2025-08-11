# Set error action preference to stop on errors
$ErrorActionPreference = "Stop"

Import-Module $PSScriptRoot/../../scripts/functions/Invoke-Process.ps1
Import-Module $PSScriptRoot/../../scripts/functions/Remove-Directory.ps1
Import-Module $PSScriptRoot/../../scripts/functions/Create-DirectoryIfNotExists.ps1
Import-Module $PSScriptRoot/../../scripts/functions/Join-PathMultiple.ps1

$projectName = "json-schema-validator"

try {
    Set-Location "$PSScriptRoot/.."

    # Define coverage directory paths
    $coverageReportDir = Join-PathMultiple $PSScriptRoot ".." "reports" "coverage"
    $coverageWithTestsReportDir = Join-PathMultiple $PSScriptRoot ".." "reports" "coverage_with_tests"

    # Remove and create coverage directories
    Remove-Directory            -directory $coverageReportDir          -description "$projectName coverage report directory"
    Create-DirectoryIfNotExists -directory $coverageReportDir          -description "$projectName coverage report directory"
    Remove-Directory            -directory $coverageWithTestsReportDir -description "$projectName coverage report (with tests) directory"
    Create-DirectoryIfNotExists -directory $coverageWithTestsReportDir -description "$projectName coverage report (with tests) directory"

    Write-Host "Cleaning $projectName..."
    Invoke-Process -cmd "cjpm" -cmdArgs "clean"
    Write-Host "[OK] $projectName clean succeeded" -ForegroundColor Green

    Write-Host "Cleaning $projectName..."
    Invoke-Process -cmd "cjfmt" -cmdArgs "-d src"
    Write-Host "[OK] $projectName clean succeeded" -ForegroundColor Green

    Write-Host "Building $projectName..."
    Invoke-Process -cmd "cjpm" -cmdArgs "build" # --verbose
    Write-Host "[OK] $projectName build succeeded" -ForegroundColor Green
    
    Write-Host "Testing $projectName..."
    Invoke-Process -cmd "cjpm" -cmdArgs "test --no-color --show-all-output" # --verbose --no-progress
    Write-Host "[OK] $projectName test succeeded" -ForegroundColor Green
    
    Write-Host "Building $projectName with coverage enabled..."
    Invoke-Process -cmd "cjpm" -cmdArgs "build --coverage" # --verbose
    Write-Host "[OK] $projectName build with coverage succeeded" -ForegroundColor Green
    
    Write-Host "Testing $projectName with coverage enabled..."
    Invoke-Process -cmd "cjpm" -cmdArgs "test --coverage --no-color" # --verbose --no-progress
    Write-Host "[OK] $projectName test with coverage succeeded" -ForegroundColor Green
    
    Write-Host "Generating $projectName coverage report..."
    Invoke-Process -cmd "cjcov" -cmdArgs "--html-details --branches --verbose --exclude=*_test.cj --output=`"$coverageReportDir`""
    Write-Host "[OK] $projectName coverage report generated" -ForegroundColor Green
    
    Write-Host "Generating $projectName coverage report (with tests)..."
    Invoke-Process -cmd "cjcov" -cmdArgs "--html-details --branches --verbose --output=`"$coverageWithTestsReportDir`""
    Write-Host "[OK] $projectName coverage report (with tests) generated" -ForegroundColor Green
    
    Write-Host ""
    Write-Host "[STATUS] $projectName build and tests succeeded" -ForegroundColor Green
    Write-Host ""
    
}
catch {
    Write-Host ""
    Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    exit 1
} 