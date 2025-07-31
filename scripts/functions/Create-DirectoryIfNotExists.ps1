function Create-DirectoryIfNotExists(
    [Parameter(Mandatory)] [string] $directory,
    [Parameter(Mandatory)] [string] $description
)
{
    if (!(Test-Path -Path $directory -PathType Container)) {
        Write-Host "Creating $description..."
        New-Item -Path $directory -ItemType Directory -Force | Out-Null
        Write-Host "[OK] $description created" -ForegroundColor Green
    }
}