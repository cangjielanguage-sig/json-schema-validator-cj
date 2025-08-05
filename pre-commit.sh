#!/usr/bin/env bash

set -eu

# ANSI color codes for output
G='\033[0;32m' # Green
N='\033[0m'    # No color

script_home_directory=$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
cd "$script_home_directory"

"$script_home_directory/clean.sh"

# validator
"$script_home_directory/validator/scripts/build-test.sh"
"$script_home_directory/validator/scripts/lint.sh"

# examples
"$script_home_directory/examples/hello-world/scripts/build-test.sh"
"$script_home_directory/examples/hello-world/scripts/lint.sh"
"$script_home_directory/examples/quick-start/scripts/build-test.sh"
"$script_home_directory/examples/quick-start/scripts/lint.sh"

# benchmarks
"$script_home_directory/benchmarks/bench-cangjie/scripts/build-test.sh"
"$script_home_directory/benchmarks/bench-cangjie/scripts/lint.sh"
# benchmarks - JAVA
"$script_home_directory/benchmarks/bench-java/scripts/build-test.sh"

echo ""
echo -e "${G}[STATUS] Pre-commit checks succeeded${N}"
echo ""
