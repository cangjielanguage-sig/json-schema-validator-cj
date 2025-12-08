#!/usr/bin/env python3

import sys
import json
from html import escape
from pathlib import Path
from typing import Optional
import numpy as np
import pandas as pd
import plotly.graph_objects as go
from plotly.offline import plot as plot_offline
from plotly.subplots import make_subplots
from scipy.stats import gaussian_kde
import random
from datetime import datetime, timezone


ROOT = Path(__file__).resolve().parents[2]
CJ_DIR = ROOT / "benchmarks" / "bench-cangjie" / "reports" / "benchmarks"
JMH_JSON = ROOT / "benchmarks" / "bench-java" / "build" / "reports" / "jmh" / "jmh.json"
OUT_DIR = ROOT / "benchmarks" / "report"

CJ_BOOTSTRAP_ROUNDS = 2000  # bootstrap rounds (matches Cangjie bench_executor.cj:186)

CJ_COLOR = "#4275E6"
JAVA_COLOR = "#ED8B00"
RATIO_COLOR = "#7F1D1D"
THEME_TEMPLATE = "simple_white"
FONT_FAMILY = "Inter, Arial, sans-serif"
FIG_HEIGHT = 360
FIG_WIDTH = 720
FIG_WIDTH_WIDE = 1100

CASES = [
    ("allocateArrayString", "Allocate Array of String"),
    ("allocateArrayInt", "Allocate Array of Int64"),
    ("allocateArrayFloat", "Allocate Array of Float64"),
    ("allocateArrayListString", "Allocate ArrayList of String"),
    ("allocateArrayListInt", "Allocate ArrayList of Int64"),
    ("allocateArrayListFloat", "Allocate ArrayList of Float64"),
    ("arrayRandomAccess", "Array random access"),
    ("arrayListRandomAccess", "ArrayList random access"),
    ("accessMapByIntKey", "Access map (int keys)"),
    ("accessMapByStringKey", "Access map (string keys)"),
    ("iterateMapEntries", "Iterate map entries"),
    ("stringOperations", "String operations"),
    ("stringEquals", "String equals"),
    ("stringEqualsManyDuplicates", "String equals many duplicates"),
    ("stringEqualsLong", "Long String (> 32 symbols) equals"),
    ("stringEqualsManyDuplicatesLong", "Long String (> 32 symbols) equals many duplicates"),
    ("stringConcatenation", "String concatenation"),
    ("stringConcatenationPlus", "String concatenation (interpolation)"),
    ("stringReplace", "String replace operations"),
    ("domainValidation", "Domain validation"),
    ("inetAddressValidation", "Inet address validation"),
    ("parseJsonFromFile", "Parse JSON (file)"),
    ("parseJsonFromString", "Parse JSON (string)"),
    ("regexPatternMatching", "Regex pattern matching"),
    ("enumValidation", "Enum validation"),
    ("schemaValidateDraft4", "Schema validation (draft-04)"),
    ("schemaValidateDraft6", "Schema validation (draft-06)"),
    ("schemaValidateDraft7", "Schema validation (draft-07)"),
    ("schemaValidateDraft201909", "Schema validation (2019-09)"),
    ("schemaValidateDraft202012", "Schema validation (2020-12)"),
    ("schemaValidateInvalidDraft4", "Schema validation with errors (draft-04)"),
    ("schemaValidateInvalidDraft6", "Schema validation with errors (draft-04)"),
    ("schemaValidateInvalidDraft7", "Schema validation with errors (draft-04)"),
    ("schemaValidateInvalidDraft201909", "Schema validation with errors (2020-12)"),
    ("schemaValidateInvalidDraft202012", "Schema validation with errors (2020-12)"),
]

CASE_LABELS = {key: label for key, label in CASES}
CASE_ORDER = [key for key, _ in CASES]
VALIDATOR_CASES = [
    "domainValidation",
    "inetAddressValidation",
    "enumValidation",
    "schemaValidateDraft4",
    "schemaValidateDraft6",
    "schemaValidateDraft7",
    "schemaValidateDraft201909",
    "schemaValidateDraft202012",
    "schemaValidateInvalidDraft4",
    "schemaValidateInvalidDraft6",
    "schemaValidateInvalidDraft7",
    "schemaValidateInvalidDraft201909",
    "schemaValidateInvalidDraft202012",
]
NON_VALIDATOR_CASES = [c for c in CASE_ORDER if c not in VALIDATOR_CASES]

OUT_DIR.mkdir(parents=True, exist_ok=True)

COLUMN_GROUPS = [
    ("Case", [("Case", "Case")]),
    (
        "Cangjie",
        [
            ("mean_us_cangjie", "Mean"),
            ("p50_us_cangjie", "P50"),
            ("p95_us_cangjie", "P95"),
            ("p99_us_cangjie", "P99"),
            ("err_us_cangjie", "Err (μs)"),
            ("err_pct_cangjie", "Err (%)"),
        ],
    ),
    (
        "Java",
        [
            ("mean_us_java", "Mean"),
            ("p50_us_java", "P50"),
            ("p95_us_java", "P95"),
            ("p99_us_java", "P99"),
            ("err_us_java", "Err (μs)"),
            ("err_pct_java", "Err (%)"),
        ],
    ),
    ("Ratio", [("ratio_cj_over_java", "C/J (×)")]),
]

SUMMARY_COLUMNS = [col for _, cols in COLUMN_GROUPS for col in cols]

HEAT_COLUMNS = [
    ("mean_us_cangjie", CJ_COLOR),
    ("p50_us_cangjie", CJ_COLOR),
    ("p95_us_cangjie", CJ_COLOR),
    ("p99_us_cangjie", CJ_COLOR),
    ("err_pct_cangjie", CJ_COLOR),
    ("mean_us_java", JAVA_COLOR),
    ("p50_us_java", JAVA_COLOR),
    ("p95_us_java", JAVA_COLOR),
    ("p99_us_java", JAVA_COLOR),
    ("err_pct_java", JAVA_COLOR),
    ("ratio_cj_over_java", RATIO_COLOR),
]


def _rgba(color_hex: str, alpha: float) -> str:
    color = color_hex.lstrip("#")
    r = int(color[0:2], 16)
    g = int(color[2:4], 16)
    b = int(color[4:6], 16)
    return f"rgba({r},{g},{b},{alpha})"


def _median_regression(points: list[tuple[float, float]]) -> tuple[float, float]:
    """Estimate slope (us/op) and median overhead (us) via median-based regression.

    Matches Cangjie implementation: uses first point as anchor, computes slopes relative to it,
    filters nonsensical values, returns median slope and overhead.

    points: list of (x=batch_size, y=duration_us)
    Returns: (slope, overhead_at_x0)
    """
    if not points:
        return float("nan"), float("nan")
    # Use first point as anchor (matches Cangjie bench_executor.cj:356)
    x1, y1 = points[0]
    slopes: list[float] = []
    for x2, y2 in points:
        if abs(x1 - x2) <= 1e-4:
            continue
        slope = (y1 - y2) / (x1 - x2)
        # Filter nonsensical values (matches Cangjie bench_executor.cj:360-363)
        yat0 = abs(y2 - x2 * slope) - 0.001
        if (yat0 > y2) or (yat0 > y1):
            continue
        slopes.append(float(slope))
    if not slopes:
        return float("nan"), float("nan")
    slope_med = float(np.percentile(np.array(slopes, dtype=float), 50))
    overhead_med = float(y1 - x1 * slope_med)
    return slope_med, overhead_med


def _ols(points: list[tuple[float, float]]) -> tuple[float, float, float]:
    """OLS regression y = k*x + b with fallback for negative values.

    Matches Cangjie implementation: computes OLS, falls back to zero-intercept or zero-slope
    if negative values detected, chooses based on lower MSE.

    points: list of (x=batch_size, y=duration_us)
    Returns: (k, b, r2)
    """
    if not points:
        return float("nan"), float("nan"), float("nan")
    xs = np.array([p[0] for p in points], dtype=float)
    ys = np.array([p[1] for p in points], dtype=float)
    if xs.size < 2:
        return float("nan"), float("nan"), float("nan")

    n = float(len(points))
    sumx = float(np.sum(xs))
    sumy = float(np.sum(ys))
    sumx2 = float(np.sum(xs * xs))
    sumxy = float(np.sum(xs * ys))

    # OLS formula (matches Cangjie statistics.cj:178-180)
    k = (n * sumxy - sumx * sumy) / (n * sumx2 - sumx * sumx)
    b = (sumy - k * sumx) / n

    # Fallback for negative values (matches Cangjie statistics.cj:185-200)
    if k < 0.0 or b < 0.0:
        # Zero intercept: y = k*x
        k_zero_intercept = sumxy / sumx2
        mse_zero_intercept = float(np.mean((ys - k_zero_intercept * xs) ** 2))

        # Zero slope: y = b
        b_zero_slope = sumy / n
        mse_zero_slope = float(np.mean((ys - b_zero_slope) ** 2))

        if mse_zero_slope < mse_zero_intercept:
            b = b_zero_slope
            k = 0.0
        else:
            b = 0.0
            k = k_zero_intercept

    # R² calculation (matches Cangjie statistics.cj:203-205)
    y_hat = k * xs + b
    ss_res = float(np.sum((ys - y_hat) ** 2))
    ss_tot = float(np.sum((ys - sumy / n) ** 2))
    r2 = 1.0 - (ss_res / ss_tot) if ss_tot > 0 else float("nan")

    return float(k), float(b), float(r2)


def _bootstrap(
    raw_rows: list[tuple[int, float]],
) -> tuple[dict, np.ndarray, np.ndarray]:
    """
    Bootstrap statistics matching Cangjie framework implementation.

    Matches Cangjie bench_executor.cj bootstrap logic:
    - 2000 bootstrap iterations
    - Median regression for main result (p50)
    - Mean regression for error estimation (meanCI99)
    - Generates 1000 synthetic per-op samples using median overhead

    raw_rows: list of (batch_size, duration_us). May include batch_size == 0 overhead rows.
    Returns: (summary_dict, per_op_sample)
    summary_dict keys: mean_us, p50_us, err_us
    per_op_sample: np.ndarray of synthetic per-op samples ((y - overhead)/x)
    """
    if not raw_rows:
        return (
            {"mean_us": float("nan"), "p50_us": float("nan"), "err_us": float("nan")},
            np.array([], dtype=float),
            np.array([], dtype=float),
        )

    data = [
        (int(b), float(d))
        for b, d in raw_rows
        if np.isfinite(b) and np.isfinite(d) and d > 0.0
    ]
    if not data:
        return {
            "mean_us": float("nan"),
            "p50_us": float("nan"),
            "err_us": float("nan"),
        }, np.array([], dtype=float)

    rng = random.Random(42)
    median_slopes: list[float] = []
    mean_slopes: list[float] = []
    overhead_medians: list[float] = []
    n = len(data)

    for _ in range(CJ_BOOTSTRAP_ROUNDS):
        # Bootstrap sample with replacement
        sample = [data[rng.randrange(0, n)] for __ in range(n)]
        k_med, over_med = _median_regression(sample)
        k_mean, b_mean, _ = _ols(sample)
        if np.isfinite(k_med):
            median_slopes.append(k_med)
        if np.isfinite(k_mean):
            mean_slopes.append(k_mean)
        if np.isfinite(over_med):
            overhead_medians.append(over_med)

    # Fallback if bootstrap failed
    if not mean_slopes or not median_slopes:
        per_ops = [
            float(d) / float(b)
            for b, d in data
            if b > 0 and np.isfinite(b) and np.isfinite(d) and d > 0
        ]
        per_arr = np.array(
            [val for val in per_ops if np.isfinite(val) and val > 0], dtype=float
        )
        if per_arr.size == 0:
            return (
                {
                    "mean_us": float("nan"),
                    "p50_us": float("nan"),
                    "err_us": float("nan"),
                },
                np.array([], dtype=float),
                np.array(overhead_medians, dtype=float),
            )
        mean_us = float(np.mean(per_arr))
        p50_us = float(np.percentile(per_arr, 50))
        # CI99 = (p99 - p01) / 2.0 (matches Cangjie bench_executor.cj:208)
        err_us = float((np.percentile(per_arr, 99) - np.percentile(per_arr, 1)) / 2.0)
        return (
            {"mean_us": mean_us, "p50_us": p50_us, "err_us": err_us},
            per_arr,
            np.array(overhead_medians, dtype=float),
        )

    mean_arr = np.array(mean_slopes, dtype=float)
    med_arr = np.array(median_slopes, dtype=float)

    # Main result is median (matches Cangjie bench_executor.cj:193-194)
    p50_us = float(np.percentile(med_arr, 50))
    # Mean for display (matches Cangjie bench_executor.cj:204-205)
    mean_us = float(np.mean(mean_arr))
    # Error estimation uses meanCI99 (matches Cangjie bench_executor.cj:207-208, 222-224)
    err_us = float((np.percentile(mean_arr, 99) - np.percentile(mean_arr, 1)) / 2.0)

    # Build synthetic per-op sample using median overhead (matches Cangjie bench_executor.cj:258-275)
    overhead_arr = (
        np.array(overhead_medians, dtype=float)
        if overhead_medians
        else np.array([], dtype=float)
    )
    data_xgt0 = [(b, d) for b, d in data if b > 0]
    per_samples: list[float] = []
    if data_xgt0 and overhead_arr.size > 0:
        for _ in range(
            1000
        ):  # Fixed 1000 samples (matches Cangjie bench_executor.cj:262)
            b, d = data_xgt0[rng.randrange(0, len(data_xgt0))]
            ov = max(float(overhead_arr[rng.randrange(0, overhead_arr.size)]), 0.0)
            if d <= ov:
                continue
            val = (d - ov) / float(b)
            if np.isfinite(val) and val > 0:
                per_samples.append(val)
    per_op_sample = np.array(per_samples, dtype=float)

    return (
        {"mean_us": mean_us, "p50_us": p50_us, "err_us": err_us},
        per_op_sample,
        overhead_arr,
    )


def read_cangjie_results() -> tuple[
    pd.DataFrame,
    dict[str, np.ndarray],
    dict[str, list[tuple[int, float]]],
    dict[str, np.ndarray],
]:
    """Parse CSV outputs from Cangjie benches and return summary dataframe plus raw samples and overhead data."""
    if not CJ_DIR.exists():
        print(f"[WARN] Cangjie report directory missing: {CJ_DIR}", file=sys.stderr)
        return pd.DataFrame(), {}, {}, {}

    def to_us(duration, unit):
        if unit == "ns":
            return duration / 1000.0
        if unit == "us":
            return duration
        if unit == "ms":
            return duration * 1000.0
        if unit == "s":
            return duration * 1_000_000.0
        return duration

    def to_ns(duration, unit):
        if unit == "ns":
            return duration
        if unit == "us":
            return duration * 1000.0
        if unit == "ms":
            return duration * 1_000_000.0
        if unit == "s":
            return duration * 1_000_000_000.0
        return duration * 1000.0

    raw_measurements: dict[str, list[float]] = {}
    raw_pairs_ns: dict[str, list[tuple[int, float]]] = {}
    for csv_path in sorted(CJ_DIR.glob("*.csv")):
        try:
            df = pd.read_csv(csv_path)
        except Exception as exc:
            print(f"[WARN] Failed to read {csv_path}: {exc}", file=sys.stderr)
            continue
        if df.empty:
            continue
        df = df[df.get("Measurement").astype(str).str.lower() == "duration"].copy()
        # Keep overhead-only measurements (BatchSize == 0) — needed for proper overhead estimation
        if df.empty:
            continue
        for col in ["BatchSize", "Duration"]:
            df[col] = pd.to_numeric(
                df[col].astype(str).str.replace('"', ""), errors="coerce"
            )
        df["Unit"] = df["Unit"].astype(str).str.strip().str.lower()

        per_case: dict[str, list[float]] = {}
        for _, row in df.iterrows():
            case_key = str(row.get("Case", "")).strip()
            if not case_key:
                continue
            if case_key not in CASE_ORDER:
                print(
                    f"[WARN] Unknown case '{case_key}' in {csv_path.name}, skipping",
                    file=sys.stderr,
                )
                continue
            if pd.notna(row["BatchSize"]):
                batch = int(row["BatchSize"])
            else:
                batch = 1
            duration_us = to_us(row["Duration"], row["Unit"])
            duration_ns = to_ns(row["Duration"], row["Unit"])
            if pd.notna(duration_us) and pd.notna(batch) and duration_us > 0:
                raw_pairs_ns.setdefault(case_key, []).append(
                    (batch, float(duration_ns))
                )
                if batch > 0:
                    per_case.setdefault(case_key, []).append(
                        float(duration_us) / float(batch)
                    )

        for case_key, values in per_case.items():
            raw_measurements.setdefault(case_key, []).extend(values)

    rows = []
    samples: dict[str, np.ndarray] = {}
    overhead_samples: dict[str, np.ndarray] = {}
    for case_key, values in raw_measurements.items():
        summary_ns, per_sample_ns, overhead_ns = _bootstrap(
            raw_pairs_ns.get(case_key, [])
        )

        summary = {
            "mean_us": (
                summary_ns["mean_us"] / 1000.0
                if np.isfinite(summary_ns["mean_us"])
                else float("nan")
            ),
            "p50_us": (
                summary_ns["p50_us"] / 1000.0
                if np.isfinite(summary_ns["p50_us"])
                else float("nan")
            ),
            "err_us": (
                summary_ns["err_us"] / 1000.0
                if np.isfinite(summary_ns["err_us"])
                else float("nan")
            ),
        }

        if per_sample_ns.size > 0:
            per_sample = per_sample_ns / 1000.0
            sample_for_percentiles = per_sample
        else:
            per_sample = np.array([])
            sample_for_percentiles = np.array(values, dtype=float)

        p50_us = summary["p50_us"]
        p95_us = (
            float(np.percentile(sample_for_percentiles, 95))
            if sample_for_percentiles.size
            else float("nan")
        )
        p99_us = (
            float(np.percentile(sample_for_percentiles, 99))
            if sample_for_percentiles.size
            else float("nan")
        )
        err_pct = (
            (summary["err_us"] / p50_us * 100.0)
            if np.isfinite(p50_us) and p50_us > 0 and np.isfinite(summary["err_us"])
            else float("nan")
        )

        samples[case_key] = (
            per_sample if per_sample.size > 0 else sample_for_percentiles
        )
        overhead_samples[case_key] = overhead_ns
        rows.append(
            {
                "case": case_key,
                "impl": "cangjie",
                "mean_us": summary["mean_us"],
                "err_us": summary["err_us"],
                "err_pct": err_pct,
                "p50_us": p50_us,  # Main result (median)
                "p95_us": p95_us,
                "p99_us": p99_us,
                "samples": samples[case_key],
            }
        )

    return pd.DataFrame(rows), samples, raw_pairs_ns, overhead_samples


def read_jmh_results() -> tuple[pd.DataFrame, dict[str, np.ndarray]]:
    """Load JMH JSON results and extract per-case statistics alongside raw latency samples."""
    if not JMH_JSON.exists():
        raise FileNotFoundError(f"JMH JSON not found: {JMH_JSON}")

    data = json.loads(JMH_JSON.read_text())
    rows = []
    raw_samples: dict[str, np.ndarray] = {}
    for entry in data:
        raw_case = entry["benchmark"].split(".")[-1]
        case = raw_case
        if case not in CASE_LABELS:
            raise ValueError(
                f"Unknown JMH case '{case}' not present in CASES; aborting"
            )
        primary = entry["primaryMetric"]
        mean_us = float(primary.get("score", float("nan")))
        err_us = float(primary.get("scoreError", float("nan")))
        percentiles = primary.get("scorePercentiles", {})
        raw_values = [v for chunk in primary.get("rawData", []) for v in chunk]
        sample_arr = (
            np.array(raw_values, dtype=float)
            if raw_values
            else np.array([], dtype=float)
        )
        sample_arr = sample_arr[np.isfinite(sample_arr) & (sample_arr > 0)]
        rows.append(
            {
                "case": case,
                "impl": "java",
                "mean_us": mean_us,
                "err_us": err_us,
                "err_pct": (err_us / mean_us * 100.0) if mean_us else float("nan"),
                "p50_us": float(percentiles.get("50.0", float("nan"))),
                "p95_us": float(percentiles.get("95.0", float("nan"))),
                "p99_us": float(percentiles.get("99.0", float("nan"))),
                "samples": sample_arr,
            }
        )
        raw_samples[case] = sample_arr

    return pd.DataFrame(rows), raw_samples


def build_combined(cj: pd.DataFrame, jmh: pd.DataFrame) -> pd.DataFrame:
    """Merge Cangjie and Java stats so both implementations are aligned for plotting."""
    combined = cj.merge(jmh, on="case", how="outer", suffixes=("_cangjie", "_java"))
    combined["ratio_cj_over_java"] = (
        combined["mean_us_cangjie"] / combined["mean_us_java"]
    )
    combined["case"] = pd.Categorical(
        combined["case"], categories=CASE_ORDER, ordered=True
    )
    combined = combined.sort_values("case").reset_index(drop=True)
    return combined


def case_display_name(key: str) -> str:
    """Return a human-friendly label for the internal benchmark key."""
    label = CASE_LABELS.get(key, key)
    return escape(label)


def case_anchor_id(key: str) -> str:
    """Build the HTML anchor id used by table links and section headers."""
    return f"case-{key}"


def subset_cases(combined: pd.DataFrame, cases: list[str]) -> pd.DataFrame:
    """Filter the combined dataframe to a specific ordered subset of cases."""
    key_col = "case_key" if "case_key" in combined.columns else "case"
    data = combined[combined[key_col].isin(cases)].copy()
    if not data.empty:
        data[key_col] = pd.Categorical(data[key_col], categories=cases, ordered=True)
        data = data.sort_values(key_col)
    return data


def _kde_curve(sample: np.ndarray, points: int = 400) -> tuple[np.ndarray, np.ndarray]:
    if sample.size == 0:
        return np.array([]), np.array([])
    if sample.size == 1:
        x = np.linspace(
            sample[0] * 0.9, sample[0] * 1.1 if sample[0] != 0 else 1, points
        )
        y = np.ones_like(x)
        return x, y / np.trapz(y, x)
    grid = np.linspace(sample.min(), sample.max(), points)
    kde = gaussian_kde(sample)
    density = kde(grid)
    return grid, density


def _add_kde_panel(
    fig: go.Figure, sample: np.ndarray, col: int, label: str, color: str
) -> None:
    x_kde, y_kde = _kde_curve(sample)
    if x_kde.size == 0:
        return
    fig.add_trace(
        go.Scatter(
            x=x_kde,
            y=y_kde,
            mode="lines",
            line=dict(color=color, width=2),
            name=f"{label} KDE",
        ),
        row=1,
        col=col,
    )
    mean = float(np.mean(sample))
    median = float(np.median(sample))
    p95 = float(np.percentile(sample, 95))
    mode = float(x_kde[np.argmax(y_kde)])
    markers = [
        (mode, "Mode", "#c084fc"),
        (median, "Median", "#38bdf8"),
        (mean, "Mean", "#f59e0b"),
        (p95, "95%", "#f472b6"),
    ]
    max_y = float(y_kde.max())
    for value, text, line_color in markers:
        if not np.isfinite(value):
            continue
        fig.add_shape(
            type="line",
            x0=value,
            x1=value,
            y0=0,
            y1=max_y * 1.05,
            line=dict(color=line_color, width=2),
            row=1,
            col=col,
        )
        fig.add_annotation(
            text=text,
            x=value,
            y=max_y * 1.08,
            showarrow=False,
            font=dict(size=10, color=line_color),
            row=1,
            col=col,
        )


def plot_case_distribution(
    case_key: str, cj_sample: np.ndarray, java_sample: np.ndarray
) -> Optional[go.Figure]:
    has_cj = cj_sample is not None and cj_sample.size > 0
    has_java = java_sample is not None and java_sample.size > 0
    if not has_cj and not has_java:
        return None
    columns: list[tuple[str, str]] = []
    if has_cj:
        columns.append(("Cangjie KDE (μs/op)", "cj"))
    if has_java:
        columns.append(("Java KDE (μs/op)", "java"))
    fig = make_subplots(
        rows=1,
        cols=len(columns),
        column_widths=[1.0 / len(columns)] * len(columns),
        subplot_titles=[title for title, _ in columns],
        horizontal_spacing=0.12 if len(columns) > 1 else 0.0,
    )

    col_idx = 1
    if has_cj:
        _add_kde_panel(fig, cj_sample, col_idx, "Cangjie", CJ_COLOR)
        col_idx += 1
    if has_java:
        _add_kde_panel(fig, java_sample, col_idx, "Java", JAVA_COLOR)

    fig.update_layout(
        template=THEME_TEMPLATE,
        font=dict(family=FONT_FAMILY, size=12, color="#111827"),
        height=FIG_HEIGHT + 80,
        width=None,
        title=f"{case_display_name(case_key)} — latency distributions",
        showlegend=False,
    )
    fig.update_xaxes(title_text="μs per op", row=1, col=1)
    fig.update_yaxes(title_text="Density", row=1, col=1)
    if len(columns) > 1:
        fig.update_xaxes(title_text="μs per op", row=1, col=2)
        fig.update_yaxes(title_text="Density", row=1, col=2)
    return fig


def plot_batch_duration(
    case_key: str,
    raw_pairs: list[tuple[int, float]],
    overhead_samples: Optional[np.ndarray],
) -> Optional[go.Figure]:
    pairs = sorted(raw_pairs, key=lambda item: item[0]) if raw_pairs else []
    if not pairs:
        return None
    xs = [float(p[0]) for p in pairs]
    ys = [float(p[1]) for p in pairs]
    if overhead_samples is not None and overhead_samples.size > 0:
        overhead_ns = overhead_samples
    else:
        overhead_ns = np.array(
            [float(ns) for batch, ns in pairs if batch == 0], dtype=float
        )

    fig = make_subplots(
        rows=1,
        cols=2,
        column_widths=[0.5, 0.5],
        subplot_titles=("Batch duration (ns)", "Overhead (ns)"),
        horizontal_spacing=0.12,
    )

    fig.add_trace(
        go.Scatter(
            x=xs,
            y=ys,
            mode="markers",
            marker=dict(color=CJ_COLOR, size=6, opacity=0.7),
            name="Samples",
        ),
        row=1,
        col=1,
    )

    pairs_us = [(float(b), float(ns) / 1000.0) for b, ns in pairs]
    k_med, over_med = _median_regression(pairs_us)
    if np.isfinite(k_med) and np.isfinite(over_med):
        line_y = [(k_med * 1000.0) * x + (over_med * 1000.0) for x in xs]
        fig.add_trace(
            go.Scatter(
                x=xs,
                y=line_y,
                mode="lines",
                line=dict(color="#10b981", width=2),
                name="Median regression",
            ),
            row=1,
            col=1,
        )
    k_mean, b_mean, _ = _ols(pairs_us)
    if np.isfinite(k_mean) and np.isfinite(b_mean):
        line_y = [(k_mean * 1000.0) * x + (b_mean * 1000.0) for x in xs]
        fig.add_trace(
            go.Scatter(
                x=xs,
                y=line_y,
                mode="lines",
                line=dict(color="#f97316", width=2, dash="dash"),
                name="Mean (OLS)",
            ),
            row=1,
            col=1,
        )

    if overhead_ns.size > 0:
        x_kde, y_kde = _cangjie_kde(overhead_ns)
        if x_kde.size > 0:
            fig.add_trace(
                go.Scatter(
                    x=x_kde,
                    y=y_kde,
                    mode="lines",
                    line=dict(color="#a855f7", width=2),
                    name="Overhead KDE",
                ),
                row=1,
                col=2,
            )
            mean_val = float(np.mean(overhead_ns))
            median_val = float(np.median(overhead_ns))
            p95_val = float(np.percentile(overhead_ns, 95))
            mode_val = float(x_kde[int(np.argmax(y_kde))])
            max_y = float(y_kde.max())
            markers = [
                (mode_val, "Mode", "#0d9488"),
                (median_val, "Median", "#38bdf8"),
                (mean_val, "Mean", "#f59e0b"),
                (p95_val, "95%", "#f472b6"),
            ]
            for value, label, color in markers:
                if not np.isfinite(value):
                    continue
                fig.add_shape(
                    type="line",
                    x0=value,
                    x1=value,
                    y0=0,
                    y1=max_y * 1.05,
                    line=dict(color=color, width=2),
                    row=1,
                    col=2,
                )
                fig.add_annotation(
                    text=label,
                    x=value,
                    y=max_y * 1.08,
                    showarrow=False,
                    font=dict(size=10, color=color),
                    row=1,
                    col=2,
                )
    else:
        fig.add_annotation(
            text="No overhead samples",
            x=0.5,
            y=0.5,
            xref="x2 domain",
            yref="y2 domain",
            showarrow=False,
            font=dict(color="#6b7280"),
        )

    fig.update_layout(
        template=THEME_TEMPLATE,
        font=dict(family=FONT_FAMILY, size=12, color="#111827"),
        height=FIG_HEIGHT + 40,
        width=None,
        title=f"{case_display_name(case_key)} — raw batch duration & overhead",
        showlegend=True,
    )
    fig.update_xaxes(title_text="Batch size", row=1, col=1)
    fig.update_yaxes(title_text="Duration (ns)", row=1, col=1)
    fig.update_xaxes(title_text="Duration (ns)", row=1, col=2)
    fig.update_yaxes(title_text="Density", row=1, col=2)
    return fig


def _percentile_sorted(data: np.ndarray, ratio: float) -> float:
    if data.size == 0:
        return float("nan")
    max_index = max(data.size - 1, 0)
    idx = np.clip((data.size - 1) * ratio, 0.0, float(max_index))
    lower = data[int(np.floor(idx))]
    upper = data[int(np.ceil(idx))]
    return float((lower + upper) / 2.0)


def _cangjie_kde(
    sample: np.ndarray, throughput: float = 0.4
) -> tuple[np.ndarray, np.ndarray]:
    if sample.size == 0:
        return np.array([]), np.array([])
    data = np.sort(sample.astype(float))
    p01 = _percentile_sorted(data, 0.01)
    p99 = _percentile_sorted(data, 0.99)
    rng = max(p99 - p01, 0.01)
    bins = (data.size ** (1.0 / 5.0)) / throughput if throughput > 0 else data.size
    bins = bins if bins > 0 else 1.0
    window_len = rng / bins if bins != 0 else rng
    window_len = window_len if window_len > 0 else rng
    min_step = max(window_len / 4.0, rng / 200.0)
    point = data[0] - min_step * 1.5
    end_point = data[-1] + min_step * 1.5
    sigma = window_len / 6.0 if window_len > 0 else max(rng / 6.0, 1.0)
    denom = np.sqrt(2.0 * np.pi) * sigma

    xs: list[float] = []
    ys: list[float] = []
    i = 0
    while i < data.size or point < end_point:
        if i < data.size and data[i] <= point + min_step:
            i += 1
            if data[i - 1] <= point + min_step / 3.0:
                continue
            point = data[i - 1]
        else:
            point += min_step
        diffs = point - data
        value = float(
            np.sum(np.exp(-diffs * diffs * 0.5 / (sigma * sigma))) / denom / data.size
        )
        if point <= p99 + min_step and point >= p01 - min_step:
            xs.append(point)
            ys.append(value)
    return np.array(xs, dtype=float), np.array(ys, dtype=float)


def _subset_for_plot(combined: pd.DataFrame, cases: list[str]) -> pd.DataFrame | None:
    data = combined[combined["case"].isin(cases)].copy()
    if data.empty:
        return None
    data["case"] = pd.Categorical(data["case"], categories=cases, ordered=True)
    data = data.sort_values("case")
    return data


def plot_means(combined: pd.DataFrame, title: str) -> go.Figure:
    """Create a bar chart showing mean latency per benchmark for both implementations."""
    data = combined.copy()
    x = [case_display_name(s) for s in data["case"]]
    text_cj = ["" if pd.isna(v) else f"{float(v):.1f}" for v in data["mean_us_cangjie"]]
    text_java = ["" if pd.isna(v) else f"{float(v):.1f}" for v in data["mean_us_java"]]
    fig = go.Figure()
    fig.add_trace(
        go.Bar(
            name="Cangjie",
            x=x,
            y=data["mean_us_cangjie"],
            error_y=dict(
                type="data",
                array=data["err_us_cangjie"].fillna(0.0),
                color=CJ_COLOR,
                thickness=1,
            ),
            marker_color=CJ_COLOR,
            marker_line=dict(color="rgba(31,41,55,0.15)", width=0.6),
            opacity=0.9,
            text=text_cj,
            textposition="outside",
            textfont=dict(size=10, color="#111827"),
            cliponaxis=False,
            hovertemplate="%{x}<br>Cangjie: %{y:.1f} μs ± %{error_y.array:.1f} μs<extra></extra>",
        )
    )
    fig.add_trace(
        go.Bar(
            name="Java",
            x=x,
            y=data["mean_us_java"],
            error_y=dict(
                type="data",
                array=data["err_us_java"].fillna(0.0),
                color=JAVA_COLOR,
                thickness=1,
            ),
            marker_color=JAVA_COLOR,
            marker_line=dict(color="rgba(31,41,55,0.15)", width=0.6),
            opacity=0.9,
            text=text_java,
            textposition="outside",
            textfont=dict(size=10, color="#111827"),
            cliponaxis=False,
            hovertemplate="%{x}<br>Java: %{y:.1f} μs ± %{error_y.array:.1f} μs<extra></extra>",
        )
    )
    fig.update_layout(
        barmode="group",
        title=title,
        xaxis_title="Case",
        yaxis_title="Time (μs per op)",
        bargap=0.18,
        bargroupgap=0.08,
        template=THEME_TEMPLATE,
        font=dict(family=FONT_FAMILY, size=12, color="#111827"),
        legend=dict(orientation="h", yanchor="bottom", y=1.02, xanchor="right", x=1),
        hovermode="x unified",
        margin=dict(t=80, r=20, b=80, l=60),
        height=FIG_HEIGHT + 40,
        width=None,
    )
    fig.update_xaxes(showgrid=False, linecolor="#9ca3af")
    fig.update_yaxes(
        gridcolor="#e5e7eb", zeroline=False, linecolor="#9ca3af", automargin=True
    )
    fig.add_annotation(
        text="lower bar is better",
        xref="paper",
        yref="paper",
        x=0,
        y=1.12,
        showarrow=False,
        font=dict(size=10, color="#6b7280"),
    )
    return fig


def plot_percentile_bars(
    combined: pd.DataFrame,
    percentile: str,
    label: str,
    title: str,
) -> go.Figure:
    """Plot P50/P95/P99 bars across all cases to illustrate distribution tails."""
    key_cj = f"p{percentile}_us_cangjie"
    key_java = f"p{percentile}_us_java"
    data = combined.copy()
    x = [case_display_name(s) for s in data["case"]]
    text_cj = ["" if pd.isna(v) else f"{float(v):.1f}" for v in data[key_cj]]
    text_java = ["" if pd.isna(v) else f"{float(v):.1f}" for v in data[key_java]]
    fig = go.Figure()
    fig.add_trace(
        go.Bar(
            name="Cangjie",
            x=x,
            y=data[key_cj],
            marker_color=CJ_COLOR,
            marker_line=dict(color="rgba(31,41,55,0.15)", width=0.6),
            opacity=0.9,
            text=text_cj,
            textposition="outside",
            textfont=dict(size=10, color="#111827"),
            cliponaxis=False,
            hovertemplate=f"%{{x}}<br>Cangjie {label}: %{{y:.1f}} μs<extra></extra>",
        )
    )
    fig.add_trace(
        go.Bar(
            name="Java",
            x=x,
            y=data[key_java],
            marker_color=JAVA_COLOR,
            marker_line=dict(color="rgba(31,41,55,0.15)", width=0.6),
            opacity=0.9,
            text=text_java,
            textposition="outside",
            textfont=dict(size=10, color="#111827"),
            cliponaxis=False,
            hovertemplate=f"%{{x}}<br>Java {label}: %{{y:.1f}} μs<extra></extra>",
        )
    )
    fig.update_layout(
        barmode="group",
        title=title,
        xaxis_title="Case",
        yaxis_title="Time (μs)",
        bargap=0.18,
        bargroupgap=0.08,
        template=THEME_TEMPLATE,
        font=dict(family=FONT_FAMILY, size=12, color="#111827"),
        legend=dict(orientation="h", yanchor="bottom", y=1.02, xanchor="right", x=1),
        hovermode="x unified",
        margin=dict(t=80, r=20, b=80, l=60),
        height=FIG_HEIGHT + 20,
        width=None,
    )
    fig.update_xaxes(showgrid=False, linecolor="#9ca3af")
    fig.update_yaxes(
        gridcolor="#e5e7eb", zeroline=False, linecolor="#9ca3af", automargin=True
    )
    fig.add_annotation(
        text="lower bar is better",
        xref="paper",
        yref="paper",
        x=0,
        y=1.12,
        showarrow=False,
        font=dict(size=10, color="#6b7280"),
    )
    return fig


def prepare_summary_table(combined: pd.DataFrame) -> pd.DataFrame:
    """Format values for the HTML summary table and embed anchor links into the case column."""
    display = combined.copy()
    display.insert(1, "case_key", display["case"].astype(str))
    display.insert(2, "Case", display.pop("case").map(case_display_name))

    def with_anchor(row):
        anchor = case_anchor_id(row["case_key"])
        return f"<a href='#{anchor}'>{row['Case']}</a>"

    display["CaseLink"] = display.apply(with_anchor, axis=1)

    for key, _ in SUMMARY_COLUMNS:
        if key != "Case" and key in display.columns:
            display[key] = display[key].astype(float).round(3)
    return display


def build_table_html(display: pd.DataFrame) -> str:
    """Return HTML markup for the summary table with lightweight heatmap styling."""
    heat_meta = {
        key: (display[key].min(), display[key].max(), color)
        for key, color in HEAT_COLUMNS
        if key in display.columns
    }

    def heat_span(value, key):
        if pd.isna(value) or key not in heat_meta:
            return "" if pd.isna(value) else f"{float(value):.3f}"
        vmin, vmax, color = heat_meta[key]
        val = float(value)
        norm = 0.5 if vmin == vmax else (val - vmin) / (vmax - vmin)
        norm = max(0.0, min(norm, 1.0))
        alpha = 0.2 + 0.4 * norm
        bg = _rgba(color, alpha)
        return (
            f"<span style='background:{bg};border-radius:4px;padding:0 6px;color:#111827;"
            f"display:inline-block'>{val:.3f}</span>"
        )

    def render_section(data: pd.DataFrame, title: str, anchor: str) -> str:
        if data.empty:
            return ""

        top_headers = []
        sub_headers = []
        for label, columns in COLUMN_GROUPS:
            heading = label if label else "&nbsp;"
            if len(columns) == 1:
                col_label = columns[0][1]
                if label == col_label:
                    top_headers.append(f'<th rowspan="2">{heading}</th>')
                else:
                    top_headers.append(f"<th>{heading}</th>")
                    sub_headers.append(f"<th>{col_label}</th>")
            else:
                top_headers.append(f'<th colspan="{len(columns)}">{heading}</th>')
                for _, col_label in columns:
                    sub_headers.append(f"<th>{col_label}</th>")

        rows_html = []
        for _, r in data.iterrows():
            tds = []
            for key, _ in SUMMARY_COLUMNS:
                val = r.get(key, "")
                if key == "Case":
                    formatted = r.get("CaseLink", val)
                else:
                    formatted = heat_span(val, key)
                tds.append(f"<td>{formatted}</td>")
            rows_html.append(f"<tr>{''.join(tds)}</tr>")

        return (
            f"<div class='table-wrap' id='{anchor}'><h2>{title}</h2>"
            '<table class="bench"><thead><tr>'
            + "".join(top_headers)
            + "</tr>"
            + ("<tr>" + "".join(sub_headers) + "</tr>" if sub_headers else "")
            + "</thead><tbody>"
            + "".join(rows_html)
            + "</tbody></table></div>"
        )

    non_validators = subset_cases(display, NON_VALIDATOR_CASES)
    validators = subset_cases(display, VALIDATOR_CASES)
    return render_section(
        non_validators, "Common operations", "summary-common"
    ) + render_section(validators, "Schema validation", "summary-validators")


def print_table_console(display: pd.DataFrame) -> None:
    sections = [
        ("Common operations", NON_VALIDATOR_CASES),
        ("Schema validation", VALIDATOR_CASES),
    ]
    for title, cases in sections:
        data = subset_cases(display, cases)
        if data.empty:
            continue

        column_labels = []
        top_labels: list[str] = []
        for label, columns in COLUMN_GROUPS:
            for idx, (_, col_label) in enumerate(columns):
                if len(columns) == 1 and label == col_label:
                    top_labels.append(label)
                    column_labels.append("")
                else:
                    top_labels.append(label if idx == 0 else "")
                    column_labels.append(col_label)

        rows = []
        widths = [
            max(len(column_labels[idx]), len((top_labels[idx] or "")))
            for idx in range(len(column_labels))
        ]
        for _, r in data.iterrows():
            row = []
            for idx, (key, _) in enumerate(SUMMARY_COLUMNS):
                val = r.get(key, "")
                if key == "Case":
                    cell = str(val)
                else:
                    cell = "" if pd.isna(val) else f"{float(val):.3f}"
                row.append(cell)
                widths[idx] = max(widths[idx], len(cell))
            rows.append(row)

        def format_row(values, align="left"):
            cells = []
            for idx, val in enumerate(values):
                if align == "center":
                    cells.append(val.center(widths[idx]))
                elif align == "right":
                    cells.append(val.rjust(widths[idx]))
                else:
                    cells.append(val.ljust(widths[idx]))
            return " | ".join(cells)

        separator = "-+-".join("-" * w for w in widths)
        group_parts = []
        idx = 0
        for label, columns in COLUMN_GROUPS:
            span_width = sum(widths[idx : idx + len(columns)])
            if len(columns) > 1:
                span_width += 3 * (len(columns) - 1)
            group_parts.append((label or "").center(span_width))
            idx += len(columns)

        print(f"\n{title}\n")
        print(" | ".join(group_parts))
        print(format_row(column_labels, align="center"))
        print(separator)
        for row in rows:
            print(format_row(row))
        print(separator)


def main() -> int:
    cj_summary, cj_raw_samples, cj_raw_pairs, cj_overhead_samples = (
        read_cangjie_results()
    )
    jmh_summary, jmh_raw = read_jmh_results()
    combined = build_combined(cj_summary, jmh_summary)

    combined_csv = OUT_DIR / "combined_results.csv"
    combined.to_csv(combined_csv, index=False)

    html_path = OUT_DIR / "report.html"
    figs: list[go.Figure] = []
    case_sections: list[tuple[str, str, Optional[go.Figure], Optional[go.Figure]]] = []
    categories = [
        ("Schema validation", VALIDATOR_CASES),
        ("Common operations", NON_VALIDATOR_CASES),
    ]
    metric_builders = [
        (
            "Mean",
            lambda subset, cat: plot_means(
                subset,
                f"{cat}: Mean time per operation (μs)",
            ),
        ),
        (
            "P50",
            lambda subset, cat: plot_percentile_bars(
                subset,
                "50",
                "P50",
                f"{cat}: P50 latency (μs)",
            ),
        ),
        (
            "P95",
            lambda subset, cat: plot_percentile_bars(
                subset,
                "95",
                "P95",
                f"{cat}: P95 latency (μs)",
            ),
        ),
        (
            "P99",
            lambda subset, cat: plot_percentile_bars(
                subset,
                "99",
                "P99",
                f"{cat}: P99 latency (μs)",
            ),
        ),
        (
            "Relative spread",
            lambda subset, cat: plot_relative_error(
                subset,
                f"{cat}: Relative spread (p99–p01)/2",
            ),
        ),
    ]
    for _, builder in metric_builders:
        for cat_label, cat_cases in categories:
            subset = _subset_for_plot(combined, cat_cases)
            if subset is None:
                continue
            figs.append(builder(subset, cat_label))
    for case_key in CASE_ORDER:
        cj_sample = cj_raw_samples.get(case_key)
        java_sample = jmh_raw.get(case_key)
        raw_pairs = cj_raw_pairs.get(case_key, [])
        overhead_sample = cj_overhead_samples.get(case_key)
        if (overhead_sample is None or overhead_sample.size == 0) and raw_pairs:
            overhead_sample = np.array(
                [float(ns) for batch, ns in raw_pairs if batch == 0], dtype=float
            )
        kde_fig = plot_case_distribution(case_key, cj_sample, java_sample)
        raw_fig = plot_batch_duration(case_key, raw_pairs, overhead_sample)
        case_sections.append((case_key, case_display_name(case_key), kde_fig, raw_fig))
    table_df = prepare_summary_table(combined)
    table_html = build_table_html(table_df)
    include_plotlyjs = True

    def render_plot(fig: go.Figure) -> str:
        nonlocal include_plotlyjs
        html_div = plot_offline(
            fig,
            include_plotlyjs=include_plotlyjs,
            output_type="div",
            config={"responsive": True, "displaylogo": True},
        )
        include_plotlyjs = False
        return html_div

    summary_divs = [render_plot(fig) for fig in figs]

    rendered_case_sections = []
    for case_key, case_name, kde_fig, raw_fig in case_sections:
        kde_html = (
            render_plot(kde_fig)
            if kde_fig is not None
            else "<div class='case-placeholder'>No KDE data</div>"
        )
        raw_html = (
            render_plot(raw_fig)
            if raw_fig is not None
            else "<div class='case-placeholder'>No raw measurements</div>"
        )
        rendered_case_sections.append((case_key, case_name, kde_html, raw_html))

    generated_ts = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M:%S %Z")
    html_parts = [
        "<html><head><meta charset='utf-8'><title>Benchmarks Report</title>",
        "<style>"
        "html{scroll-behavior:smooth;}"
        ".report-container{width:calc(100vw - 32px);margin:0 auto;padding:8px 12px;box-sizing:border-box;}"
        ".report-header{display:flex;align-items:center;justify-content:center;position:relative;}"
        ".report-header h1{margin:0;font-size:1.8rem;color:#111827;text-align:center;flex:1;}"
        ".generated-at{font-size:0.85rem;color:#6b7280;position:absolute;right:12px;top:8px;}"
        ".plotly-graph-div{margin:12px 0;}"
        ".full-width-block{width:calc(100vw - 32px);margin:0 auto;padding:0 12px;box-sizing:border-box;}"
        ".table-wrap{width:calc(100vw - 32px);margin:0 auto;padding:0 12px;box-sizing:border-box;}"
        "table.bench{border-collapse:collapse;width:100%;margin:8px auto;}"
        "table.bench th{border:1px solid #ddd;padding:6px;text-align:center;}"
        "table.bench td{border:1px solid #ddd;padding:6px;text-align:right;}"
        "table.bench tbody tr:nth-child(odd){background:#f9fafb;}"
        "table.bench td:first-child{text-align:left;}"
        ".table-wrap h2{margin:0 8px 6px;}"
        "body{margin:0;overflow-x:hidden;}"
        ".case-sections{width:calc(100vw - 32px);margin:0 auto 40px;padding:0 12px;box-sizing:border-box;}"
        ".case-block{padding:20px 0;border-top:2px dashed #d1d5db;}"
        ".case-block:first-child{margin-top:8px;}"
        ".case-title{font-size:1.05rem;font-weight:600;color:#111827;margin:0 0 12px;text-transform:uppercase;letter-spacing:0.04em;display:flex;align-items:center;gap:8px;}"
        ".case-title .back-top{text-decoration:none;font-size:1rem;color:#2563eb;font-weight:700;line-height:1;}"
        ".case-title .back-top:hover{text-decoration:underline;}"
        ".case-divider{height:1px;background:linear-gradient(90deg,rgba(209,213,219,0),rgba(209,213,219,0.9),rgba(209,213,219,0));margin:10px 0;}"
        ".case-fig{background:#fff;border:none;border-radius:12px;padding:12px;margin-bottom:12px;}"
        ".case-fig h4{margin:0 0 8px;font-size:0.95rem;color:#374151;}"
        ".plot-wrap{width:100%;box-sizing:border-box;}"
        ".plot-wrap .plotly-graph-div{margin:12px 0 !important;}"
        ".case-placeholder{min-height:240px;border:1px dashed #d1d5db;border-radius:10px;display:flex;align-items:center;justify-content:center;background:#f9fafb;color:#9ca3af;font-style:italic;}"
        "</style>",
        "</head><body>",
        "<div class='report-container report-header'>",
        "<h1>Benchmarks report</h1>",
        f"<div class='generated-at'>Generated on {generated_ts}</div>",
        "</div>",
        table_html,
        "<div class='report-container'>",
    ]
    for div in summary_divs:
        html_parts.append(f"<div class='full-width-block'>{div}</div>")
    html_parts.append("</div>")
    html_parts.append("<div class='case-sections'>")
    for case_key, case_name, kde_html, raw_html in rendered_case_sections:
        html_parts.append(f"<div class='case-block' id='{case_anchor_id(case_key)}'>")
        html_parts.append(
            f"<div class='case-title'><a class='back-top' href='#summary-table' title='Back to table'>^</a>"
            f"Benchmark — {case_name}</div>"
        )
        html_parts.append("<div class='case-divider'></div>")
        html_parts.append("<div class='case-fig'><h4>Latency distributions</h4>")
        html_parts.append(f"<div class='plot-wrap'>{kde_html}</div>")
        html_parts.append("</div>")
        html_parts.append(
            "<div class='case-fig'><h4>Raw batch duration & overhead</h4>"
        )
        html_parts.append(f"<div class='plot-wrap'>{raw_html}</div>")
        html_parts.append("</div></div>")
    html_parts.append("</div></body></html>")
    html_path.write_text("\n".join(html_parts), encoding="utf-8")

    print_table_console(table_df)
    print(f"Wrote: {combined_csv}")
    print(f"Wrote: {html_path}")
    return 0


def plot_relative_error(combined: pd.DataFrame, title: str) -> go.Figure:
    """Visualize relative error (confidence interval vs median) for each benchmark case."""
    data = combined.copy()
    x = [case_display_name(s) for s in data["case"]]
    text_cj = ["" if pd.isna(v) else f"{float(v):.1f}" for v in data["err_pct_cangjie"]]
    text_java = ["" if pd.isna(v) else f"{float(v):.1f}" for v in data["err_pct_java"]]
    fig = go.Figure()
    fig.add_trace(
        go.Bar(
            name="Cangjie",
            x=x,
            y=data["err_pct_cangjie"],
            marker_color=CJ_COLOR,
            marker_line=dict(color="rgba(31,41,55,0.15)", width=0.6),
            opacity=0.9,
            text=text_cj,
            textposition="outside",
            textfont=dict(size=10, color="#111827"),
            cliponaxis=False,
            hovertemplate="%{x}<br>Cangjie error: %{y:.1f}%<extra></extra>",
        )
    )
    fig.add_trace(
        go.Bar(
            name="Java",
            x=x,
            y=data["err_pct_java"],
            marker_color=JAVA_COLOR,
            marker_line=dict(color="rgba(31,41,55,0.15)", width=0.6),
            opacity=0.9,
            text=text_java,
            textposition="outside",
            textfont=dict(size=10, color="#111827"),
            cliponaxis=False,
            hovertemplate="%{x}<br>Java error: %{y:.1f}%<extra></extra>",
        )
    )
    fig.update_layout(
        barmode="group",
        title=title,
        xaxis_title="Case",
        yaxis_title="Error (%)",
        bargap=0.18,
        bargroupgap=0.08,
        template=THEME_TEMPLATE,
        font=dict(family=FONT_FAMILY, size=12, color="#111827"),
        legend=dict(orientation="h", yanchor="bottom", y=1.02, xanchor="right", x=1),
        hovermode="x unified",
        margin=dict(t=80, r=20, b=80, l=60),
        height=FIG_HEIGHT + 20,
        width=None,
    )
    fig.update_xaxes(showgrid=False, linecolor="#9ca3af")
    fig.update_yaxes(
        gridcolor="#e5e7eb", zeroline=False, linecolor="#9ca3af", automargin=True
    )
    fig.add_annotation(
        text="lower bar indicates lower noise",
        xref="paper",
        yref="paper",
        x=0,
        y=1.12,
        showarrow=False,
        font=dict(size=10, color="#6b7280"),
    )
    return fig


if __name__ == "__main__":
    raise SystemExit(main())
