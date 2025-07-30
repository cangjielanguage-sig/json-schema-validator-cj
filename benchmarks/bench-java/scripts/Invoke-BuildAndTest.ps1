# Set error action preference to stop on errors
$ErrorActionPreference = "Stop"

Import-Module $PSScriptRoot/../../../scripts/functions/Invoke-Process.ps1

$projectName = "json-schema-validator-benchmarks-java"

try {
    Set-Location "$PSScriptRoot/.."

    Write-Host "Running benchmarks for $project_name as executable..."
    Invoke-Process -cmd "./gradlew" -cmdArgs "clean run"
    Write-Host "[OK] Benchmarks for $project_name as executable succeeded" -ForegroundColor Green

    Write-Host "Running benchmarks for $project_name via JMH..."
    Invoke-Process -cmd "./gradlew" -cmdArgs "clean jmh"
    Write-Host "[OK] Benchmarks for $project_name via JMH succeeded" -ForegroundColor Green

    Write-Host ""
    Write-Host "[STATUS] $projectName build and tests succeeded" -ForegroundColor Green
    Write-Host ""
    
} catch {
    Write-Host ""
    Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    exit 1
}
