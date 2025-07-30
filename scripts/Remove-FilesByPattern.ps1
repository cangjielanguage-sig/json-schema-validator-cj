param(
    [string]$pattern,
    [string]$description
)

$ErrorActionPreference = "Stop"

try
{
    Write-Host "Removing $description..."
    $files = Get-ChildItem -Path . -Recurse -Filter $pattern -Depth 6 -ErrorAction SilentlyContinue

    if ($files) {
        $files | Remove-Item -Force # -ErrorAction SilentlyContinue
        Write-Host "[OK] $description removed ($($files.Count) files)" -ForegroundColor Green
    }
}
catch {
    Write-Host "[ERROR] Failed to remove fiels by pattern $pattern" -ForegroundColor Red
    exit 1
}
