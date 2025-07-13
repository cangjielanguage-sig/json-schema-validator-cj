#!/usr/bin/env bash

set -eu

script_home_directory=$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
cd "$script_home_directory"

# ANSI color codes for output
R='\033[0;31m' # Red
G='\033[0;32m' # Green
N='\033[0m'    # No color

directory_to_remove=$script_home_directory/reports/coverage
if [ -d "$directory_to_remove" ]; then
    echo "Removing coverage report directory..."
    rm -rf "$directory_to_remove"
    echo -e "${G}[OK]${N} Coverage report directory removed"
fi

directory_to_remove=$script_home_directory/reports
if [ -d "$directory_to_remove" ]; then
    echo "Removing reports directory..."
    rm -rf "$directory_to_remove"
    echo -e "${G}[OK]${N} Reports directory removed"
fi

directory_to_remove=$script_home_directory/validator/.cache
if [ -d "$directory_to_remove" ]; then
    echo "Removing cache directory..."
    rm -rf "$directory_to_remove"
    echo -e "${G}[OK]${N} Cache directory removed"
fi

directory_to_remove=$script_home_directory/validator/target
if [ -d "$directory_to_remove" ]; then
    echo "Removing target directory..."
    rm -rf "$directory_to_remove"
    echo -e "${G}[OK]${N} Target directory removed"
    # mkdir "$script_home_directory/validator/target"
    # ln -s "$script_home_directory/validator/target/mock/debug" "$script_home_directory/validator/target/debug"
fi

directory_to_remove=$script_home_directory/validator/cov_output
if [ -d "$directory_to_remove" ]; then
    echo "Removing coverage output directory..."
    rm -rf "$directory_to_remove"
    echo -e "${G}[OK]${N} Coverage output directory removed"
fi

cd "$script_home_directory"

echo "Removing *.lock files..."
find . -maxdepth 6 -name "*.lock" -delete
echo -e "${G}[OK]${N} lock files removed"

echo "Removing *.gcno files..."
find . -maxdepth 6 -name "*.gcno" -delete
echo -e "${G}[OK]${N} gcno files removed"

echo "Removing *.gcda files..."
find . -maxdepth 6 -name "*.gcda" -delete
echo -e "${G}[OK]${N} gcda files removed"

echo "Removing *.macrocall files..."
find . -maxdepth 6 -name "*.macrocall" -delete
echo -e "${G}[OK]${N} macrocall files removed"

echo -e "${G}[STATUS]${N} Cleanup succeeded"
