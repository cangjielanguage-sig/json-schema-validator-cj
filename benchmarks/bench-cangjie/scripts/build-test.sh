#!/usr/bin/env bash

export cjHeapSize=4gb

set -eu
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" # cd to the directory of the script
source ./../../../scripts/bash-functions.sh # Load common clean functions

project_name="benchmarks-cangjie"

./clean.sh
cd ..

echo "$project_name - formatting..."
run_command "cjfmt" "-d src"
echo -e "${G}[OK] $project_name - formatting succeeded${N}"

echo "$project_name - building..."
run_command "cjpm" "build -i"
echo -e "${G}[OK] $project_name - build succeeded${N}"

# echo "$project_name - running benchmarks as 'cjpm run'..."
# run_command "cjpm" "run"
# echo -e "${G}[OK] $project_name - benchmarks as 'cjpm run' succeeded${N}"

echo "$project_name - running benchmarks as 'cjpm bench'..."
report_path="$(pwd)/reports"
bench_filter="${BENCH_FILTER:-CjBenchmarkTest.schemaValidate*}"
bench_args="bench --no-color --report-format csv_raw --report-path ${report_path} --filter ${bench_filter}"
echo "$project_name - filter: ${bench_filter}"
run_command "cjpm" "${bench_args}"
echo -e "${G}[OK] $project_name - benchmarks as 'cjpm bench' succeeded${N}"

print_status "$project_name build and benchmarks succeeded"
