#!/usr/bin/env bash

set -eu

# ANSI color codes for output
R='\033[0;31m' # Red
G='\033[0;32m' # Green
B='\033[0;34m' # Blue
N='\033[0m'    # No color

remove_file() {
    local file_path="$1"
    local description="$2"
    if [ -f "$file_path" ]; then
        echo "Removing $description..."
        rm "$file_path"
        echo -e "${G}[OK]${N} $description removed"
    fi
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --project-directory)
            project_directory="$2"
            shift 2
            ;;
        *)
            echo "Unknown option: $1"
            echo "Usage: $0 [--project-directory <directory>]"
            exit 1
            ;;
    esac
done

if [ -z "$project_directory" ]; then
    echo -e "${R}[FAIL]${N}: --project-directory is not set"
    exit 1
fi

script_home_directory=$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)

# "cjpm build --lint --verbose" command hangs with Cangjie 1.0.0 - https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/44
# Use cjlint workaround instead
cjlint_output_file="./cjlint.log"
cjlint_nocolor_output_file="./cjlint_nocolor.log"
cjlint_config_directory=$script_home_directory/cjlint # path to the directory with cjlint "config" directory

cd "$project_directory"
remove_file "$cjlint_output_file" "cjlint output"
remove_file "$cjlint_nocolor_output_file" "cjlint decolorized output"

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
cjlint -f ./src -c $cjlint_config_directory > $cjlint_output_file 2>&1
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

echo ""
echo -e "${G}[STATUS]${N} Lint succeeded"
echo ""
