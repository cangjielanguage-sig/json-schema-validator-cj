#!/usr/bin/env bash

# Script to detect available PowerShell and return the command name
# Usage: powershell_cmd=$(scripts/detect-powershell.sh)
# Returns: "pwsh", "powershell", or exits with error if none found

set -eu

# ANSI color codes for output
R='\033[0;31m' # Red
N='\033[0m'    # No color

# PowerShell detection
if type pwsh >/dev/null 2>&1; then
    echo "pwsh"
elif type powershell >/dev/null 2>&1; then
    echo "powershell"
else
    echo ""
    echo -e "${R}ERROR: PowerShell not found. Please install PowerShell Core to use this script.${N}" >&2
    echo ""
    echo "Installation instructions:" >&2
    echo "  Debian/Ubuntu: sudo apt-get install powershell" >&2
    echo "  Or download from: https://github.com/PowerShell/PowerShell/releases" >&2
    echo ""
    exit 1
fi
