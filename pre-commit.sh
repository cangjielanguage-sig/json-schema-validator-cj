#!/usr/bin/env bash

set -eu

script_home_directory=$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)

# Parse command line arguments
use_lint=true
while [[ $# -gt 0 ]]; do
    case $1 in
        --skip-lint)
            use_lint=false
            shift
            ;;
        *)
            echo "Unknown option: $1"
            echo "Usage: $0 [--skip-lint]"
            exit 1
            ;;
    esac
done

# ANSI color codes for output
# ANSI color codes for output
R='\033[0;31m' # Red
G='\033[0;32m' # Green
B='\033[0;34m' # Blue
N='\033[0m'    # No color

# Clean up directories and files before building and testing
echo "Cleaning up directories and files before building and testing..."
"$script_home_directory/clean.sh"

validator_directory=$script_home_directory/validator
coverage_report_directory=$script_home_directory/reports/coverage

if [ ! -d "$coverage_report_directory" ]; then
    echo "Creating directory for coverage report..."
    mkdir -p "$coverage_report_directory"
    echo -e "${G}[OK]${N} Coverage report directory created"
fi

cd "$validator_directory"

echo "Building..."
cjpm build # --verbose
echo -e "${G}[OK]${N} Build succeeded"

echo "Testing..."
cjpm test # --verbose
echo -e "${G}[OK]${N} Test succeeded"

echo "Building with coverage enabled..."
cjpm build --coverage # --verbose
echo -e "${G}[OK]${N} Build with coverage succeeded"

echo "Testing with coverage enabled..."
cjpm test --coverage # --verbose
echo -e "${G}[OK]${N} Test with coverage succeeded"

echo "Generating coverage report..."
cjcov --html-details --verbose --output="$coverage_report_directory"
echo -e "${G}[OK]${N} Coverage report generated"

if [ "$use_lint" = true ]; then
    # "cjpm build --lint --verbose" command hangs with Cangjie 1.0.0 - https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/44
    # Use cjlint workaround instead
    cjlint_output_file="./cjlint.log"
    cjlint_nocolor_output_file="./cjlint_nocolor.log"

    file_to_remove=$cjlint_output_file
    if [ -f $file_to_remove ]; then
        echo "Removing cjlint output..."
        rm $file_to_remove
        echo -e "${G}[OK]${N} cjlint output removed"
    fi

    file_to_remove=$cjlint_nocolor_output_file
    if [ -f $file_to_remove ]; then
        echo "Removing cjlint decolorized output..."
        rm $file_to_remove
        echo -e "${G}[OK]${N} cjlint decolorized output removed"
    fi

    echo "Running cjlint..."
    echo ""
    echo "Following cjlint rules are removed from cjlint config file: validator/config/cjlint_rule_list.json"
    echo -e "${B}[G.OTH.02]${N} error: G.OTH.02: 127:0:0:1, is sensitive information is hard-coded in the program"
    echo -e "${B}[G.OTH.03]${N} error: G.OTH.03: https://qwerty.tld is public url, hard-coded in the program"
    echo -e "${B}[G.FUN.02]${N} error: G.FUN.02: Parameter 'qwerty' is unused parameter"
    echo -e "${B}[G.ITF.04]${N} warning: G.ITF.04: The type of parameter 'qwerty' is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter."
    echo -e "${B}[G.EXP.03]${N} error: G.EXP.03: Right operand 'qwerty' include side effect"
    echo -e "${B}[G.CHK.04]${N} error: G.CHK.04: Regular expression: '...' is susceptible to ReDos attacks, any regular expression containing a grouping expression with repetition that is itself repeated is going to be vulnerable."
    echo "To enable the rule, please append the id of the rule to the config file: validator/config/cjlint_rule_list.json"
    echo ""

    # -f - source directory to analyze
    # -c - path to the directory with cjlint "config" directory 
    cjlint -f ./src -c . > $cjlint_output_file 2>&1
    echo -e "${G}[OK]${N} cjlint succeeded"

    echo "Removing ANSI colors from cjlint output..."
    cat $cjlint_output_file | sed -r "s/\x1B\[[0-9;]*[mK]//g" > $cjlint_nocolor_output_file
    echo -e "${G}[OK]${N} cjlint output decolorized"

    if cat $cjlint_nocolor_output_file | grep -q "error:"; then
        echo "cjlint errors:"
        echo "===================="
        cat $cjlint_nocolor_output_file | grep "error:"
        echo "===================="
        echo ""
        echo -e "${R}[FAIL]${N}: cjlint errors detected"
        echo ""
        exit 1
    fi
fi

echo ""
echo -e "${G}[STATUS]${N} Pre-commit checks succeeded"
echo ""
