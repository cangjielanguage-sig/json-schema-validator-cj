#!/usr/bin/env bash

set -eu

# ANSI color codes for output
R='\033[0;31m' # Red
G='\033[0;32m' # Green
N='\033[0m'    # No color

script_home_directory=$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
cd "$script_home_directory"

"$script_home_directory/clean.sh"

"$script_home_directory/validator/build-test.sh"
"$script_home_directory/validator/lint.sh"

"$script_home_directory/benchmarks/bench-cangjie/build-test.sh"
"$script_home_directory/benchmarks/bench-cangjie/lint.sh"

"$script_home_directory/benchmarks/bench-java/run-java-perf-tests.sh"

"$script_home_directory/examples/hello-json-schema/build-test.sh"
"$script_home_directory/examples/hello-json-schema/lint.sh"

echo ""
echo -e "${G}[STATUS]${N} Pre-commit checks succeeded"
echo ""
