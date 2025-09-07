#!/usr/bin/env bash

set -eu
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
WORK_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/../../" && pwd)
source "$REPO_ROOT/scripts/cangjie/cangjie-bash-functions.sh" # Load common functions

pushd "$WORK_DIR" >/dev/null

project_name="[validator]"

# Clean, lint, format, build, test
run_cjclean "$project_name" "."
run_command "$project_name" "cjfmt" "-d src"
run_cjlint  "$project_name" "." # --ignore-warnings
run_command "$project_name" "cjpm"  "build"
run_command "$project_name" "cjpm"  "test --no-color --show-all-output"

# Coverage report
create_directory "$project_name" "reports/coverage"
run_command "$project_name" "cjpm"  "build --coverage"
run_command "$project_name" "cjpm"  "test --coverage --no-color"
run_command "$project_name" "cjcov" "--html-details --branches --verbose --exclude=*_test.cj --output=reports/coverage"
echo ""
echo -e "$project_name: coverage report: ${B}reports/coverage/index.html${N}"

print_status "$project_name build and tests succeeded"

popd >/dev/null
