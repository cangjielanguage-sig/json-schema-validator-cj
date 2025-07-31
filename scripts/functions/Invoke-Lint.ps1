function Invoke-Lint (
        [Parameter(Mandatory)] [string] $projectName,
        [Parameter(Mandatory)] [string] $projectDirectory
)
{    
    Import-Module $PSScriptRoot/Remove-FilesByPattern.ps1
    Import-Module $PSScriptRoot/Invoke-Process.ps1
    Import-Module $PSScriptRoot/Join-PathMultiple.ps1

    $currentLocation = Get-Location

    # "cjpm build --lint --verbose" command hangs with Cangjie 1.0.0 - https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/44
    # Use cjlint workaround instead

    $cjlintOutputFile = ".\cjlint.log"
    $cjlintErrorOutputFile = ".\cjlint_error.log"
    $cjlintNoColorOutputFile = ".\cjlint_nocolor.log"
    $cjlintConfigDirectory = Join-PathMultiple $PSScriptRoot ".." "cjlint" # path to the directory with cjlint "config" directory

    try {
        Set-Location $projectDirectory
        
        Remove-FilesByPattern -pattern "*.log" -description "$projectName cjlint log files"

        Write-Host "Running cjlint for $projectName..."
        Write-Host ""
        Write-Host "Following cjlint rules are removed from cjlint config file: validator/config/cjlint_rule_list.json"
        Write-Host "[G.OTH.02] error: G.OTH.02: 127:0:0:1, is sensitive information is hard-coded in the program" -ForegroundColor Blue
        Write-Host "[G.OTH.03] error: G.OTH.03: https://qwerty.tld is public url, hard-coded in the program" -ForegroundColor Blue
        Write-Host "[G.FUN.02] error: G.FUN.02: Parameter 'qwerty' is unused parameter" -ForegroundColor Blue
        Write-Host "[G.ITF.04] warning: G.ITF.04: The type of parameter 'qwerty' is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter." -ForegroundColor Blue
        Write-Host "[G.EXP.03] error: G.EXP.03: Right operand 'qwerty' include side effect" -ForegroundColor Blue
        Write-Host "[G.CHK.04] error: G.CHK.04: Regular expression: '...' is susceptible to ReDos attacks, any regular expression containing a grouping expression with repetition that is itself repeated is going to be vulnerable." -ForegroundColor Blue
        Write-Host "To enable the rule, please append the id of the rule to the config file: validator/config/cjlint_rule_list.json"
        Write-Host ""

        # -f - source directory to analyze
        # -c - path to the directory with cjlint "config" directory 
        $cjlintArgs = "-f src -c `"$cjlintConfigDirectory`""

        Invoke-Process -cmd "cjlint" -cmdArgs $cjlintArgs -redirectStandardOutput "$cjlintOutputFile" -redirectStandardError "$cjlintErrorOutputFile"
        
        # Combine output and error streams
        $outputContent = ""
        $errorContent = ""
        
        if (Test-Path $cjlintOutputFile) {
            $outputContent = Get-Content $cjlintOutputFile -Raw -ErrorAction SilentlyContinue
        }
        
        if (Test-Path $cjlintErrorOutputFile) {
            $errorContent = Get-Content $cjlintErrorOutputFile -Raw -ErrorAction SilentlyContinue
        }
        
        $combinedOutput = $outputContent + $errorContent
        $combinedOutput | Out-File -FilePath $cjlintOutputFile -Encoding UTF8
        

        Write-Host "[OK] $projectName cjlint succeeded" -ForegroundColor Green

        Write-Host "Removing ANSI colors from $projectName cjlint output..."
        $content = Get-Content $cjlintOutputFile -Raw
        # Remove ANSI escape sequences
        $cleanContent = $content -replace '\x1B\[[0-9;]*[mK]', ''
        $cleanContent | Out-File -FilePath $cjlintNoColorOutputFile -Encoding UTF8
        Write-Host "[OK] $projectName cjlint output decolorized" -ForegroundColor Green

        $errorLines = Get-Content $cjlintNoColorOutputFile | Where-Object { $_ -match "error:" }
        if ($errorLines) {
            Write-Host "$projectName cjlint errors:"
            Write-Host "===================="
            $errorLines | ForEach-Object { Write-Host $_ }
            Write-Host "===================="
            Write-Host ""
            Write-Host "[FAIL]: $projectName cjlint errors detected" -ForegroundColor Red
            Write-Host ""
            throw "$projectName cjlint errors detected"
        }

        Write-Host ""
        Write-Host "[STATUS] $projectName lint succeeded" -ForegroundColor Green
        Write-Host ""

    } catch {
        Write-Host ""
        Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
        Write-Host ""
        throw "$projectName cjlint failed: $($_.Exception.Message)"
    } finally {
        Set-Location $currentLocation
    }
}
