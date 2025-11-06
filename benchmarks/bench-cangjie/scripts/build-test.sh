#!/usr/bin/env bash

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
run_command "cjpm" "build -g"
#run_command "cjpm" "build"
echo -e "${G}[OK] $project_name - build succeeded${N}"

echo "$project_name - running benchmarks as 'cjpm run'..."
export LD_LIBRARY_PATH="$LD_LIBRARY_PATH:target/debug/jsonschemavalidator"
run_command "samply" "record -r 5000 ./target/debug/bin/main"
#./target/debug/bin/main
#cjprof record -o sample.data ./target/release/bin/main
#cjprof report -F -i ./sample.data -o flame.svg
#export LD_LIBRARY_PATH="$LD_LIBRARY_PATH:target/release/jsonschemavalidator"
#./target/release/bin/main
echo -e "${G}[OK] $project_name - benchmarks as 'cjpm run' succeeded${N}"

#echo "$project_name - running benchmarks as 'cjpm bench'..."
#run_command "cjpm" "bench --jobs 16 --no-color"
#echo -e "${G}[OK] $project_name - benchmarks as 'cjpm bench' succeeded${N}"

print_status "$project_name build and bencmarks succeeded"
