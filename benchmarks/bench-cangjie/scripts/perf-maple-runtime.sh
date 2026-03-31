#!/usr/bin/env bash
# Usage:
#   ./perf-maple-runtime.sh Draft4
#   ./perf-maple-runtime.sh Draft6
#   ./perf-maple-runtime.sh Draft7
#   ./perf-maple-runtime.sh Draft201909
#   ./perf-maple-runtime.sh Draft202012
#
# Output: reports/MapleRuntime.schemaValidate<DRAFT>.calls.txt

DRAFT="${1:?Usage: $0 <Draft4|Draft6|Draft7|Draft201909|Draft202012>}"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BENCH_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
REPORTS_DIR="$BENCH_DIR/reports"
FILTER="CjBenchmarkTest.schemaValidate${DRAFT}"
REPORT="$REPORTS_DIR/MapleRuntime.schemaValidate${DRAFT}.calls.txt"

mkdir -p "$REPORTS_DIR"
cd "$BENCH_DIR"

cjHeapSize=4gb perf record -g -F 9999 -- \
  ./target/release/unittest_bin/jsonschemavalidatorbenchmarks \
  --bench --capture-output --filter="$FILTER"

perf report --stdio --no-children -g none --sort=symbol --percent-limit=0.1 2>&1 \
  | awk '/^# Samples:/{n++} n==2{exit} {print}' \
  | grep -E '^\s+[0-9]' \
  | sed 's/\s\{2,\}-\s\+-\s*$//; s/\s\+$//; s/^\s\+//' \
  | grep MapleRuntime \
  | tee "$REPORT"

perf report --stdio --no-children -g none --sort=symbol --percent-limit=0.1 2>&1 \
  | awk '/^# Samples:/{n++} n==2{exit} {print}' \
  | grep -E '^\s+[0-9]' \
  | sed 's/\s\{2,\}-\s\+-\s*$//; s/\s\+$//; s/^\s\+//' \
  | grep MapleRuntime \
  | awk '{sum += $1} END {printf "MapleRuntime total: %.2f%%\n", sum}' \
  | tee -a "$REPORT"

echo "=== Report saved to $REPORT ==="
