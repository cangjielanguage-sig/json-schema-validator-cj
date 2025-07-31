$ErrorActionPreference = "Stop"

Import-Module $PSScriptRoot/../../scripts/functions/Invoke-Lint.ps1

try {
    Invoke-Lint -projectName "json-schema-validator" -projectDirectory "$PSScriptRoot/.."
} catch {
    Write-Host ""
    Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    exit 1
}