#!/usr/bin/env bash

set -eux

script_home_directory=$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)

# Parse command line arguments
use_lint=false
while [[ $# -gt 0 ]]; do
    case $1 in
        --lint)
            use_lint=true
            shift
            ;;
        *)
            echo "Unknown option: $1"
            echo "Usage: $0 [--lint]"
            exit 1
            ;;
    esac
done

validator_directory=$script_home_directory/validator
coverage_report_directory=$script_home_directory/reports/coverage
if [ ! -d "$coverage_report_directory" ]; then
    echo "Create directory for coverage report"
    mkdir -p "$coverage_report_directory"
fi


cd "$validator_directory"

# Build with or without lint based on the --lint parameter
if [ "$use_lint" = true ]; then
    cjpm build --lint --verbose
    cjpm test --verbose
    # Bulid and test one more time with coverage enabled
    cjpm build --lint --coverage
else
    cjpm build --verbose
    cjpm test --verbose
    # Bulid and test one more time with coverage enabled
    cjpm build --coverage
fi

echo "Pre-commit checks passed successfully"
