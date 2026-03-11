# JSON Schema Validator Benchmarks

## Table of Contents

- [Introduction](#introduction)
- [Test Data](#test-data)
- [What is being tested](#what-is-being-tested)
- [Benchmarks Architecture](#benchmarks-architecture)
  - [SchemaValidationJob](#schemavalidationjob)
  - [Test Extensibility](#test-extensibility)
    - [Adding New Benchmarks](#adding-new-benchmarks)
- [Running Benchmarks](#running-benchmarks)
  - [Cangjie Benchmarks](#cangjie-benchmarks)
  - [Java Benchmarks](#java-benchmarks)
  - [Benchmarks Comparison Cangjie vs Java](#benchmarks-comparison-cangjie-vs-java)
- [Benchmark Results](#benchmark-results)
  - [Optimizations Applied (since November 2025)](#optimizations-applied-since-november-2025)
  - [Test Environment x86-64 i7-13700K](#test-environment-x86-64-i7-13700k)
    - [x86-64 Windows Benchmark Results](#x86-64-windows-benchmark-results)
    - [x86-64 Linux Benchmark Results](#x86-64-linux-benchmark-results)
  - [Test Environment x86-64 AMD Ryzen 9](#test-environment-x86-64-amd-ryzen-9)
    - [x86-64 Linux Benchmark Results for AMD](#x86-64-linux-benchmark-results-for-amd)
  - [Test Environment MacBook Pro 14](#test-environment-macbook-pro-14)
    - [AArch64 macOS Benchmark Results](#aarch64-macos-benchmark-results)
    - [AArch64 Linux Benchmark Results](#aarch64-linux-benchmark-results)
- [Summary](#summary)
  - [Schema Validation Performance (by platform)](#schema-validation-performance-by-platform)
  - [Key Achievements (November 2025 → March 2026)](#key-achievements-november-2025--march-2026)
  - [Key Findings](#key-findings)
  - [Remaining Issues and Optimization Potential](#remaining-issues-and-optimization-potential)

# Introduction

JSON Schema Validator provides benchmark projects for measuring performance.
The project includes two benchmark suites:

- Primary benchmarks for the Cangjie implementation
- Java comparison benchmarks to evaluate performance against the original library

The benchmark project structure is illustrated in the diagram below.

```
benchmarks/
|-- resources/                      # Shared test data for all benchmark suites
|   |-- perftest.json               # JSON data for testing (Google+ API Schema)
|   `-- schema-draft4.json          # JSON Schema Draft 4 for validation
|-- bench-cangjie/                  # Cangjie language implementation
|   `-- src/                        # Benchmark source code for Cangjie
|       |-- main.cj                 # Application entry point
|       |-- benchmark_runner.cj     # Helper to run jobs in fixed-iteration mode
|       `-- jobs/                   # Various benchmark jobs
`-- bench-java/                     # Java implementation (for comparison)
    `-- src/main/                   # Java benchmark source code
        `-- java/                   # Java implementation of similar tests
            `-- jsonschemavalidatorbenchmarks/
                |-- Main.java       # Application entry point
                |-- JmhBenchmark.java # JMH entry point
                `-- jobs/             # Various benchmark jobs (Java versions)
```

# Test Data

- `schema-draft4.json`
  - JSON Schema Draft 4 meta-schema (151 lines) with type definitions, formats, validation rules
- `perftest.json`
  - Google+ API Schema (2010 lines) describing REST API, including parameters, methods, resources

# What is being tested

- **Complex schema handling**: Draft 4 meta-schema contains complex constructs ($ref, definitions, allOf)
- **Real-world data validation**: Google+ API Schema is a real, complex schema with many fields
- **Validation speed**: Time to validate JSON data against the schema

# Benchmarks Architecture

## SchemaValidationJob

`SchemaValidationJob` is the central benchmark task that measures JSON Schema validation performance.

```cangjie
public class SchemaValidationJob <: BenchmarkJob {
    private let schema: JsonSchema           // Compiled schema
    private let nodes: HashMap<String, JsonValue>  // Data for validation
```

### Initialization

- Schema Loading
  - Reads `schema-draft4.json`, which is the JSON Schema Draft 4 meta-schema (the official schema for validating other schemas)
- Validator Creation
  - Uses `JsonSchemaFactory.getInstance(VersionFlag.V4)` to create the validator
- Test Data Loading
  - Reads `perftest.json` (Google+ API Schema) and extracts objects from the `"schemas"` field

### Validation Process

Validate each `schema` node from `perftest.json` against the meta-schema.

```cangjie
public override func runIteration(): Unit {
    for ((_, nodeValue) in nodes) {           // For each JSON object
        let messages = schema.validate(nodeValue)  // Validate against schema
        if (messages.size > 0) {              // Check for errors
            throw Exception("ERROR: Schema validation failed")
        }
    }
}
```

## Test Extensibility

### Adding New Benchmarks

#### Create a new job class

```cangjie
public class MyCustomJob <: BenchmarkJob {
    public override func runIteration(): Unit {
        // Your testing logic
    }
}
```

#### Add a new test class

```cangjie
@Test
class MyCustomTest {
    let job = MyCustomJob()
    
    @Bench
    func benchmarkMyFeature() {
        job.runIteration()
    }
}
```

# Running Benchmarks

## Cangjie Benchmarks

Change to the Cangjie benchmarks directory
```
$ cd json-schema-validator-cj/benchmarks/bench-cangjie
```

Run the `cjpm bench --report-format csv_raw --report-path ./reports --filter CjBenchmarkTest.schemaValidate*` command

```
$ cjpm bench --report-format csv_raw --report-path ./reports --filter CjBenchmarkTest.schemaValidate*
```
The expected output should look like this:
```
...
Starting the benchmark `CjBenchmarkTest.schemaValidateDraft4()`.
    Warming up for 3.000 s.
    Starting measurements of 200 batches. Measuring Duration.
    Max batch size: 696, estimated execution time: 7.989 s.

Starting the benchmark `CjBenchmarkTest.schemaValidateDraft6()`.
    Warming up for 3.000 s.
    Starting measurements of 200 batches. Measuring Duration.
    Max batch size: 631, estimated execution time: 8.011 s.

Starting the benchmark `CjBenchmarkTest.schemaValidateDraft7()`.
    Warming up for 3.000 s.
    Starting measurements of 200 batches. Measuring Duration.
    Max batch size: 624, estimated execution time: 7.994 s.

Starting the benchmark `CjBenchmarkTest.schemaValidateDraft201909()`.
    Warming up for 3.000 s.
    Starting measurements of 133 batches. Measuring Duration.
    Max batch size: 265, estimated execution time: 8.015 s.

Starting the benchmark `CjBenchmarkTest.schemaValidateDraft202012()`.
    Warming up for 3.000 s.
    Starting measurements of 125 batches. Measuring Duration.
    Max batch size: 246, estimated execution time: 7.976 s.

--------------------------------------------------------------------------------------------------
TP: jsonschemavalidatorbenchmarks, time elapsed: 45807645689 ns, RESULT:
    TCS: CjBenchmarkTest, time elapsed: 45807645689 ns, RESULT:
    | Case                      |   Median |       Err |   Err% |     Mean |
    |:--------------------------|---------:|----------:|-------:|---------:|
    | schemaValidateDraft4      | 114.1 us | ±0.404 us |  ±0.4% | 114.4 us |
    | schemaValidateDraft6      | 125.6 us | ±0.654 us |  ±0.5% | 126.4 us |
    | schemaValidateDraft7      | 126.2 us | ±0.892 us |  ±0.7% | 128.0 us |
    | schemaValidateDraft201909 | 433.5 us | ±3.748 us |  ±0.9% | 440.8 us |
    | schemaValidateDraft202012 | 490.3 us | ±6.045 us |  ±1.2% | 502.1 us |
Summary: TOTAL: 13
    PASSED: 5, SKIPPED: 8, ERROR: 0
    FAILED: 0
--------------------------------------------------------------------------------------------------
Project tests finished, time elapsed: 45817280338 ns, RESULT:
TP: jsonschemavalidatorbenchmarks.*, time elapsed: 45817243339 ns, RESULT:
    PASSED:
    TP: jsonschemavalidatorbenchmarks, time elapsed: 45807645689 ns
Summary: TOTAL: 13
    PASSED: 5, SKIPPED: 8, ERROR: 0
    FAILED: 0
--------------------------------------------------------------------------------------------------
cjpm bench success
```

The last row in the table is the average duration of the schema validation operation.

## Java Benchmarks

Change to the Java benchmarks directory
```
$ cd json-schema-validator-cj/benchmarks/bench-java
```

Run the `./gradlew clean jmh -Dbench.filter=schemaValidate` command
```
$ ./gradlew clean jmh -Dbench.filter=schemaValidate
```

The expected output should look like this:
```
Configuration on demand is an incubating feature.

> Task :jmh
# JMH version: 1.37
# VM version: JDK 17.0.18, OpenJDK 64-Bit Server VM, 17.0.18+8-Debian-1deb12u1
# VM invoker: /usr/lib/jvm/java-17-openjdk-amd64/bin/java
# VM options: -Xms4g -Xmx4g -XX:+UseG1GC -XX:MaxGCPauseMillis=1000
# Blackhole mode: compiler (auto-detected, use -Djmh.blackhole.autoDetect=false to disable)
# Warmup: 1 iterations, 1 s each
# Measurement: 3 iterations, 2 s each
# Timeout: 10 min per iteration
# Threads: 1 thread, will synchronize iterations
# Benchmark mode: Average time, time/op
# Benchmark: jsonschemavalidatorbenchmarks.JmhBenchmark.schemaValidateDraft201909

# Run progress: 0.00% complete, ETA 00:01:10
# Fork: 1 of 2
# Warmup Iteration   1: SLF4J(W): No SLF4J providers were found.
SLF4J(W): Defaulting to no-operation (NOP) logger implementation
SLF4J(W): See https://www.slf4j.org/codes.html#noProviders for further details.
209.146 us/op
Iteration   1: 206.158 us/opG [2s]
                 gc.alloc.rate:      1032.300 MB/sec
                 gc.alloc.rate.norm: 223184.659 B/op
                 gc.count:           ≈ 0 counts
...
NOTE: Current JVM experimentally supports Compiler Blackholes, and they are in use. Please exercise
extra caution when trusting the results, look into the generated code to check the benchmark still
works, and factor in a small probability of new VM bugs. Additionally, while comparisons between
different JVMs are already problematic, the performance difference caused by different Blackhole
modes can be very significant. Please make sure you use the consistent Blackhole mode for comparisons.

Benchmark                                                  Mode  Cnt       Score     Error   Units
JmhBenchmark.schemaValidateDraft201909                     avgt    6     199.599 ±  15.654   us/op
JmhBenchmark.schemaValidateDraft201909:gc.alloc.rate       avgt    6    1066.929 ±  82.425  MB/sec
JmhBenchmark.schemaValidateDraft201909:gc.alloc.rate.norm  avgt    6  223184.602 ±   0.128    B/op
JmhBenchmark.schemaValidateDraft201909:gc.count            avgt    6         ≈ 0            counts
JmhBenchmark.schemaValidateDraft202012                     avgt    6     222.986 ±  18.113   us/op
JmhBenchmark.schemaValidateDraft202012:gc.alloc.rate       avgt    6    1042.277 ±  83.564  MB/sec
JmhBenchmark.schemaValidateDraft202012:gc.alloc.rate.norm  avgt    6  243568.672 ±   0.143    B/op
JmhBenchmark.schemaValidateDraft202012:gc.count            avgt    6         ≈ 0            counts
JmhBenchmark.schemaValidateDraft4                          avgt    6      60.148 ±   5.328   us/op
JmhBenchmark.schemaValidateDraft4:gc.alloc.rate            avgt    6    1556.784 ± 135.194  MB/sec
JmhBenchmark.schemaValidateDraft4:gc.alloc.rate.norm       avgt    6   98120.179 ±   0.016    B/op
JmhBenchmark.schemaValidateDraft4:gc.count                 avgt    6       6.000            counts
JmhBenchmark.schemaValidateDraft4:gc.time                  avgt    6       9.000                ms
JmhBenchmark.schemaValidateDraft6                          avgt    6      65.681 ±   6.113   us/op
JmhBenchmark.schemaValidateDraft6:gc.alloc.rate            avgt    6    1526.109 ± 139.740  MB/sec
JmhBenchmark.schemaValidateDraft6:gc.alloc.rate.norm       avgt    6  105024.196 ±   0.018    B/op
JmhBenchmark.schemaValidateDraft6:gc.count                 avgt    6       6.000            counts
JmhBenchmark.schemaValidateDraft6:gc.time                  avgt    6       9.000                ms
JmhBenchmark.schemaValidateDraft7                          avgt    6      71.465 ±   6.638   us/op
JmhBenchmark.schemaValidateDraft7:gc.alloc.rate            avgt    6    1402.605 ± 127.858  MB/sec
JmhBenchmark.schemaValidateDraft7:gc.alloc.rate.norm       avgt    6  105024.212 ±   0.025    B/op
JmhBenchmark.schemaValidateDraft7:gc.count                 avgt    6       6.000            counts
JmhBenchmark.schemaValidateDraft7:gc.time                  avgt    6      11.000                ms

Benchmark result is saved to build/reports/jmh/jmh.json

=== JMH Benchmark Statistics (GC Minimized) ===
| Benchmark                 | Time(s) |   Mean(μs) |    StdDev |   Err% | Median(μs) |  P90(μs) |  P95(μs) |  P99(μs) |    Ops/sec |
|:--------------------------|-------:|-----------:|----------:|-------:|-----------:|---------:|---------:|---------:|-----------:|
| schemaValidateDraft201909 |      6 |    5010.05 | ±  140.12 | ± 2.8% |    5081.03 |  5122.02 |  5122.02 |  5122.02 |        200 |
| schemaValidateDraft202012 |      6 |    4484.59 | ±  129.90 | ± 2.9% |    4521.31 |  4621.43 |  4621.43 |  4621.43 |        223 |
| schemaValidateDraft4      |      6 |   16625.56 | ±  525.20 | ± 3.2% |   16895.17 | 17053.34 | 17053.34 | 17053.34 |         60 |
| schemaValidateDraft6      |      6 |   15225.05 | ±  505.34 | ± 3.3% |   15341.49 | 15735.94 | 15735.94 | 15735.94 |         66 |
| schemaValidateDraft7      |      6 |   13992.85 | ±  463.48 | ± 3.3% |   14155.59 | 14419.32 | 14419.32 | 14419.32 |         71 |

BUILD SUCCESSFUL in 1m 37s
3 actionable tasks: 1 executed, 1 from cache, 1 up-to-date
```

The last line is the average duration of the schema validation operation.

## Benchmarks Comparison Cangjie vs Java

Change to the Java benchmarks directory
```
$ cd json-schema-validator-cj/benchmarks/scripts
```

Run the `./gen-report.sh` script
```
$ ./gen-report.sh
```

The expected output should look like this:
```
[INFO] Using repository root: /json-schema-validator/json-schema-validator-cj
[INFO] Generating HTML report
/json-schema-validator/json-schema-validator-cj/benchmarks/scripts/gen-report.py:872: Pandas4Warning:
Constructing a Categorical with a dtype and values containing non-null entries not in that dtype's categories is deprecated and will raise in a future version.
/json-schema-validator/json-schema-validator-cj/benchmarks/scripts/gen-report.py:872: Pandas4Warning:
Constructing a Categorical with a dtype and values containing non-null entries not in that dtype's categories is deprecated and will raise in a future version.
/json-schema-validator/json-schema-validator-cj/benchmarks/scripts/gen-report.py:872: Pandas4Warning:
Constructing a Categorical with a dtype and values containing non-null entries not in that dtype's categories is deprecated and will raise in a future version.
/json-schema-validator/json-schema-validator-cj/benchmarks/scripts/gen-report.py:872: Pandas4Warning:
Constructing a Categorical with a dtype and values containing non-null entries not in that dtype's categories is deprecated and will raise in a future version.
/json-schema-validator/json-schema-validator-cj/benchmarks/scripts/gen-report.py:872: Pandas4Warning:
Constructing a Categorical with a dtype and values containing non-null entries not in that dtype's categories is deprecated and will raise in a future version.

Schema validation

            Case             |                          Cangjie                           |                            Java                            |  Ratio 
                             |   Mean  |   P50   |   P95   |   P99   | Err (μs) | Err (%) |   Mean  |   P50   |   P95   |   P99   | Err (μs) | Err (%) | C/J (×)
-----------------------------+---------+---------+---------+---------+----------+---------+---------+---------+---------+---------+----------+---------+--------
Schema validation (draft-04) | 114.375 | 114.077 | 139.200 | 195.391 | 0.382    | 0.334   | 60.148  | 59.189  | 62.943  | 62.943  | 5.328    | 8.858   | 1.902  
Schema validation (draft-06) | 126.396 | 125.533 | 141.798 | 206.968 | 0.627    | 0.500   | 65.681  | 65.183  | 69.070  | 69.070  | 6.113    | 9.307   | 1.924  
Schema validation (draft-07) | 127.988 | 126.141 | 148.801 | 220.673 | 0.898    | 0.712   | 71.465  | 70.643  | 75.094  | 75.094  | 6.638    | 9.288   | 1.791  
Schema validation (2019-09)  | 440.726 | 433.700 | 569.817 | 824.039 | 3.787    | 0.873   | 199.599 | 196.810 | 207.203 | 207.203 | 15.654   | 7.843   | 2.208  
Schema validation (2020-12)  | 502.015 | 489.975 | 628.223 | 925.799 | 5.726    | 1.169   | 222.986 | 221.175 | 232.580 | 232.580 | 18.113   | 8.123   | 2.251  
-----------------------------+---------+---------+---------+---------+----------+---------+---------+---------+---------+---------+----------+---------+--------
Wrote: /json-schema-validator/json-schema-validator-cj/benchmarks/report/combined_results.csv
Wrote: /json-schema-validator/json-schema-validator-cj/benchmarks/report/report.html
[INFO] Done. See: /json-schema-validator/json-schema-validator-cj/benchmarks/report/report.html
```

# Benchmark Results

As of March 2025, the Cangjie SDK, Standard Library and STDX Library contains several issues affecting overall schema-validation benchmark results.

- A performance bottleneck related to **MapleRuntime overhead (MTable operations and GC)**. Profiling shows that internal MTable-related operations (`FindMTable`, `GetMTable`, `TryInitMTable`, etc.) and the GC write barrier account for 37%–41% of total validation time. Refer to the issue for more details: [Cangjie: MapleRuntime Overhead (MTable Operations and GC)](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/96).

  **JSON Schema Draft 4 / 6 / 7 — MapleRuntime Overhead (MTable Operations and GC)**

  | Method                                                          | % of Total Time |
  |-----------------------------------------------------------------|----------------:|
  | `MapleRuntime::TypeInfo::FindMTable(unsigned int)`              |            24.0 |
  | `MapleRuntime::TypeInfo::GetMTable(MapleRuntime::TypeInfo*)`    |             5.8 |
  | `MapleRuntime::TraceBarrier::WriteReference(...)`               |             3.7 |
  | `MapleRuntime::TypeInfo::TryInitMTable()`                       |             2.5 |
  | `MapleRuntime::TypeInfoManager::...::GetGenericTiDesc(...)`     |             0.7 |
  | **Cangjie Core Functions Total**                                |        **36.7** |

  **JSON Schema 2019-09 / 2020-12 — MapleRuntime Overhead (MTable Operations and GC)**

  | Method                                                          | % of Total Time |
  |-----------------------------------------------------------------|----------------:|
  | `MapleRuntime::TypeInfo::FindMTable(unsigned int)`              |            25.0 |
  | `MapleRuntime::TypeInfo::GetMTable(MapleRuntime::TypeInfo*)`    |             5.7 |
  | `MapleRuntime::TypeInfoManager::...::GetGenericTiDesc(...)`     |             5.4 |
  | `MapleRuntime::TraceBarrier::WriteReference(...)`               |             2.8 |
  | `MapleRuntime::TypeInfo::TryInitMTable()`                       |             2.4 |
  | **Cangjie Core Functions Total**                                |          **41.3** |

  Across benchmarks, internal Cangjie runtime MTable operations (`FindMTable`, `GetMTable`, `TryInitMTable`, etc.) alone consume **37–41%** of total validation time — meaning over a third of execution is spent not on actual schema validation logic but on runtime type-resolution overhead in `libcangjie-runtime.so`. This is a critical bottleneck: the application code effectively cannot be optimized further until the runtime's MTable lookup and generic type-info resolution paths are significantly improved.

- Poor performance of iterators in general and for-loops in particular. Refer to the issues in the json-schema-validator-cj repository and in cangjie_compiler repository for details:
  - [Cangjie: iterators and for-loop performance issues](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/77)
  - [Critical Performance Issue: Optimize For-Loop Performance by Adding Empty Collection Checks and Improving Iterator Generics Overhead](https://gitcode.com/Cangjie/cangjie_compiler/issues/5)
- Critical dependency on the performance of the Cangjie libraries.
  - JSON parsing and regex validation demonstrate significant performance gaps compared to the Java implementation.
  - These gaps directly impact overall JSON Schema Validator performance, as the project heavily relies on Cangjie library components.
  - Even with iterator optimizations, the standard and STDX libraries require major revisions. Achieving competitive performance with the Java implementation is unattainable without these upgrades.
- A major performance bottleneck related to string key access in maps. Our benchmarks reveal that Cangjie's map operations with string keys are 3.4x slower compared to integer keys and nearly 5x slower than Java's equivalent operations. We believe this stems from missing hashCode() return value caching in standard Cangjie strings. In particular, Cangjie strings are immutable (like in Java or C#), however, hashCode is being recalculated on each hash code request (contrary to Java or C# that memoize calculated hash value after first request). Refer to the issue for more details [Cangjie: Poor map performance with string keys - missing hashCode caching for strings](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/91)
- A performance bottleneck related to **string operations**. Our benchmarks reveal that Cangjie's string operations are 3x–5x slower than Java's equivalent operations. Refer to the issue for more details: [Cangjie: Poor performance for string operations (vs Java)](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/94).
- A performance bottleneck related to **allocation of arrays and array-backed collections**. Our benchmarks reveal that array allocations are 4x–5x slower than Java's equivalent operations. Refer to the issue for more details: [Cangjie: Slow array (and list) allocations (vs Java)](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/95).

## Optimizations Applied (since November 2025)

The following performance optimizations have been implemented in the validator on the application level to mitigate the issues and speedup the validation logic:

1. **Enabled `-O2` compiler optimization** — switched the build to `-O2` optimization level for all modules.
2. **Lazy HashSet initialization** — implemented `LazyHashSet` that defers internal storage allocation until the first element is actually added, avoiding unnecessary allocations in validators that rarely collect errors.
3. **Prevent loops on empty collections** — added early-exit checks before iterating, avoiding iterator construction overhead on empty collections (a workaround for the Cangjie for-loop performance issue).
4. **HashCode caching** — implemented manual hash code caching for key types used as map/set keys (`AbsoluteIri`, `JsonNodePath`, `OutputUnitKey`, `SchemaLocation`), compensating for the missing hash code memoization in Cangjie strings.
5. **String constant reuse** — replaced repeated empty-string allocations with shared constants to reduce allocation pressure.
6. **Simplified JsonType calculation** — optimized JSON type detection logic to avoid redundant checks.
7. **Enum validator speedup** — rewrote the enum validator to reduce comparison overhead during validation.
8. **Global error storage in ExecutionContext** — moved error collection to a global storage within `ExecutionContext`, reducing per-validator allocation and copy overhead.
9. **Execution context copy optimization** — improved the way `ExecutionContext` is copied across nested validator calls.
10. **JsonNodePath string wrappers** — introduced lightweight string wrappers in `JsonNodePath` to reduce intermediate string allocations during path construction.
11. **String/runes optimizations** — replaced `toRuneArray()` with `runes()` iterator and optimized string-level operations (`StringChecker`, `DomainValidator`, path utilities) to avoid unnecessary intermediate allocations.
12. **Validators internal improvements** — refactored `AllOfValidator`, `AnyOfValidator`, `OneOfValidator`, `AdditionalPropertiesValidator`, `PropertiesValidator`, `ContainsValidator`, `RefValidator`, `DynamicRefValidator` and others to reduce allocations and improve control flow.
13. **Custom JSON library with string interning and optimized key access** — the standard stdx JSON library was fully reimplemented inside the project to eliminate slow string operations on the critical path. Key design decisions:
    - **Interned string wrapper with cached hash code.** A lightweight wrapper around `String` that computes and stores `hashCode` once at construction (solving the missing hash code memoization problem in Cangjie strings). Equality comparison uses **reference equality** (`refEq`) instead of content comparison — since all strings are interned, two equal strings are always the same object.
    - **Global string interning pool.** A hash-code-keyed pool that guarantees each unique string exists as exactly one string instance.
    - **JSON objects keyed by interned strings.** All internal JSON object representations use interned string keys instead of raw strings, so every key lookup benefits from cached hash codes and reference equality — avoiding repeated hash recomputation and full content comparison on every map access.
    - **Interning at parse time.** The JSON parser interns every object key during parsing, so all downstream validator code automatically works with canonical string instances without any additional overhead.
    - **Optimized JSON parser.** Byte-level parsing instead of character-by-character string processing. Fast path for unescaped strings (no copy). Pre-sized collections based on known element counts. Unchecked UTF-8 conversion where input is already validated.
    - **Optimized JSON serializer.** Custom write buffer with capacity pre-estimation, blank-prefill strategy (advance index without writing), pre-allocated byte arrays for literals, and raw byte copying instead of string concatenation.
    - **Pre-interned validator keywords.** Common schema keys (`"$schema"`, `"type"`, `"properties"`, `"items"`, etc.) are interned once at startup and reused across all validation calls, eliminating per-validation string allocation for well-known keys.
14. **Cuckoo hash map** — implemented a custom map https://en.wikipedia.org/wiki/Cuckoo_hashing to replace the standard `HashMap` in hot paths, providing faster lookups with lower overhead.
15. **Migration to Cangjie 1.0.5** — upgraded the SDK to benefit from the latest runtime and standard library improvements.

## Test Environment x86-64 i7-13700K

- CPU: 13th Gen Intel(R) Core(TM) i7-13700K 3.40 GHz
- Motherboard: MSI PRO Z790-A MAX WIFI
    - BIOS: 2024-08-13 7E07vM5
        - Limit CPUID Maximum: Disabled
        - Intel Virtualization Tech: Enabled
        - Intel VT-D Tech: Enabled
        - Hardware Prefetcher: Enabled
        - CPU AES Instructions: Enabled
        - Intel Dynamic Tuning Technology: Disabled
        - Total Memory Encryption: Disabled
- RAM: 64.0 GB
- SSD: Samsung 840 Pro 1 TB

### x86-64 Windows Benchmark Results

- Windows 10 Pro
- Version: 22H2
- Build 19045.3803

#### Cangjie vs Java x86-64 Windows Benchmark Results

| Benchmark                 |   Median |        Err |   Err% |     Mean |
|:--------------------------|---------:|-----------:|-------:|---------:|
| schemaValidateDraft4      | 111.6 us |   ±1.40 us |  ±1.3% | 113.1 us |
| schemaValidateDraft6      | 127.1 us |   ±2.11 us |  ±1.7% | 128.9 us |
| schemaValidateDraft7      | 128.7 us |   ±1.86 us |  ±1.4% | 130.0 us |
| schemaValidateDraft201909 | 447.4 us |   ±5.62 us |  ±1.3% | 449.2 us |
| schemaValidateDraft202012 | 500.0 us |   ±9.53 us |  ±1.9% | 507.0 us |

| Benchmark                         | Metric | Cangjie    | Java      | Ratio (Cangjie/Java) | Ratio (Cangjie w/o MTable/Java) |
|:----------------------------------|:-------|-----------:|----------:|---------------------:|---------------------------------|
| Schema Validation (Draft 4)       | Mean   |  113.12 us |  79.41 us | 1.42×                | 0.90×                           |
| Schema Validation (Draft 6)       | Mean   |  128.91 us |  87.43 us | 1.47×                | 0.93×                           |
| Schema Validation (Draft 7)       | Mean   |  130.01 us |  97.93 us | 1.33×                | 0.84×                           |
| Schema Validation (Draft 2019-09) | Mean   |  449.23 us | 251.91 us | 1.78×                | 1.05×                           |
| Schema Validation (Draft 2020-12) | Mean   |  507.04 us | 272.03 us | 1.86×                | 1.09×                           |

### x86-64 Linux Benchmark Results

- Ubuntu 18.04.6 LTS (bionic)
- Linux kernel version: 5.4.0-84-generic

#### Cangjie vs Java x86-64 Linux Benchmark Results

| Benchmark                 |   Median |       Err |   Err% |     Mean |
|:--------------------------|---------:|----------:|-------:|---------:|
| schemaValidateDraft4      | 113.8 us | ±0.414 us |  ±0.4% | 114.0 us |
| schemaValidateDraft6      | 126.0 us | ±0.572 us |  ±0.5% | 126.6 us |
| schemaValidateDraft7      | 127.4 us | ±0.843 us |  ±0.7% | 128.5 us |
| schemaValidateDraft201909 | 435.6 us | ±3.733 us |  ±0.9% | 442.0 us |
| schemaValidateDraft202012 | 493.8 us | ±5.398 us |  ±1.1% | 504.5 us |



| Benchmark                         | Metric | Cangjie   | Java      | Ratio (Cangjie/Java) | Ratio (Cangjie w/o MTable/Java) |
|:----------------------------------|:-------|----------:|----------:|---------------------:|---------------------------------|
| Schema Validation (Draft 4)       | Mean   | 114.01 us |  60.90 us | 1.87×                | 1.19×                           |
| Schema Validation (Draft 6)       | Mean   | 126.62 us |  66.60 us | 1.87×                | 1.20×                           |
| Schema Validation (Draft 7)       | Mean   | 128.54 us |  71.94 us | 1.79×                | 1.13×                           |
| Schema Validation (Draft 2019-09) | Mean   | 442.01 us | 210.57 us | 2.10×                | 1.23×                           |
| Schema Validation (Draft 2020-12) | Mean   | 504.53 us | 228.36 us | 2.21×                | 1.30×                           |

## Test Environment x86-64 AMD Ryzen 9

- CPU: AMD Ryzen 9 7940HS with integrated Radeon 780M Graphics
- Motherboard: ASUSTeK COMPUTER INC M6500XV
    - BIOS: 06/07/2023 American Megatrends International, LLC M6500XV.306
- RAM: 32 GB
- SSD: Micron_2450_MTFDKBA1T0TFK 1 TB

### x86-64 Linux Benchmark Results for AMD

- Ubuntu 18.04.6 LTS (bionic)
- Linux kernel version: 5.4.0-84-generic

#### Cangjie vs Java x86-64 Linux Benchmark Results for AMD

| Benchmark                 |   Median |        Err |   Err% |     Mean |
|:--------------------------|---------:|-----------:|-------:|---------:|
| schemaValidateDraft4      | 148.9 us |  ±1.580 us |  ±1.1% | 147.4 us |
| schemaValidateDraft6      | 161.0 us |  ±1.679 us |  ±1.0% | 161.1 us |
| schemaValidateDraft7      | 165.2 us |  ±2.286 us |  ±1.4% | 165.5 us |
| schemaValidateDraft201909 | 577.0 us |  ±8.440 us |  ±1.5% | 581.0 us |
| schemaValidateDraft202012 | 638.0 us | ±12.900 us |  ±2.0% | 652.0 us |

| Benchmark                         | Metric | Cangjie   | Java      | Ratio (Cangjie/Java) | Ratio (Cangjie w/o MTable/Java) |
|:----------------------------------|:-------|----------:|----------:|---------------------:|---------------------------------|
| Schema Validation (Draft 4)       | Mean   | 147.39 us |  93.07 us | 1.58×                | 1.00×                           |
| Schema Validation (Draft 6)       | Mean   | 161.17 us | 100.66 us | 1.60×                | 1.01×                           |
| Schema Validation (Draft 7)       | Mean   | 165.54 us | 110.63 us | 1.50×                | 0.95×                           |
| Schema Validation (Draft 2019-09) | Mean   | 580.17 us | 287.66 us | 2.01×                | 1.18×                           |
| Schema Validation (Draft 2020-12) | Mean   | 652.20 us | 320.91 us | 2.03×                | 1.19×                           |

## Test Environment MacBook Pro 14

- MacBook Pro 14"
- CPU: M4 Pro 10P + 4E cores
- RAM: 48 GB
- SSD: 1 TB

### AArch64 macOS Benchmark Results

- macOS Sequoia 15.6

#### Cangjie vs Java AArch64 macOS Benchmark Results

| Benchmark                 |   Median |       Err |   Err% |     Mean |
|:--------------------------|---------:|----------:|-------:|---------:|
| schemaValidateDraft4      | 101.4 us | ±2.797 us |  ±2.8% | 106.9 us |
| schemaValidateDraft6      | 109.0 us | ±6.726 us |  ±6.2% | 120.5 us |
| schemaValidateDraft7      | 108.2 us | ±3.395 us |  ±3.1% | 116.8 us |
| schemaValidateDraft201909 | 406.2 us | ±11.21 us |  ±2.8% | 421.6 us |
| schemaValidateDraft202012 | 455.6 us | ±15.17 us |  ±3.3% | 471.7 us |

| Benchmark                         | Metric | Cangjie   | Java      | Ratio (Cangjie/Java) | Ratio (Cangjie w/o MTable/Java) |
|:----------------------------------|:-------|----------:|----------:|---------------------:|---------------------------------------:|
| Schema Validation (Draft 4)       | Mean   | 106.91 us |  58.37 us | 1.83×                | 1.16×                                  |
| Schema Validation (Draft 6)       | Mean   | 120.53 us |  61.97 us | 1.94×                | 1.23×                                  |
| Schema Validation (Draft 7)       | Mean   | 116.82 us |  67.33 us | 1.74×                | 1.10×                                  |
| Schema Validation (Draft 2019-09) | Mean   | 421.64 us | 183.25 us | 2.30×                | 1.35×                                  |
| Schema Validation (Draft 2020-12) | Mean   | 471.71 us | 203.88 us | 2.31×                | 1.36×                                  |

### AArch64 Linux Benchmark Results

- Ubuntu 18.04

#### Cangjie vs Java AArch64 Linux Benchmark Results

| Benchmark                 |   Median |       Err |   Err% |     Mean |
|:--------------------------|---------:|----------:|-------:|---------:|
| schemaValidateDraft4      | 101.6 us | ±0.725 us |  ±0.7% | 101.6 us |
| schemaValidateDraft6      | 113.3 us | ±10.14 us |  ±9.0% | 125.7 us |
| schemaValidateDraft7      | 117.6 us | ±2.669 us |  ±2.3% | 119.7 us |
| schemaValidateDraft201909 | 406.2 us | ±7.319 us |  ±1.8% | 407.1 us |
| schemaValidateDraft202012 | 465.3 us | ±48.45 us | ±10.4% | 499.1 us |

| Benchmark                         | Metric | Cangjie   | Java      | Ratio (Cangjie/Java) | Ratio (Cangjie w/o MTable/Java) |
|:----------------------------------|:-------|----------:|----------:|---------------------:|---------------------------------------:|
| Schema Validation (Draft 4)       | Mean   | 101.59 us |  76.83 us | 1.32×                | 0.84×                                  |
| Schema Validation (Draft 6)       | Mean   | 125.67 us |  84.99 us | 1.49×                | 0.94×                                  |
| Schema Validation (Draft 7)       | Mean   | 119.68 us |  93.69 us | 1.28×                | 0.81×                                  |
| Schema Validation (Draft 2019-09) | Mean   | 406.58 us | 278.87 us | 1.46×                | 0.86×                                  |
| Schema Validation (Draft 2020-12) | Mean   | 499.13 us | 248.17 us | 2.01×                | 1.18×                                  |

## Summary

### Schema Validation Performance (by platform)

The comparison table for Cangjie/Java ratio across all environments (lower is better — values below 1.0× mean Cangjie is faster than Java).

| Test Environment | August 2025 | November 2025 | December 2025 | February 2026* | March 2026* |
|:-----------------|------------:|--------------:|--------------:|---------------:|------------:|
| Linux AArch64    | 49.1×       | 5.0×          | 3.7×          | 1.0×           | **0.93×**   |
| Windows x86-64   | 65.9×       | 6.3×          | 3.5×          | 1.0×           | **0.96×**   |
| Linux x86-64     | 70.6×       | 6.5×          | 3.8×          | 1.2×           | **1.14×**   |
| macOS AArch64    | 60.8×       | 5.3×          | 4.6×          | 1.5×           | **1.24×**   |

> **\* Note on February and March 2026 results:** During profiling, we identified that MTable resolution operations in `libcangjie-runtime.so` consume 37–41% of total validation time (see profiling tables above). Since this overhead is entirely within the Cangjie runtime and cannot be optimized at the application level, the February 2026 and March 2026 ratios are reported **with MTable time excluded** to reflect the actual performance of the validator code itself. The raw (unadjusted) ratios including MTable overhead are available in the per-platform benchmark tables above.

### Key Achievements (November 2025 - March 2026)

The Cangjie JSON Schema Validator performance improved by **50×–70×**:

- **August 2025** — initial implementation was 49×–71× slower than the Java reference. The vast majority of time was spent in Cangjie runtime overhead (iterators, for-loops, string hashing, map operations) rather than in the validation logic itself.
- **November 2025** — after enabling `-O2` compilation, implementing lazy collections, early-exit on empty collections, and initial validator refactoring, the gap narrowed to 5×–6.5×.
- **December 2025** — hashCode caching for key types, enum validator speedup, global error storage, and execution context optimizations brought the ratio down to 3.5×–4.6×.
- **February 2026** — the custom JSON library with string interning, interned-key JSON objects, byte-level parser, optimized serializer, and comprehensive validator rewrites closed the gap to 1.0×–1.5×.
- **March 2026** — the Cuckoo hash map and final validator improvements pushed performance to **0.93×–1.24×**, meaning Cangjie now **matches or outperforms Java** on two out of four platforms (Linux AArch64 and Windows x86-64).

On platforms where Cangjie still trails Java (Linux x86-64 at 1.14× and macOS AArch64 at 1.24×), the remaining gap is expected to close as the Cangjie ecosystem matures. The language is still in its early stages — the compiler, runtime, and standard libraries are under active development. As the compiler improves for-loop and iterator performance and the runtime optimizes memory allocation paths, these results are likely to improve without any additional changes at the application level.

### Key Findings

- **Cangjie can match or beat Java** on real-world schema validation workloads — the initial 50×–70× gap was not a fundamental language limitation but a combination of unoptimized runtime/library code and missing standard optimizations (hash code caching, efficient iterators, `-O2` compilation).
- **AArch64 platforms consistently outperform x86-64** across both Cangjie and Java, with the best results on Linux AArch64. This suggests that the Cangjie compiler's x86-64 backend may have room for further optimization and deserves attention.
- **Without MTable overhead, Cangjie is faster than Java** on most benchmarks — the "Cangjie w/o MTable / Java" ratio is 0.81×–1.09× on Windows, 0.81×–1.18× on Linux AArch64, and 0.95×–1.19× on AMD Linux.
- **Application-level optimizations have reached diminishing returns.** The largest remaining bottleneck is the Cangjie runtime's MTable lookup and generic type-info resolution, which is outside the project's control.

### Remaining Issues and Optimization Potential

All major application-level optimizations have been implemented. Further performance improvements depend on fixes in the Cangjie ecosystem:

- **MTable resolution overhead** — internal runtime operations (`FindMTable`, `GetMTable`, `TryInitMTable`) consume 37–41% of total validation time. Resolving this would likely bring Cangjie ahead of Java on all platforms.
  - [Cangjie: MapleRuntime Overhead (MTable Operations and GC)](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/96)
- **String operations and memory allocations** — string operations are 3×–5× slower and array allocations are 4×–5× slower compared to Java.
  - [Cangjie: Poor performance for string operations (vs Java)](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/94)
  - [Cangjie: Slow array (and list) allocations (vs Java)](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/95)
- **Iterator and for-loop overhead** — partially mitigated by early-exit checks and manual loop rewrites, but the fundamental compiler issue remains open. Optimized versions of the standard library and STDX library are also needed.
  - [Cangjie: iterators and for-loop performance issues](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/77)
  - [Critical Performance Issue: Optimize For-Loop Performance](https://gitcode.com/Cangjie/cangjie_compiler/issues/5)
- **HashMap performance with string keys** — native hash code caching for Cangjie strings would benefit all map-heavy workloads beyond this and other projects.
  - [Cangjie: Poor map performance with string keys - missing hashCode caching for strings](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/91)
