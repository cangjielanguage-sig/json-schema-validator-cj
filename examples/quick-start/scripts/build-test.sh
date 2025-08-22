#!/usr/bin/env bash

set -eu
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" # cd to the directory of the script
source ./../../../scripts/bash-functions.sh # Load common clean functions

project_name="quick-start"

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

echo "$project_name - running..."
run_command "cjpm" "run"
echo -e "${G}[OK] $project_name - run succeeded${N}"

print_status "$project_name build and tests succeeded"
