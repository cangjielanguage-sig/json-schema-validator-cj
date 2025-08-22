#!/usr/bin/env bash

set -eu

# ANSI color codes for output
G='\033[0;32m' # Green
N='\033[0m'    # No color

cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" # cd to the directory of the script

./validator/scripts/clean.sh

./benchmarks/bench-cangjie/scripts/clean.sh
./benchmarks/bench-java/scripts/clean.sh

./examples/hello-world/scripts/clean.sh
./examples/quick-start/scripts/clean.sh

echo ""
echo -e "${G}[STATUS] Cleanup succeeded${N}"
echo ""
