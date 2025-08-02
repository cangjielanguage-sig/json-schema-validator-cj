# Set error action preference to stop on errors
$ErrorActionPreference = "Stop"

Import-Module $PSScriptRoot/../../../scripts/functions/Invoke-Process.ps1

$projectName = "json-schema-validator-benchmarks"

try {
    Set-Location "$PSScriptRoot/.."

    Write-Host "Cleaning $projectName..."
    Invoke-Process -cmd "cjpm" -cmdArgs "clean"
    Write-Host "[OK] $projectName clean succeeded" -ForegroundColor Green

    Write-Host "Cleaning $projectName..."
    Invoke-Process -cmd "cjfmt" -cmdArgs "-d src"
    Write-Host "[OK] $projectName clean succeeded" -ForegroundColor Green

    Write-Host "Building $projectName..."
    Invoke-Process -cmd "cjpm" -cmdArgs "build" # --verbose
    Write-Host "[OK] $projectName build succeeded" -ForegroundColor Green
    
    Write-Host "Running benchmarks as $project_name executable..."
    Invoke-Process -cmd "cjpm" -cmdArgs "run" # --verbose
    Write-Host "[OK] Benchmarks as $project_name executable succeeded" -ForegroundColor Green

    Write-Host "Running benchmarks as $project_name tests..."
    Invoke-Process -cmd "cjpm" -cmdArgs "bench --jobs 16 --no-color" # --verbose
    Write-Host "[OK] Benchmarks as $project_name tests succeeded" -ForegroundColor Green

    Write-Host ""
    Write-Host "[STATUS] $projectName build and tests succeeded" -ForegroundColor Green
    Write-Host ""
    
} catch {
    Write-Host ""
    Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    exit 1
}
