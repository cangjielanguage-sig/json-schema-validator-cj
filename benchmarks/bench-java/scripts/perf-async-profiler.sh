#!/usr/bin/env bash
# Usage:
#   ./perf-async-profiler.sh Draft4
#   ./perf-async-profiler.sh Draft6
#   ./perf-async-profiler.sh Draft7
#   ./perf-async-profiler.sh Draft201909
#   ./perf-async-profiler.sh Draft202012
#
# Output: reports/AsyncProfiler.schemaValidate<DRAFT>.calls.txt
#
# Optional env: PATH_TO_LIBASYNCPROFILER — full path to libasyncProfiler (.so on Linux, .dylib on macOS)
# Examples:
#   export PATH_TO_LIBASYNCPROFILER=/opt/async-profiler/async-profiler-4.3-linux-x64/lib/libasyncProfiler.so
#   export PATH_TO_LIBASYNCPROFILER=/opt/async-profiler/async-profiler-4.3-macos/lib/libasyncProfiler.dylib

DRAFT="${1:?Usage: $0 <Draft4|Draft6|Draft7|Draft201909|Draft202012>}"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BENCH_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
REPORTS_DIR="$BENCH_DIR/reports"
case "$(uname -s)" in
  Darwin)
    DEFAULT_ASYNC_LIB="/opt/async-profiler/async-profiler-4.3-macos/lib/libasyncProfiler.dylib"
    ;;
  *)
    DEFAULT_ASYNC_LIB="/opt/async-profiler/async-profiler-4.3-linux-x64/lib/libasyncProfiler.so"
    ;;
esac
ASYNC_LIB="${PATH_TO_LIBASYNCPROFILER:-$DEFAULT_ASYNC_LIB}"
FILTER="JmhBenchmark.schemaValidate${DRAFT}"
PROF_DIR="$REPORTS_DIR/async-profiler-${DRAFT}"
REPORT="$REPORTS_DIR/AsyncProfiler.schemaValidate${DRAFT}.calls.txt"

if [[ ! -f "$ASYNC_LIB" ]]; then
    echo "ERROR: async-profiler not found at $ASYNC_LIB"
    echo "Set PATH_TO_LIBASYNCPROFILER to libasyncProfiler.so / libasyncProfiler.dylib or install under default path."
    exit 1
fi

mkdir -p "$REPORTS_DIR"
cd "$BENCH_DIR"

echo "=== Building project ==="
./gradlew compileJava --quiet

echo "=== Getting classpath ==="
CLASSPATH=$(./gradlew -q printClasspath)

echo "=== Running JMH with async-profiler: $FILTER ==="
# -f  1 - forks
# -wi 1 - Warmup Iterations
# -w  3 - Warmup Time
# -i  1 - Measurement Iterations
# -r  8 - Measurement Time

java -Xms4g -Xmx4g -XX:+UseG1GC \
    -cp "$CLASSPATH" \
    org.openjdk.jmh.Main \
    "$FILTER" \
    -prof "async:libPath=${ASYNC_LIB};output=text;dir=${PROF_DIR};interval=100000" \
    -f 1 -wi 1 -w 3 -i 1 -r 8 \
    2>&1

SUMMARY_FILE=$(find "$PROF_DIR" -type f -name "summary-cpu.txt" 2>/dev/null | head -1)
if [[ -z "$SUMMARY_FILE" ]]; then
    echo "ERROR: summary-cpu.txt not found in $PROF_DIR"
    exit 1
fi

# Example output:
#          ns  percent  samples  top
#  ----------  -------  -------  ---
#  2643757654   33.45%    26408  com.networknt.schema.PropertiesValidator.hasUnevaluatedPropertiesValidator
#   860750788   10.89%     8605  com.networknt.schema.JsonSchema.validate
#   858428143   10.86%     8584  itable stub
#     7387831    0.09%       74  G1ParScanThreadState::steal_and_trim_queue
# ...

grep -E '^\s+[0-9]+\s+[0-9]+\.[0-9]+%\s+[0-9]+\s+.*([vi]table stub|G1.*)' "$SUMMARY_FILE" \
  | tee "$REPORT" \
  | awk '
      {
        pct = $2
        gsub(/%/, "", pct)
        sum += pct + 0
      }
      END {
        print ""
        printf "Total: %.2f%%\n", sum
      }
    ' \
  | tee -a "$REPORT"

echo "=== Report saved to $REPORT ==="
