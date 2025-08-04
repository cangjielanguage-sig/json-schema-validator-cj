# Set error action preference to stop on errors
$ErrorActionPreference = "Stop"

Import-Module $PSScriptRoot/functions/Invoke-Process.ps1

try {
    Set-Location "$PSScriptRoot/.."

    Write-Host "Patching TOML files..."
    
    # Get the CANGJIE_STDX_PATH environment variable
    $cangjieStdxPath = $env:CANGJIE_STDX_PATH
    
    if ([string]::IsNullOrEmpty($cangjieStdxPath)) {
        Write-Host "Skipping TOML patching"
        Write-Host "[ERROR] CANGJIE_STDX_PATH environment variable is not set or empty" -ForegroundColor Red
        exit 1
    }
    
    Write-Host "CANGJIE_STDX_PATH = $cangjieStdxPath"
    
    # Determine if we're on Windows to handle path separators correctly
    if ($PSVersionTable.PSVersion.Major -ge 6) {
        # PowerShell Core 6+ has $IsWindows variable
        $isWindowsOS = $IsWindows
    } else {
        # Windows PowerShell (5.x and below) only runs on Windows
        $isWindowsOS = $true
    }
    
    # For Windows, we need to escape backslashes in paths
    if ($isWindowsOS) {
        $escapedPath = $cangjieStdxPath -replace '\\', '\\'
        Write-Host "Windows detected - using escaped path: $escapedPath"
    } else {
        $escapedPath = $cangjieStdxPath
        Write-Host "Unix-like system detected - using path as-is: $escapedPath"
    }
    
    # Find all .toml files recursively
    $tomlFiles = Get-ChildItem -Path "." -Filter "*.toml" -Recurse -File
    
    if ($tomlFiles.Count -eq 0) {
        Write-Host "No .toml files found"
        exit 1
    }
    
    Write-Host "Found $($tomlFiles.Count) .toml files"
    
    $patchedCount = 0
    $unchangedCount = 0
    
    foreach ($file in $tomlFiles) {
        $relativePath = $file.FullName.Substring((Get-Location).Path.Length + 1)
        Write-Host "Processing $relativePath"
        
        # Read the file content
        $content = Get-Content -Path $file.FullName -Raw -Encoding UTF8
        
        # Check if the file contains the placeholder
        if ($content -match '\$\{CANGJIE_STDX_PATH\}') {
            # Replace the placeholder with the actual path
            $newContent = $content -replace '\$\{CANGJIE_STDX_PATH\}', $escapedPath
            
            # Write the updated content back to the file
            Set-Content -Path $file.FullName -Value $newContent -Encoding UTF8 -NoNewline
            
            Write-Host "Patched $relativePath"
            $patchedCount++
        } else {
            Write-Host "Unchanged $relativePath (no placeholder found)"
            $unchangedCount++
        }
    }
    
    Write-Host ""
    Write-Host "[STATUS] TOML patching completed" -ForegroundColor Green
    Write-Host "Patched: $patchedCount files, Unchanged: $unchangedCount files" -ForegroundColor Green
    Write-Host ""
    
} catch {
    Write-Host ""
    Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    exit 1
}
