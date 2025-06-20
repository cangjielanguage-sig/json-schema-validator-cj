#!/usr/bin/env bash

set -eu

script_home_directory=$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)

cd $script_home_directory

echo "cjpm build"
cjpm build

echo "cjpm test"
cjpm test

echo "cjpm build --coverage"
cjpm build --coverage

echo "cjpm test --coverage"
cjpm test --coverage

echo "cjcov ..."
cjcov --html-details --verbose --output=./cov_output

echo "cjlint"
cjlint_output=$(cjlint -f ./src 2>&1)
echo "$cjlint_output"

if echo "$cjlint_output" | grep -q "error"; then
    echo "cjlint detected errors"
    exit 1
fi

echo ""
echo "Pre-commit checks passed successfully"
