#!/usr/bin/env bash

set -eux

script_home_directory=$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
cd "$script_home_directory"

directory_to_remove=$script_home_directory/.cache
if [ -d "$directory_to_remove" ]; then
    rm -rf "$directory_to_remove"
fi

directory_to_remove=$script_home_directory/target
if [ -d "$directory_to_remove" ]; then
    rm -rf "$directory_to_remove"
fi

directory_to_remove=$script_home_directory/cov_output
if [ -d "$directory_to_remove" ]; then
    rm -rf "$directory_to_remove"
fi

find . -maxdepth 6 -name "cjpm.lock" -delete
find . -maxdepth 6 -name "*.cfg" -delete
find . -maxdepth 6 -name "*.gcno" -delete
find . -maxdepth 6 -name "*.gcda" -delete
find . -maxdepth 6 -name "*.macrocall" -delete
