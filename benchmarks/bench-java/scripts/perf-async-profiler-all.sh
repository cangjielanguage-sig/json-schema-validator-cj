#!/usr/bin/env bash
# Runs perf-async-profiler.sh for all drafts sequentially.

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

for draft in Draft4 Draft6 Draft7 Draft201909 Draft202012; do
  echo ""
  echo "====================================="
  echo "  $draft"
  echo "====================================="
  "$SCRIPT_DIR/perf-async-profiler.sh" "$draft"
done

echo ""
REPORTS="$SCRIPT_DIR/../reports"
echo "===== All reports ====="
for draft in Draft4 Draft6 Draft7 Draft201909 Draft202012; do
  echo "--- $draft ---"
  cat "$REPORTS/AsyncProfiler.schemaValidate${draft}.calls.txt"
  echo ""
done
