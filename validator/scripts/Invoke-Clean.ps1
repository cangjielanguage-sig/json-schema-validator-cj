# Set error action preference to stop on errors
$ErrorActionPreference = "Stop"

Import-Module $PSScriptRoot/../../scripts/functions/Invoke-Process.ps1
Import-Module $PSScriptRoot/../../scripts/functions/Remove-Directory.ps1
Import-Module $PSScriptRoot/../../scripts/functions/Remove-FilesByPattern.ps1

$projectName = "json-schema-validator"

try {
    Set-Location "$PSScriptRoot/.."

    Write-Host "Cleaning $projectName..."
    Invoke-Process -cmd "cjpm" -cmdArgs "clean"
    Write-Host "[OK] $projectName clean succeeded" -ForegroundColor Green

    Remove-Directory -directory ".cache"                -description "$projectName cache directory"
    Remove-Directory -directory "target"                -description "$projectName target directory"
    Remove-Directory -directory "cov_output"            -description "$projectName coverage output directory"
    Remove-Directory -directory "reports"               -description "$projectName reports directory"
    Remove-Directory -directory "reports_with_tests"    -description "$projectName reports with tests directory"
    Remove-Directory -directory "reports_with_coverage" -description "$projectName reports with coverage directory"

    Remove-FilesByPattern -pattern "*.lock"      -description "$projectName lock files"
    Remove-FilesByPattern -pattern "*.gcno"      -description "$projectName gcno files"
    Remove-FilesByPattern -pattern "*.gcda"      -description "$projectName gcda files"
    Remove-FilesByPattern -pattern "*.macrocall" -description "$projectName macrocall files"
    Remove-FilesByPattern -pattern "*.log"       -description "$projectName log files"

    Write-Host ""
    Write-Host "[STATUS] $projectName cleanup succeeded" -ForegroundColor Green
    Write-Host ""
    
} catch {
    Write-Host ""
    Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    exit 1
} 