#!/usr/bin/env bash

# ANSI color codes for output
G='\033[1;32m' # Green
Y='\033[1;33m' # Yellow
R='\033[1;31m' # Red
B='\033[1;34m' # Blue
N='\033[0m'    # No color

run_command() {
    local project_name="$1"
    local cmd="$2"
    local args="${3:-}"
    if [ -z "$cmd" ]; then # exit if cmd parameter is empty
        echo -e "${R}[ERROR] $project_name: command parameter is empty${N}"
        exit 1
    fi
    echo -e "$project_name: ${B}$cmd $args${N}"
    if ! $cmd $args; then
        exit_code=$?
        echo -e "${R}[ERROR] $project_name: \"$cmd\" failed with exit code $exit_code. Full command: \"$cmd $args\"${N}"
        exit 1
    fi
    echo -e "${G}[OK] $project_name: \"$cmd\" succeeded${N}"
}

create_directory() { # if it doesn't exist
    local project_name="$1"
    local directory="$2"
    if [ -z "$directory" ]; then # exit if directory parameter is empty
        echo -e "${R}[ERROR] $project_name: directory parameter is empty${N}"
        exit 1
    fi
    if [ ! -d "$directory" ]; then
        echo "$project_name: creating directory $directory..."
        if mkdir -p "$directory"; then
            echo -e "${G}[OK] $project_name: directory $directory created${N}"
        else
            echo -e "${R}[ERROR] $project_name: failed to create directory $directory${N}"
            exit 1
        fi
    fi
}

remove_directory() { # if it exists
    local project_name="$1"
    local directory="$2"
    if [ -z "$directory" ]; then # exit if directory parameter is empty
        echo -e "${R}[ERROR] $project_name: directory parameter is empty${N}"
        exit 1
    fi
    if [ -d "$directory" ]; then
        echo "$project_name: removing directory $directory..."
        if rm -rf "$directory"; then
            echo -e "${G}[OK] $project_name: directory $directory removed${N}"
        else
            echo -e "${R}[ERROR] $project_name: failed to remove directory $directory${N}"
            exit 1
        fi
    fi
}

remove_files_by_pattern() {
    local project_name="$1"
    local pattern="$2"
    if [ -z "$pattern" ]; then # exit if pattern parameter is empty
        echo -e "${R}[ERROR] $project_name: pattern parameter is empty${N}"
        exit 1
    fi
    echo "$project_name: removing $pattern files..."
    find . -maxdepth 6 -name "$pattern" -type f -delete # 2>/dev/null
    echo -e "${G}[OK] $project_name: $pattern files removed${N}"
}

remove_file() { # if it exists
    local project_name="$1"
    local file="$2"
    if [ -z "$file" ]; then # exit if file parameter is empty
        echo -e "${R}[ERROR] $project_name: file parameter is empty${N}"
        exit 1
    fi
    if [ -f "$file" ]; then
        echo "$project_name: removing file $file..."
        if rm "$file"; then
            echo -e "${G}[OK] $project_name: $file removed${N}"
        else
            echo -e "${R}[ERROR] $project_name: failed to remove $file${N}"
            exit 1
        fi
    fi
}

print_status() {
    echo ""
    echo -e "${G}[STATUS] $1${N}"
    echo ""
}
