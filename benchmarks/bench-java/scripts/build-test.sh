#!/usr/bin/env bash

set -eu
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" # cd to the directory of the script
source ./../../../scripts/bash-functions.sh # Load common clean functions

project_name="benchmarks-java"

./clean.sh
cd ..

# echo "$project_name - running benchmarks as 'gradlew run'..."
# run_command "./gradlew" "clean run"
# echo -e "${G}[OK] $project_name - benchmarks as 'gradlew run' succeeded${N}"

# echo "$project_name - running benchmarks as 'gradlew run'..."
# run_command "./gradlew" "clean run"

echo "$project_name - running benchmarks as 'gradlew jmh'..."
run_command "./gradlew" "clean jmh"
echo -e "${G}[OK] $project_name - benchmarks as 'gradlew jmh' succeeded${N}"

print_status "$project_name build and benchmarks succeeded"
