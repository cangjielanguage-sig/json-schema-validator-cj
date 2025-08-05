#!/usr/bin/env bash

set -eu

# ANSI color codes for output
G='\033[0;32m' # Green
N='\033[0m'    # No color

script_home_directory=$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
cd "$script_home_directory"

# validator
"$script_home_directory/validator/scripts/clean.sh"

# examples
"$script_home_directory/examples/hello-world/scripts/clean.sh"
"$script_home_directory/examples/quick-start/scripts/clean.sh"

# benchmarks
"$script_home_directory/benchmarks/bench-cangjie/scripts/clean.sh"
"$script_home_directory/benchmarks/bench-java/scripts/clean.sh"

echo ""
echo -e "${G}[STATUS] Cleanup succeeded${N}"
echo ""
