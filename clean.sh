#!/usr/bin/env bash

set -eux

script_home_directory=$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
cd "$script_home_directory"

directory_to_remove=$script_home_directory/reports/coverage
if [ -d "$directory_to_remove" ]; then
    rm -rf "$directory_to_remove"
fi

directory_to_remove=$script_home_directory/reports
if [ -d "$directory_to_remove" ]; then
    rm -rf "$directory_to_remove"
fi

directory_to_remove=$script_home_directory/validator/.cache
if [ -d "$directory_to_remove" ]; then
    rm -rf "$directory_to_remove"
fi

directory_to_remove=$script_home_directory/validator/target
if [ -d "$directory_to_remove" ]; then
    rm -rf "$directory_to_remove"
fi

directory_to_remove=$script_home_directory/validator/cov_output
if [ -d "$directory_to_remove" ]; then
    rm -rf "$directory_to_remove"
fi

cd "$script_home_directory"
find . -maxdepth 3 -name "*.gcno" -delete
find . -maxdepth 3 -name "*.gcda" -delete
find . -maxdepth 3 -name "*.macrocall" -delete
