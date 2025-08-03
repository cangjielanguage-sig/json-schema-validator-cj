function Invoke-Process(
    [Parameter(Mandatory)] [String] $cmd,
    [Parameter(Mandatory)] [String] $cmdArgs,
                           [String] $redirectStandardInput = $null,
                           [String] $redirectStandardOutput = $null,
                           [String] $redirectStandardError = $null,
                           [ValidateSet("Invoke-Expression", "Start-Process")]
                           [String] $invokeType = "Start-Process")
{
    # Write-Host "[DEBUG] Invoke-Process(...)"
    Write-Host "$cmd $cmdArgs" -ForegroundColor Yellow

    if ($invokeType -eq "Start-Process") {
        if ($redirectStandardInput -and $redirectStandardOutput) {
            # Write-Host "[DEBUG] Start process with both standard input and output redirection"
            # Write-Host "[DEBUG] Redirect standard input: $redirectStandardInput"
            # Write-Host "[DEBUG] Redirect standard output: $redirectStandardOutput"
            # Write-Host "[DEBUG] Remove standard output file if exists: $redirectStandardOutput"
            Remove-Item -Path $redirectStandardOutput -ErrorAction SilentlyContinue
            # New-Item $redirectStandardOutput -ItemType File
            $process = Start-Process `
                -FilePath $cmd -ArgumentList $cmdArgs `
                -Wait -PassThru -NoNewWindow `
                -RedirectStandardInput $redirectStandardInput `
                -RedirectStandardOutput $redirectStandardOutput
            $exitCode = $process.ExitCode
        } elseif (!$redirectStandardInput -and !$redirectStandardOutput) {
            # Write-Host "[DEBUG] Start process"
            $process = Start-Process `
                -FilePath $cmd -ArgumentList $cmdArgs `
                -Wait -PassThru -NoNewWindow
            $exitCode = $process.ExitCode
        } elseif ($redirectStandardInput) {
            # Write-Host "[DEBUG] Start process with standard input redirection"
            # Write-Host "[DEBUG] Redirect standard input: $redirectStandardInput"
            $process = Start-Process `
                -FilePath $cmd -ArgumentList $cmdArgs `
                -Wait -PassThru -NoNewWindow `
                -RedirectStandardInput $redirectStandardInput
            $exitCode = $process.ExitCode
        } elseif ($redirectStandardOutput) {
            # Write-Host "[DEBUG] Start process with standard output redirection"
            # Write-Host "[DEBUG] Redirect standard output: $redirectStandardOutput"
            # Write-Host "[DEBUG] Remove standard output file if exists - $redirectStandardOutput"
            Remove-Item -Path $redirectStandardOutput -ErrorAction SilentlyContinue
            # New-Item $redirectStandardOutput -ItemType File
            $process = Start-Process `
                -FilePath $cmd -ArgumentList $cmdArgs `
                -Wait -PassThru -NoNewWindow `
                -RedirectStandardOutput $redirectStandardOutput `
                -RedirectStandardError $redirectStandardError
            $exitCode = $process.ExitCode
        }
    } else {
        Invoke-Expression "$cmd $cmdArgs"
        $exitCode = $LASTEXITCODE
    }

    # Write-Host "[DEBUG] Process exit code: $exitCode"

    if ($exitCode -ne 0) {
        Write-Error "Process failed with exit code: $exitCode" -ForegroundColor Red
        exit 1
    }
}
