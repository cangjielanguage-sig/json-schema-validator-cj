#!/usr/bin/env bash

set -eu

script_home_directory=$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
validator_directory=$script_home_directory/validator
coverage_report_directory=$script_home_directory/reports/coverage

cd "$validator_directory"

echo "cjpm build"
cjpm build

echo "cjpm test"
cjpm test

echo "cjpm build --coverage"
cjpm build --coverage

echo "cjpm test --coverage"
cjpm test --coverage

if [ ! -d "$coverage_report_directory" ]; then
    echo "Create directory for coverage report"
    mkdir -p "$coverage_report_directory"
fi

echo "cjcov ..."
cjcov --html-details --verbose --output="$coverage_report_directory"

echo "cjlint"
cjlint_output=$(cjlint -f "$validator_directory" 2>&1)
echo "$cjlint_output"

if echo "$cjlint_output" | grep -q "error"; then
    echo "cjlint detected errors"
    exit 1
fi

echo ""
echo "Pre-commit checks passed successfully"
