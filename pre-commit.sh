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

# Clean up temporary files before building and testing
echo "Cleaning up temporary files..."
"$script_home_directory/clean.sh"

validator_directory=$script_home_directory/validator
coverage_report_directory=$script_home_directory/reports/coverage

if [ ! -d "$coverage_report_directory" ]; then
    echo "Create directory for coverage report"
    mkdir -p "$coverage_report_directory"
fi

cd "$validator_directory"

cjpm build # --verbose
cjpm test # --verbose

# Bulid and test one more time with coverage enabled
cjpm build --coverage # --verbose
cjpm test --coverage # --verbose

cjcov --html-details --verbose --output="$coverage_report_directory"

if [ "$use_lint" = true ]; then
    cjpm build --lint # --verbose
fi

echo "Pre-commit checks passed successfully"
