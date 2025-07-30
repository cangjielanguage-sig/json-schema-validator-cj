#!/usr/bin/env bash

set -eu

# ANSI color codes for output
R='\033[0;31m' # Red
G='\033[0;32m' # Green
N='\033[0m'    # No color

script_home_directory=$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
cd "$script_home_directory"

# Check if PowerShell is available
if type pwsh >/dev/null 2>&1; then
    # Use pwsh (PowerShell Core) if available
    pwsh -ExecutionPolicy Bypass -File "$script_home_directory/Invoke-BuildAndTest.ps1"
elif type powershell >/dev/null 2>&1; then
    # Use powershell if available
    powershell -ExecutionPolicy Bypass -File "$script_home_directory/Invoke-BuildAndTest.ps1"
else
    echo ""
    echo -e "${R}ERROR: PowerShell not found. Please install PowerShell Core to use this script.${N}"
    echo ""
    echo "Installation instructions:"
    echo "  Debian/Ubuntu: sudo apt-get install powershell"
    echo "  Or download from: https://github.com/PowerShell/PowerShell/releases"
    echo ""
    exit 1
fi 