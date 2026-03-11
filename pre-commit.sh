#!/usr/bin/env bash

set -eu

# ANSI color codes for output
G='\033[0;32m' # Green
N='\033[0m'    # No color

cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" # cd to the directory of the script

./clean.sh

./validator/scripts/build-test.sh
./validator/scripts/lint.sh

./examples/hello-world/scripts/build-test.sh
./examples/hello-world/scripts/lint.sh
./examples/quick-start/scripts/build-test.sh
./examples/quick-start/scripts/lint.sh

# benchmarks - Cangjie
./benchmarks/bench-cangjie/scripts/build-test.sh
./benchmarks/bench-cangjie/scripts/lint.sh
# benchmarks - Java
./benchmarks/bench-java/scripts/build-test.sh

./benchmarks/scripts/gen-report.sh

echo ""
echo -e "${G}[STATUS] Pre-commit checks succeeded${N}"
echo ""
