# Set error action preference to stop on errors
$ErrorActionPreference = "Stop"

Import-Module $PSScriptRoot/../../../scripts/functions/Invoke-Process.ps1

$projectName = "hello-json-schema"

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
    
    Write-Host "Testing $projectName..."
    Invoke-Process -cmd "cjpm" -cmdArgs "test --no-color --show-all-output" # --verbose --no-progress
    Write-Host "[OK] $projectName test succeeded" -ForegroundColor Green

    Write-Host "Executing $projectName..."
    Invoke-Process -cmd "cjpm" -cmdArgs "run"
    Write-Host "[OK] $projectName execution succeeded" -ForegroundColor Green

    Write-Host ""
    Write-Host "[STATUS] $projectName build and tests succeeded" -ForegroundColor Green
    Write-Host ""
    
} catch {
    Write-Host ""
    Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    exit 1
}
