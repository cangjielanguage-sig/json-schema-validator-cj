$ErrorActionPreference = "Stop"

Import-Module $PSScriptRoot/../../../scripts/functions/Invoke-Lint.ps1

$projectName = "hello-json-schema"

try {
    Invoke-Lint -projectName "$projectName" -projectDirectory "$PSScriptRoot/.."
} catch {
    Write-Host ""
    Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    exit 1
}