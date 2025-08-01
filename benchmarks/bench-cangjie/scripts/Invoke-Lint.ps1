$ErrorActionPreference = "Stop"

Import-Module $PSScriptRoot/../../../scripts/functions/Invoke-Lint.ps1

$projectName = "json-schema-validator-benchmarks"

try {
    Invoke-Lint -projectName "$projectName" -projectDirectory "$PSScriptRoot/.."
} catch {
    Write-Host ""
    Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    exit 1
}