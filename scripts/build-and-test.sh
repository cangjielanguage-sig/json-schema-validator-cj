#!/usr/bin/env bash
#
# Build and test the JSON Schema Validator (Cangjie) project.
#
# Usage:
#   ./scripts/build-and-test.sh                 # build + run validator tests
#   ./scripts/build-and-test.sh --skip-build    # run tests only (skip cjpm build)
#
# Environment:
#   CANGJIE_HOME (required unless CANGJIE_STDX_PATH is set) - Cangjie SDK root.

set -eu

# ANSI color codes for output
R='\033[0;31m' # Red
G='\033[0;32m' # Green
B='\033[0;34m' # Blue
N='\033[0m'    # No color

# --- Parse command line arguments ---------------------------------------------
skip_build=false
while [[ $# -gt 0 ]]; do
    case $1 in
        --skip-build)
            skip_build=true
            shift
            ;;
        *)
            echo "Unknown option: $1"
            echo "Usage: $0 [--skip-build]"
            exit 1
            ;;
    esac
done

# --- Locate the Cangjie SDK ----------------------------------------------------
if [ -z "${CANGJIE_STDX_PATH:-}" ]; then
    if [ -n "${CANGJIE_HOME:-}" ]; then
        export CANGJIE_STDX_PATH="$CANGJIE_HOME"
    else
        echo -e "${R}[ERROR] Neither CANGJIE_HOME nor CANGJIE_STDX_PATH is set.${N}"
        echo "Export CANGJIE_HOME (Cangjie SDK root) and retry."
        exit 1
    fi
fi

if [ ! -d "$CANGJIE_STDX_PATH/bin" ] && ! command -v cjpm >/dev/null 2>&1; then
    echo -e "${R}[ERROR] Cangjie SDK not found at $CANGJIE_STDX_PATH${N}"
    echo "Set CANGJIE_HOME or CANGJIE_STDX_PATH to your SDK root."
    exit 1
fi

# Source the SDK environment (sets PATH and LD_LIBRARY_PATH). cjpm may already
# be on PATH, but the runtime library path is still required.
# Predefine variables referenced by envsetup.sh to stay compatible with `set -u`.
export PATH="${PATH:-}"
export LD_LIBRARY_PATH="${LD_LIBRARY_PATH:-}"
if [ -f "$CANGJIE_STDX_PATH/envsetup.sh" ]; then
    # shellcheck disable=SC1091
    source "$CANGJIE_STDX_PATH/envsetup.sh"
fi
command -v cjpm >/dev/null 2>&1 || { echo -e "${R}[ERROR] cjpm not found after sourcing SDK env${N}"; exit 1; }

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

echo -e "${B}=== JSON Schema Validator build & test ===${N}"
echo "SDK:              $CANGJIE_STDX_PATH"
echo "cjc version:      $(cjc --version 2>&1 | head -1)"
echo "Project root:     $PROJECT_ROOT"
echo ""

# --- Build --------------------------------------------------------------------
if [ "$skip_build" = false ]; then
    echo -e "${B}--- Building validator ---${N}"
    (cd "$PROJECT_ROOT" && cjpm build)
    echo -e "${G}[OK] validator built${N}"
else
    echo -e "${B}--- Build skipped (--skip-build) ---${N}"
fi

# --- Run validator tests --------------------------------------------------------
# Stream full test execution output (per-case results, progress) to the console
# while keeping a copy in target/test-output.log for the pass/fail check.
#
# NOTE: cjc 1.2.0 has an ICE (SIGSEGV, Error Code 13) when compiling mock-based
# tests with -O2 (--test-only + --mock=on). The package-level compile-option is
# therefore temporarily replaced with a known-good value for the test phase;
# cjpm.toml is restored right after the run (also on failure via trap).
echo -e "${B}--- Running validator tests ---${N}"
TEST_LOG="$PROJECT_ROOT/target/test-output.log"
CJPM_TOML="$PROJECT_ROOT/cjpm.toml"
TOML_BACKUP="$(mktemp)"
cp "$CJPM_TOML" "$TOML_BACKUP"
restore_toml() { cp "$TOML_BACKUP" "$CJPM_TOML"; rm -f "$TOML_BACKUP"; }
trap restore_toml EXIT

sed -i -E 's|^(  compile-option = ")[^"]*(")|\1-Woff all --diagnostic-format=noColor\2|' "$CJPM_TOML"
(cd "$PROJECT_ROOT" && cjpm test --no-color) 2>&1 | tee "$TEST_LOG"

restore_toml
trap - EXIT

grep -E "^Summary:" "$TEST_LOG" -A2 | tail -3
if grep -q "cjpm test success" "$TEST_LOG"; then
    echo -e "${G}[OK] All tests passed${N}"
else
    echo -e "${R}[FAIL] Tests failed${N}"
    grep -B1 -A3 "FAILED \]" "$TEST_LOG" | head -20 || true
    exit 1
fi

echo -e "${G}=== DONE ===${N}"
