#!/usr/bin/env bash

set -eu
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" # cd to the directory of the script
source ./../../../scripts/bash-functions.sh # Load common clean functions

cd ..

project_name="benchmarks-java"

echo "Cleaning $project_name..."
run_command "./gradlew" "clean"
echo -e "${G}[OK] $project_name clean succeeded${N}"

# Remove Java standard directories
remove_directory "build"   "$project_name build directory"
remove_directory ".gradle" "$project_name Gradle cache directory"
remove_directory "reports" "$project_name reports directory"
remove_directory "bin"     "$project_name bin directory"

# Remove common temp files
remove_files_by_pattern "*.log" "$project_name log files"

print_status "$project_name cleanup succeeded"
