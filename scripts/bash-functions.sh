#!/usr/bin/env bash

# Clean functions library
# Common functions for project cleanup scripts

# ANSI color codes for output
G='\033[0;32m' # Green
Y='\033[0;33m' # Yellow
R='\033[0;31m' # Red
B='\033[0;34m' # Blue
N='\033[0m'    # No color

# Function to run command with proper error handling
run_command() {
    local cmd="$1"
    local args="$2"
    echo -e "${Y}$cmd $args${N}"
    if ! $cmd $args; then
        echo -e "${R}[ERROR] Process failed with exit code: $?${N}"
        echo -e "${R}$cmd $args${N}"
        exit 1
    fi
}

# Function to remove directory if it exists
remove_directory() {
    local directory="$1"
    local description="$2"
    
    if [ -d "$directory" ]; then
        echo "Removing $description..."
        if rm -rf "$directory"; then
            echo -e "${G}[OK] $description removed${N}"
        else
            echo -e "${R}[ERROR] Failed to remove $directory${N}"
            exit 1
        fi
    fi
}

# Function to remove files by pattern
remove_files_by_pattern() {
    local pattern="$1"
    local description="$2"
    
    echo "Removing $description..."
    local files_found=0
    local files_removed=0
    
    # Find files matching pattern recursively (max depth 6)
    while IFS= read -r -d '' file; do
        files_found=$((files_found + 1))
        if rm -f "$file" 2>/dev/null; then
            files_removed=$((files_removed + 1))
        fi
    done < <(find . -maxdepth 6 -name "$pattern" -type f -print0 2>/dev/null)
    
    if [ $files_found -gt 0 ]; then
        echo -e "${G}[OK] $description removed ($files_removed files)${N}"
    else
        echo -e "${Y}[INFO] No $description found to remove${N}"
    fi
}

print_status() {
    echo ""
    echo -e "${G}[STATUS] $1${N}"
    echo ""
}

# Function to create directory if it doesn't exist
create_directory() {
    local directory="$1"
    local description="$2"
    
    if [ ! -d "$directory" ]; then
        echo "$description creating directory..."
        if mkdir -p "$directory"; then
            echo -e "${G}[OK] $description directory created${N}"
        else
            echo -e "${R}[ERROR] Failed to create $directory${N}"
            exit 1
        fi
    fi
}

# Function to run cjpm command with proper formatting
run_cjpm_command() {
    local project_name="$1"
    local command="$2"
    local action_name="$3"
    
    echo "$action_name $project_name..."
    run_command "cjpm" "$command"
    echo -e "${G}[OK] $project_name $action_name succeeded${N}"
}

# Function for standard build-test flow for simple projects
run_simple_build_test() {
    local project_name="$1"
    local project_directory="$2"
    
    cd "$project_directory"
    
    run_cjpm_command "$project_name" "clean" "Cleaning"
    
    echo "Formatting $project_name..."
    run_command "cjfmt" "-d src"
    echo -e "${G}[OK] $project_name formatting succeeded${N}"
    
    run_cjpm_command "$project_name" "build" "Building"
    run_cjpm_command "$project_name" "run" "Executing"
    
    print_status "$project_name build and tests succeeded"
}

# Function for build-test flow with tests
run_build_test_with_tests() {
    local project_name="$1"
    local project_directory="$2"
    
    cd "$project_directory"
    
    run_cjpm_command "$project_name" "clean" "Cleaning"
    
    echo "Formatting $project_name..."
    run_command "cjfmt" "-d src"
    echo -e "${G}[OK] $project_name formatting succeeded${N}"
    
    run_cjpm_command "$project_name" "build" "Building"
    run_cjpm_command "$project_name" "test --no-color --show-all-output" "Testing"
    run_cjpm_command "$project_name" "run" "Executing"
    
    print_status "$project_name build and tests succeeded"
}

clean_cangjie_project_directory() {
    # Usage: clean_cangjie_project_directory --directory PROJECT_DIRECTORY --name PROJECT_NAME
    local project_name=""
    local project_directory=""

    # Parse named parameters
    while [[ $# -gt 0 ]]; do
        case $1 in
            --name)
                project_name="$2"
                shift 2
                ;;
            --directory)
                project_directory="$2"
                shift 2
                ;;
            *)
                echo "Unknown parameter: $1"
                echo "Usage: clean_cangjie_project_directory --name PROJECT_NAME --directory PROJECT_DIRECTORY"
                return 1
                ;;
        esac
    done

    # Validate required parameters
    if [[ -z "$project_name" || -z "$project_directory" ]]; then
        echo "Error: both project name and directory must be specified"
        echo "Usage: clean_cangjie_project_directory --name PROJECT_NAME --directory PROJECT_DIRECTORY"
        return 1
    fi

    # Change to project directory
    cd "$project_directory"

    echo "Cleaning $project_name..."

    # Run cjpm clean if it's not a Java project
    if [[ "$project_name" != *"java"* ]]; then
        run_command "cjpm" "clean"
        echo -e "${G}[OK] $project_name clean succeeded${N}"
    fi

    # Remove standard directories
    remove_directory ".cache"             "$project_name cache directory"
    remove_directory "target"             "$project_name target directory"
    remove_directory "cov_output"         "$project_name coverage output directory"

    # Remove reports directories
    remove_directory "reports"            "$project_name reports directory"

    # Remove standard file patterns
    remove_files_by_pattern "*.lock"      "$project_name lock files"
    remove_files_by_pattern "*.gcno"      "$project_name gcno files"
    remove_files_by_pattern "*.gcda"      "$project_name gcda files"
    remove_files_by_pattern "*.log"       "$project_name log files"
    remove_files_by_pattern "*.macrocall" "$project_name macrocall files"

    print_status "$project_name cleanup succeeded"
}

lint_cangjie_project() {
    # Usage: lint_cangjie_project --directory PROJECT_DIRECTORY --name PROJECT_NAME
    local project_name=""
    local project_directory=""
    local script_home_directory=$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)

    # Parse named parameters
    while [[ $# -gt 0 ]]; do
        case $1 in
            --name)
                project_name="$2"
                shift 2
                ;;
            --directory)
                project_directory="$2"
                shift 2
                ;;
            *)
                echo "Unknown parameter: $1"
                echo "Usage: clean_cangjie_project_directory --name PROJECT_NAME --directory PROJECT_DIRECTORY"
                return 1
                ;;
        esac
    done

    # Validate required parameters
    if [[ -z "$project_name" || -z "$project_directory" ]]; then
        echo "Error: both project name and directory must be specified"
        echo "Usage: lint_cangjie_project --name PROJECT_NAME --directory PROJECT_DIRECTORY"
        return 1
    fi

    # "cjpm build --lint --verbose" command hangs with Cangjie 1.0.0 - https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/44
    # Use cjlint workaround instead
    cjlint_output_file="./cjlint.log"
    cjlint_nocolor_output_file="./cjlint_nocolor.log"
    cjlint_config_directory=$script_home_directory/cjlint # path to the directory with cjlint "config" directory

    cd "$project_directory"
    remove_files_by_pattern "*.log"       "$project_name log files"

    echo "$project_name - running cjlint..."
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
    echo -e "${G}[OK]${N} $project_name - cjlint succeeded"

    echo "$project_name - removing ANSI colors from cjlint output..."
    cat $cjlint_output_file | sed -r "s/\x1B\[[0-9;]*[mK]//g" > $cjlint_nocolor_output_file
    echo -e "${G}[OK]${N} $project_name - cjlint output decolorized"

    if cat $cjlint_nocolor_output_file | grep -q "error:"; then
        echo "cjlint errors:"
        echo "===================="
        cat $cjlint_nocolor_output_file | grep "error:"
        echo "===================="
        echo ""
        echo -e "${R}[FAIL] $project_name - cjlint errors detected${N}"
        echo ""
        exit 1
    fi

    print_status "$project_name lint succeeded"
}
