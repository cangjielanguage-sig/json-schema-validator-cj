# Benchmarks Report Generator

This folder contains the Python tooling that produces `benchmarks/report/report.html` by combining Cangjie (`benchmarks/bench-cangjie`) and Java (`benchmarks/bench-java`) benchmark outputs.

## Report structure
- **Summary tables**: two tables at the top. “Common operations” covers all non-schema cases; “Schema validation” covers the schema-related cases. Cases without a Java counterpart keep the Java columns empty.
- **Category charts**: for each metric (Mean, P50, P95, P99, Relative spread) there are two grouped bar charts in sequence: first Schema validation, then Common operations.
- **Per-case sections**: for every case, the report shows KDE latency distribution (if raw samples exist) and raw batch duration with overhead (if batch samples exist).
- **CSV/JSON outputs**: `benchmarks/report/combined_results.csv` and `benchmarks/report/report.html` are generated together; Java raw data comes from `benchmarks/bench-java/build/reports/jmh/jmh.json`, Cangjie from `benchmarks/bench-cangjie/reports/benchmarks`.

## Adding a new benchmark to the report
1. **Implement the benchmark** in both codebases (Cangjie job + JMH job) with matching case names for fair comparison. One-sided cases are supported but will show blanks for the missing side.
2. **Include the case in `CASES`** in `benchmarks/scripts/gen-report.py` with a unique key and human-readable label. Order in `CASES` defines the display order.
3. **Update category lists** if needed:
   - Add the new key to `VALIDATOR_CASES` if it is schema-related.
   - Otherwise it will fall under “Common operations”.
4. **Regenerate outputs**: run `benchmarks/scripts/gen-report.sh` (or `python3 benchmarks/scripts/gen-report.py` inside the venv) after running `cjpm bench` and `gradlew jmh` so fresh reports exist.

Notes:
- Keys in `CASES` must match the benchmark names emitted in Cangjie (`case` column) and Java (`benchmark` suffix in `jmh.json`).
- Cases absent from `CASE_ORDER` are treated as unknown and raise an error; this keeps the report consistent.

## Data sources, parsing, and chart/table computation
- **Cangjie input**: CSV files in `benchmarks/bench-cangjie/reports/benchmarks` produced by `cjpm bench` (`--report-format=csv_raw`). The script aggregates per-case statistics (mean, p50/p95/p99, error bounds) and captures raw samples for KDE and batch/overhead plots when available.
- **Java input**: `benchmarks/bench-java/build/reports/jmh/jmh.json` from `gradlew jmh`. The JSON provides mean, error, percentiles, and raw samples per benchmark (`primaryMetric.rawData`), which are parsed into pandas dataframes.
- **Parsing & alignment**: Cangjie and Java datasets are merged on the `case` key. An outer join is used so one-sided cases appear with empty fields on the missing side. `CASE_ORDER` enforces display order; missing cases raise errors unless explicitly whitelisted.
- **Tables**:
  - Two summary tables: “Common operations” and “Schema validation”. Columns include Cangjie/Java stats and the C/J ratio; missing side remains blank.
  - `combined_results.csv` mirrors the summary data for external consumption.
- **Charts**:
  - For each metric (Mean, P50, P95, P99, Relative spread) charts are rendered per category: first “Schema validation”, then “Common operations”. Bars show Cangjie/Java with error bars and labels; missing values render as empty bars.
  - Per-case sections render KDE latency distributions (if raw samples exist) and raw batch duration/overhead (if batch data exists).
- **Rendering stack**: `pandas` for aggregation, `numpy` for numeric ops, `scipy.stats.gaussian_kde` for KDE smoothing, and `plotly` for all charts (bars, KDE, batch-duration plots); HTML is assembled inline via Python strings.
