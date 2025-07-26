#!/usr/bin/env bash

set -eu

# ANSI color codes for output
R='\033[0;31m' # Red
G='\033[0;32m' # Green
N='\033[0m'    # No color

remove_directory() {
    local directory="$1"
    local description="$2"
    if [ -d "$directory" ]; then
        echo "Removing $description..."
        rm -rf "$directory"
        echo -e "${G}[OK]${N} $description removed"
    fi
}

create_directory() {
    local directory="$1"
    local description="$2"
    if [ ! -d "$directory" ]; then
        echo "Creating $description..."
        mkdir -p "$directory"
        echo -e "${G}[OK]${N} $description created"
    fi
}

script_home_directory=$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
cd "$script_home_directory"

coverage_report_directory=$script_home_directory/reports/coverage
remove_directory "reports/coverage" "coverage report directory"
create_directory "reports/coverage" "coverage report directory"

coverage_report_with_tests_directory=$script_home_directory/reports/coverage_with_tests
remove_directory "reports/coverage_with_tests" "coverage report (with tests) directory"
create_directory "reports/coverage_with_tests" "coverage report (with tests) directory"

project_name=json-schema-validator

echo "Building $project_name..."
cjpm build # --verbose
echo -e "${G}[OK]${N} $project_name build succeeded"

echo "Testing $project_name..."
cjpm test --no-color --show-all-output --no-progress # --verbose
echo -e "${G}[OK]${N} $project_name test succeeded"

echo "Building $project_name with coverage enabled..."
cjpm build --coverage # --verbose
echo -e "${G}[OK]${N} $project_name build with coverage succeeded"

echo "Testing $project_name with coverage enabled..."
cjpm test --coverage --no-color --no-progress # --verbose
echo -e "${G}[OK]${N} $project_name test with coverage succeeded"

echo "Generating $project_name coverage report..."
cjcov --html-details --branches --verbose --exclude=*_test.cj --output="$coverage_report_directory"
echo -e "${G}[OK]${N} $project_name coverage report generated"

echo "Generating $project_name coverage report (with tests)..."
cjcov --html-details --branches --verbose --output="$coverage_report_with_tests_directory"
echo -e "${G}[OK]${N} $project_name coverage report (with tests) generated"

echo ""
echo -e "${G}[STATUS]${N} $project_name build and tests succeeded"
echo ""
