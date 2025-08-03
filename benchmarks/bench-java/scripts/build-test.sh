#!/usr/bin/env bash

set -eu

# Directory variables
script_home_directory=$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo_root_directory=$(cd "$script_home_directory/../../.." && pwd)

# PowerShell detection
powershell_cmd=$("$repo_root_directory/scripts/detect-powershell.sh")

# Execute PowerShell scripts
$powershell_cmd -ExecutionPolicy Bypass -File "$script_home_directory/Invoke-Clean.ps1"
$powershell_cmd -ExecutionPolicy Bypass -File "$script_home_directory/Invoke-BuildAndTest.ps1" 