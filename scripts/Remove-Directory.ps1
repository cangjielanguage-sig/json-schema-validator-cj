param(
    [string]$directory,
    [string]$description
)

$ErrorActionPreference = "Stop"

if (Test-Path -Path $directory -PathType Container) {
    Write-Host "Removing $description..."
    try {
        # Удаляем директорию рекурсивно
        Remove-Item -Path $directory -Recurse -Force
        Write-Host "[OK] $description removed" -ForegroundColor Green
    }
    catch {
        Write-Host "[ERROR] Failed to remove $directory" -ForegroundColor Red
        exit 1
    }
}
