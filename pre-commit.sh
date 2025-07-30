#!/usr/bin/env bash

set -eu

# ANSI color codes for output
R='\033[0;31m' # Red
G='\033[0;32m' # Green
N='\033[0m'    # No color

script_home_directory=$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
cd "$script_home_directory"

"$script_home_directory/clean.sh"

# validator
"$script_home_directory/validator/scripts/build-test.sh"
"$script_home_directory/validator/scripts/lint.sh"

# examples\hello-json-schema
"$script_home_directory/examples/hello-json-schema/scripts/build-test.sh"
"$script_home_directory/examples/hello-json-schema/scripts/lint.sh"

# benchmarks\bench-cangjie
"$script_home_directory/benchmarks/bench-cangjie/scripts/build-test.sh"
"$script_home_directory/benchmarks/bench-cangjie/scripts/lint.sh"

# benchmarks\bench-java
"$script_home_directory/benchmarks/bench-java/scripts/build-test.sh"

echo ""
echo -e "${G}[STATUS]${N} Pre-commit checks succeeded"
echo ""
