#!/usr/bin/env bash

set -eu

script_home_directory=$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
cd "$script_home_directory"

"$script_home_directory/../../scripts/lint.sh" --project-directory "$script_home_directory"
