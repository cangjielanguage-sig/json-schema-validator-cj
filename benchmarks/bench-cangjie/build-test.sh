#!/usr/bin/env bash

set -eu

# ANSI color codes for output
R='\033[0;31m' # Red
G='\033[0;32m' # Green
N='\033[0m'    # No color

script_home_directory=$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
cd "$script_home_directory"

project_name=json-schema-validator-benchmarks

echo "Building $project_name hello-json-schema..."
cjpm build # --verbose
echo -e "${G}[OK]${N} $project_name build succeeded"

echo "Running benchmarks as $project_name executable..."
cjpm run # --verbose
echo -e "${G}[OK]${N} Benchmarks as $project_name executable succeeded"

echo "Testing $project_name..."
cjpm bench # --verbose
echo -e "${G}[OK]${N} $project_name test succeeded"

echo ""
echo -e "${G}[STATUS]${N} $project_name build and tests succeeded"
echo ""
