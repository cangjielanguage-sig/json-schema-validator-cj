function Remove-FilesByPattern(
    [Parameter(Mandatory)] [string] $pattern,
    [Parameter(Mandatory)] [string] $description
)
{
    try
    {
        Write-Host "Removing $description..."
        $files = Get-ChildItem -Path . -Recurse -Filter $pattern -Depth 6 -ErrorAction SilentlyContinue

        if ($files) {
            $files | Remove-Item -Force -ErrorAction SilentlyContinue
            Write-Host "[OK] $description removed ($($files.Count) files)" -ForegroundColor Green
        } else {
            Write-Host "[INFO] No $description found to remove" -ForegroundColor Yellow
        }
    }
    catch {
        Write-Host "[ERROR] Failed to remove files by pattern $pattern" -ForegroundColor Red
        throw "Failed to remove files by pattern: $pattern"
    }
}
