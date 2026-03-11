# Set error action preference to stop on errors
$ErrorActionPreference = "Stop"

Import-Module $PSScriptRoot/../../../scripts/functions/Invoke-Process.ps1

$projectName = "json-schema-validator-benchmarks-java"

try {
    Set-Location "$PSScriptRoot/.."

#    Write-Host "Running benchmarks for $projectName as executable..."
#    Invoke-Process -cmd "./gradlew" -cmdArgs "clean run"
#    Write-Host "[OK] Benchmarks for $projectName as executable succeeded" -ForegroundColor Green

    Write-Host "Running benchmarks for $projectName via JMH..."
    Invoke-Process -cmd "./gradlew" -cmdArgs "clean jmh"
    Write-Host "[OK] Benchmarks for $projectName via JMH succeeded" -ForegroundColor Green
    Write-Host "JSON report written to build/reports/jmh/jmh.json" -ForegroundColor Yellow

    Write-Host ""
    Write-Host "[STATUS] $projectName build and benchmarks succeeded" -ForegroundColor Green
    Write-Host ""
    
} catch {
    Write-Host ""
    Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    exit 1
}
