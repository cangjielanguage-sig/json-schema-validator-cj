function Remove-Directory(
    [Parameter(Mandatory)] [string] $directory,
    [Parameter(Mandatory)] [string] $description
)
{
    if (Test-Path -Path $directory -PathType Container) {
        Write-Host "Removing $description..."
        try {
            # Remove directory recursively
            Remove-Item -Path $directory -Recurse -Force
            Write-Host "[OK] $description removed" -ForegroundColor Green
        }
        catch {
            Write-Host "[ERROR] Failed to remove $directory" -ForegroundColor Red
            throw "Failed to remove directory: $directory"
        }
    }
}
