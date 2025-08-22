#!/usr/bin/env bash

set -eu
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" # cd to the directory of the script
source ./../../scripts/bash-functions.sh # Load common clean functions

project_name="validator"

./clean.sh
cd ..

echo "$project_name - formatting..."
run_command "cjfmt" "-d src"
echo -e "${G}[OK] $project_name - formatting succeeded${N}"

echo "$project_name - building..."
run_command "cjpm" "build"
echo -e "${G}[OK] $project_name - build succeeded${N}"

echo "$project_name - testing..."
run_command "cjpm" "test --no-color --show-all-output"
echo -e "${G}[OK] $project_name - tests succeeded${N}"

echo "$project_name - building with coverage..."
run_command "cjpm" "build --coverage"
echo -e "${G}[OK] $project_name - build with coverage succeeded${N}"

echo "$project_name - testing with coverage..."
run_command "cjpm" "test --coverage --no-color"
echo -e "${G}[OK] $project_name - tests with coverage succeeded${N}"

create_directory "reports" "$project_name reports"
create_directory "reports/coverage" "$project_name reports/coverage"

echo "$project_name generating coverage report..."
run_command "cjcov" "--html-details --branches --verbose --exclude=*_test.cj --output=reports/coverage"
echo -e "${G}[OK] $project_name coverage report generated${N}"

print_status "$project_name build and tests succeeded"
