function Join-PathMultiple(
        [Parameter(Mandatory)] [string] $BasePath,
        [Parameter(ValueFromRemainingArguments)] [string[]] $AdditionalPaths
)
{    
    $result = $BasePath
    
    foreach ($path in $AdditionalPaths) {
        $result = Join-Path $result $path
    }
    
    return $result
}