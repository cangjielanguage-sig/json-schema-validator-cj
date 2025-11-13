# Set error action preference to stop on errors
$ErrorActionPreference = "Stop"

Import-Module $PSScriptRoot/../../../scripts/functions/Invoke-Process.ps1

$projectName = "json-schema-validator-benchmarks-cangjie"

try {
    Set-Location "$PSScriptRoot/.."

    Write-Host "Cleaning $projectName..."
    Invoke-Process -cmd "cjpm" -cmdArgs "clean"
    Write-Host "[OK] $projectName clean succeeded" -ForegroundColor Green

    Write-Host "Formatting $projectName..."
    Invoke-Process -cmd "cjfmt" -cmdArgs "-d src"
    Write-Host "[OK] $projectName formatting succeeded" -ForegroundColor Green

    Write-Host "Building $projectName..."
    Invoke-Process -cmd "cjpm" -cmdArgs "build -i" # --verbose
    Write-Host "[OK] $projectName build succeeded" -ForegroundColor Green

    Write-Host "Running benchmarks as executable (cjpm run)..."
    Invoke-Process -cmd "cjpm" -cmdArgs "run" # --verbose
    Write-Host "[OK] Benchmarks via cjpm run succeeded" -ForegroundColor Green

    Write-Host "Running benchmarks as tests (cjpm bench)..."
    Invoke-Process -cmd "cjpm" -cmdArgs "bench --jobs 16 --no-color --report-format csv_raw --report-path ./reports" # --verbose
    Write-Host "CSV report written to ./reports" -ForegroundColor Yellow
    Write-Host "[OK] Benchmarks as tests succeeded" -ForegroundColor Green

    Write-Host ""
    Write-Host "[STATUS] $projectName build and benchmarks succeeded" -ForegroundColor Green
    Write-Host ""
    
} catch {
    Write-Host ""
    Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    exit 1
}
