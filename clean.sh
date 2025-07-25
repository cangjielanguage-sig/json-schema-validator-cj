#!/usr/bin/env bash

set -eu

# ANSI color codes for output
R='\033[0;31m' # Red
G='\033[0;32m' # Green
N='\033[0m'    # No color

script_home_directory=$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
cd "$script_home_directory"

remove_directory() {
    local directory="$1"
    local description="$2"
    if [ -d "$directory" ]; then
        echo "Removing $description..."
        rm -rf "$directory"
        echo -e "${G}[OK]${N} $description removed"
    fi
}

remove_files_by_pattern() {
    local pattern="$1"
    local description="$2"
    echo "Removing $description..."
    find . -maxdepth 6 -name "$pattern" -delete
    echo -e "${G}[OK]${N} $description removed"
}

cd "$script_home_directory"

remove_directory "validator/.cache"              "validator cache directory"
remove_directory "validator/target"              "validator target directory"
remove_directory "validator/cov_output"          "validator coverage output directory"
remove_directory "validator/reports"             "reports directory"
remove_directory "validator/reports_with_tests"  "reports (with tests) directory"

remove_directory "benchmarks/bench-cangjie/.cache" "Cangjie benchmark cache directory"
remove_directory "benchmarks/bench-cangjie/target" "Cangjie benchmark target directory"

remove_directory "benchmarks/bench-java/build" "Java benchmark build directory"
remove_directory "benchmarks/bench-java/.gradle" "Java benchmark Gradle cache directory"

remove_directory "examples/hello-json-schema/.cache" "hello-json-schema cache directory"
remove_directory "examples/hello-json-schema/target" "hello-json-schema target directory"

remove_files_by_pattern "*.lock"      "lock files"
remove_files_by_pattern "*.gcno"      "gcno files"
remove_files_by_pattern "*.gcda"      "gcda files"
remove_files_by_pattern "*.macrocall" "macrocall files"
remove_files_by_pattern "*.log"       "log files"

echo ""
echo -e "${G}[STATUS]${N} Cleanup succeeded"
echo ""
