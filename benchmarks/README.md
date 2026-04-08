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
- [Performance Issues](#performance-issues)
  - [MapleRuntime Overhead](#mapleruntime-overhead)
  - [Java itable stub overhead](#java-itable-stub-overhead)
  - [Poor performance of iterators](#poor-performance-of-iterators)
  - [Poor performance of string operations](#poor-performance-of-string-operations)
  - [Poor performance of Array allocations](#poor-performance-of-array-allocations)
- [Performance Optimizations Applied (since November 2025)](#performance-optimizations-applied-since-november-2025)
- [Benchmark Results](#benchmark-results)
  - [Test Environment x86-64 i7-13700K](#test-environment-x86-64-i7-13700k)
    - [x86-64 Windows Benchmark Results](#x86-64-windows-benchmark-results)
    - [x86-64 Linux Benchmark Results](#x86-64-linux-benchmark-results)
  - [Test Environment x86-64 AMD Ryzen 9](#test-environment-x86-64-amd-ryzen-9)
    - [x86-64 Linux Benchmark Results for AMD](#x86-64-linux-benchmark-results-for-amd)
  - [Test Environment MacBook Pro 14](#test-environment-macbook-pro-14)
    - [AArch64 macOS Benchmark Results](#aarch64-macos-benchmark-results)
    - [AArch64 Linux Benchmark Results](#aarch64-linux-benchmark-results)
- [Summary](#summary)
  - [Runtime Overhead Comparison](#runtime-overhead-comparison)
  - [Schema Validation Performance (by platform)](#schema-validation-performance-by-platform)
  - [Key Achievements (November 2025 - March 2026)](#key-achievements-november-2025-march-2026)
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

# Performance Issues

As of March 2025, the Cangjie SDK, Standard Library and STDX Library contains several issues affecting overall schema-validation benchmark results.

## MapleRuntime Overhead

Profiling reveals that internal MTable operations (`FindMTable`, `GetMTable`, `TryInitMTable`) and GC consume **36–47%** of total validation time — over a third of execution is spent not on schema validation logic but on runtime type-resolution overhead in `libcangjie-runtime.so`. This is the dominant bottleneck: application code cannot be optimized further until the runtime's MTable dispatch and generic type-info resolution are improved. See [Cangjie: MapleRuntime Overhead (MTable Operations and GC)](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/96).

#### MapleRuntime Overhead by Category

| Draft         | MTable | GC     | Total      |
|:--------------|-------:|-------:|-----------:|
| Draft 4       | 25.07% | 11.21% | **36.28%** |
| Draft 6       | 23.88% | 11.99% | **35.87%** |
| Draft 7       | 24.15% | 12.54% | **36.69%** |
| Draft 2019-09 | 34.49% | 11.58% | **46.07%** |
| Draft 2020-12 | 35.45% | 11.24% | **46.69%** |

### Draft 4 — MapleRuntime Overhead

| Method                                                                    | % of Total Time |
|---------------------------------------------------------------------------|----------------:|
| `MapleRuntime::TypeInfo::FindMTable`                                      |            9.96 |
| `MapleRuntime::TypeInfo::GetMTable`                                       |            6.74 |
| `MapleRuntime::TypeInfo::TryInitMTable`                                   |            3.66 |
| `MapleRuntime::TypeInfoManager::GenericTiDescHashMap::GetGenericTiDesc`   |            2.53 |
| `MapleRuntime::WCollector::TraceRefField`                                 |            1.81 |
| `MapleRuntime::TraceBarrier::WriteReference`                              |            1.60 |
| `MapleRuntime::RegionBitmap::MarkBits`                                    |            1.58 |
| `MapleRuntime::TypeInfo::GetMTable@plt`                                   |            0.80 |
| `MapleRuntime::TypeInfo::FindMTable@plt`                                  |            0.70 |
| `MapleRuntime::WCollector::IsFromObject`                                  |            0.68 |
| `MapleRuntime::TypeInfo::TryInitMTable@plt`                               |            0.68 |
| `MapleRuntime::WCollector::MarkObject`                                    |            0.66 |
| `MapleRuntime::RegionInfo::MarkObject`                                    |            0.50 |
| `MapleRuntime::GCTib::ForEachBitmapWord`                                  |            0.47 |
| `MapleRuntime::RegionInfo::InitRegionInfo`                                |            0.47 |
| `MapleRuntime::WCollector::GetAndTryTagRefField`                          |            0.44 |
| `MapleRuntime::WCollector::FindToVersion`                                 |            0.31 |
| `MapleRuntime::RegionSpace::IsMarkedObject`                               |            0.31 |
| `MapleRuntime::WCollector::IsCurrentPointer`                              |            0.30 |
| `MapleRuntime::ConcurrentMarkingWork::Execute`                            |            0.30 |
| `MapleRuntime::TraceBarrier::ReadReference`                               |            0.29 |
| `MapleRuntime::RegionInfo::IsMarkedObject`                                |            0.28 |
| `MapleRuntime::WCollector::IsOldPointer`                                  |            0.24 |
| `MapleRuntime::BaseObject::ForEachRefField`                               |            0.19 |
| `MapleRuntime::CollectorProxy::GetAndTryTagRefField`                      |            0.19 |
| `MapleRuntime::BaseObject::GetSize`                                       |            0.18 |
| `MapleRuntime::WCollector::TraceObjectRefFields`                          |            0.15 |
| `MapleRuntime::RegionInfo::PrepareForwardableRegion`                      |            0.13 |
| `MapleRuntime::RegionManager::TakeRegion`                                 |            0.13 |
| **Total**                                                                 |       **36.28** |

### Draft 6 — MapleRuntime Overhead

| Method                                                                    | % of Total Time |
|---------------------------------------------------------------------------|----------------:|
| `MapleRuntime::TypeInfo::FindMTable`                                      |            9.60 |
| `MapleRuntime::TypeInfo::GetMTable`                                       |            6.24 |
| `MapleRuntime::TypeInfo::TryInitMTable`                                   |            3.50 |
| `MapleRuntime::TypeInfoManager::GenericTiDescHashMap::GetGenericTiDesc`   |            2.44 |
| `MapleRuntime::WCollector::TraceRefField`                                 |            1.85 |
| `MapleRuntime::TraceBarrier::WriteReference`                              |            1.70 |
| `MapleRuntime::RegionBitmap::MarkBits`                                    |            1.56 |
| `MapleRuntime::WCollector::IsFromObject`                                  |            0.77 |
| `MapleRuntime::TypeInfo::GetMTable@plt`                                   |            0.74 |
| `MapleRuntime::TypeInfo::FindMTable@plt`                                  |            0.68 |
| `MapleRuntime::TypeInfo::TryInitMTable@plt`                               |            0.68 |
| `MapleRuntime::WCollector::MarkObject`                                    |            0.63 |
| `MapleRuntime::RegionInfo::InitRegionInfo`                                |            0.58 |
| `MapleRuntime::RegionInfo::MarkObject`                                    |            0.51 |
| `MapleRuntime::GCTib::ForEachBitmapWord`                                  |            0.49 |
| `MapleRuntime::WCollector::GetAndTryTagRefField`                          |            0.48 |
| `MapleRuntime::WCollector::FindToVersion`                                 |            0.32 |
| `MapleRuntime::RegionSpace::IsMarkedObject`                               |            0.31 |
| `MapleRuntime::TraceBarrier::ReadReference`                               |            0.30 |
| `MapleRuntime::RegionInfo::IsMarkedObject`                                |            0.29 |
| `MapleRuntime::WCollector::IsCurrentPointer`                              |            0.28 |
| `MapleRuntime::ConcurrentMarkingWork::Execute`                            |            0.26 |
| `MapleRuntime::WCollector::IsOldPointer`                                  |            0.24 |
| `MapleRuntime::CollectorProxy::GetAndTryTagRefField`                      |            0.23 |
| `MapleRuntime::BaseObject::GetSize`                                       |            0.20 |
| `MapleRuntime::BaseObject::ForEachRefField`                               |            0.18 |
| `MapleRuntime::RegionManager::TakeRegion`                                 |            0.17 |
| `MapleRuntime::WCollector::TraceObjectRefFields`                          |            0.16 |
| `MapleRuntime::Heap::GetHeap`                                             |            0.13 |
| `MapleRuntime::RegionInfo::PrepareForwardableRegion`                      |            0.13 |
| `MapleRuntime::ThreadLocal::GetThreadLocalData`                           |            0.11 |
| `MapleRuntime::RegionInfo::DispelGhostFromRegion`                         |            0.11 |
| **Total**                                                                 |       **35.87** |

### Draft 7 — MapleRuntime Overhead

| Method                                                                    | % of Total Time |
|---------------------------------------------------------------------------|----------------:|
| `MapleRuntime::TypeInfo::FindMTable`                                      |            9.48 |
| `MapleRuntime::TypeInfo::GetMTable`                                       |            6.27 |
| `MapleRuntime::TypeInfo::TryInitMTable`                                   |            3.55 |
| `MapleRuntime::TypeInfoManager::GenericTiDescHashMap::GetGenericTiDesc`   |            2.67 |
| `MapleRuntime::WCollector::TraceRefField`                                 |            1.87 |
| `MapleRuntime::TraceBarrier::WriteReference`                              |            1.72 |
| `MapleRuntime::RegionBitmap::MarkBits`                                    |            1.51 |
| `MapleRuntime::TypeInfo::GetMTable@plt`                                   |            0.81 |
| `MapleRuntime::WCollector::IsFromObject`                                  |            0.79 |
| `MapleRuntime::TypeInfo::FindMTable@plt`                                  |            0.69 |
| `MapleRuntime::TypeInfo::TryInitMTable@plt`                               |            0.68 |
| `MapleRuntime::WCollector::MarkObject`                                    |            0.66 |
| `MapleRuntime::RegionInfo::InitRegionInfo`                                |            0.57 |
| `MapleRuntime::GCTib::ForEachBitmapWord`                                  |            0.50 |
| `MapleRuntime::WCollector::GetAndTryTagRefField`                          |            0.49 |
| `MapleRuntime::RegionInfo::MarkObject`                                    |            0.48 |
| `MapleRuntime::TraceBarrier::ReadReference`                               |            0.42 |
| `MapleRuntime::WCollector::IsCurrentPointer`                              |            0.34 |
| `MapleRuntime::WCollector::FindToVersion`                                 |            0.33 |
| `MapleRuntime::RegionSpace::IsMarkedObject`                               |            0.32 |
| `MapleRuntime::RegionInfo::IsMarkedObject`                                |            0.29 |
| `MapleRuntime::ConcurrentMarkingWork::Execute`                            |            0.28 |
| `MapleRuntime::WCollector::IsOldPointer`                                  |            0.28 |
| `MapleRuntime::CollectorProxy::GetAndTryTagRefField`                      |            0.21 |
| `MapleRuntime::WCollector::TraceObjectRefFields`                          |            0.20 |
| `MapleRuntime::BaseObject::GetSize`                                       |            0.20 |
| `MapleRuntime::BaseObject::ForEachRefField`                               |            0.19 |
| `MapleRuntime::RegionManager::TakeRegion`                                 |            0.16 |
| `MapleRuntime::Heap::GetHeap`                                             |            0.14 |
| `MapleRuntime::RegionInfo::PrepareForwardableRegion`                      |            0.13 |
| `MapleRuntime::CollectorProxy::IsCurrentPointer`                          |            0.12 |
| `MapleRuntime::MarkStack::pop_back`                                       |            0.12 |
| `MapleRuntime::ThreadLocal::GetThreadLocalData`                           |            0.11 |
| `MapleRuntime::RegionInfo::DispelGhostFromRegion`                         |            0.11 |
| **Total**                                                                 |       **36.69** |

### Draft 2019-09 — MapleRuntime Overhead

| Method                                                                    | % of Total Time |
|---------------------------------------------------------------------------|----------------:|
| `MapleRuntime::TypeInfo::FindMTable`                                      |           14.98 |
| `MapleRuntime::TypeInfo::GetMTable`                                       |            9.17 |
| `MapleRuntime::TypeInfo::TryInitMTable`                                   |            5.32 |
| `MapleRuntime::WCollector::TraceRefField`                                 |            2.19 |
| `MapleRuntime::TypeInfoManager::GenericTiDescHashMap::GetGenericTiDesc`   |            1.87 |
| `MapleRuntime::RegionBitmap::MarkBits`                                    |            1.70 |
| `MapleRuntime::TypeInfo::GetMTable@plt`                                   |            1.09 |
| `MapleRuntime::TypeInfo::FindMTable@plt`                                  |            1.03 |
| `MapleRuntime::TypeInfo::TryInitMTable@plt`                               |            1.03 |
| `MapleRuntime::TraceBarrier::WriteReference`                              |            0.89 |
| `MapleRuntime::WCollector::IsFromObject`                                  |            0.65 |
| `MapleRuntime::WCollector::MarkObject`                                    |            0.63 |
| `MapleRuntime::GCTib::ForEachBitmapWord`                                  |            0.61 |
| `MapleRuntime::TraceBarrier::ReadReference`                               |            0.59 |
| `MapleRuntime::RegionInfo::MarkObject`                                    |            0.53 |
| `MapleRuntime::WCollector::IsCurrentPointer`                              |            0.46 |
| `MapleRuntime::WCollector::GetAndTryTagRefField`                          |            0.40 |
| `MapleRuntime::WCollector::FindToVersion`                                 |            0.37 |
| `MapleRuntime::RegionSpace::IsMarkedObject`                               |            0.35 |
| `MapleRuntime::RegionInfo::IsMarkedObject`                                |            0.34 |
| `MapleRuntime::ConcurrentMarkingWork::Execute`                            |            0.31 |
| `MapleRuntime::WCollector::IsOldPointer`                                  |            0.24 |
| `MapleRuntime::WCollector::TraceObjectRefFields`                          |            0.19 |
| `MapleRuntime::BaseObject::ForEachRefField`                               |            0.19 |
| `MapleRuntime::CollectorProxy::IsCurrentPointer`                          |            0.19 |
| `MapleRuntime::Heap::GetHeap`                                             |            0.18 |
| `MapleRuntime::BaseObject::GetSize`                                       |            0.18 |
| `MapleRuntime::RegionInfo::InitRegionInfo`                                |            0.16 |
| `MapleRuntime::CollectorProxy::GetAndTryTagRefField`                      |            0.12 |
| `MapleRuntime::Heap::GetHeap@plt`                                         |            0.11 |
| **Total**                                                                 |       **46.07** |

### Draft 2020-12 — MapleRuntime Overhead

| Method                                                                    | % of Total Time |
|---------------------------------------------------------------------------|----------------:|
| `MapleRuntime::TypeInfo::FindMTable`                                      |           15.25 |
| `MapleRuntime::TypeInfo::GetMTable`                                       |            9.58 |
| `MapleRuntime::TypeInfo::TryInitMTable`                                   |            5.55 |
| `MapleRuntime::WCollector::TraceRefField`                                 |            2.12 |
| `MapleRuntime::TypeInfoManager::GenericTiDescHashMap::GetGenericTiDesc`   |            1.85 |
| `MapleRuntime::RegionBitmap::MarkBits`                                    |            1.57 |
| `MapleRuntime::TypeInfo::GetMTable@plt`                                   |            1.18 |
| `MapleRuntime::TypeInfo::TryInitMTable@plt`                               |            1.02 |
| `MapleRuntime::TypeInfo::FindMTable@plt`                                  |            1.02 |
| `MapleRuntime::TraceBarrier::WriteReference`                              |            0.79 |
| `MapleRuntime::TraceBarrier::ReadReference`                               |            0.69 |
| `MapleRuntime::WCollector::IsFromObject`                                  |            0.64 |
| `MapleRuntime::WCollector::MarkObject`                                    |            0.63 |
| `MapleRuntime::GCTib::ForEachBitmapWord`                                  |            0.57 |
| `MapleRuntime::RegionInfo::MarkObject`                                    |            0.51 |
| `MapleRuntime::WCollector::IsCurrentPointer`                              |            0.43 |
| `MapleRuntime::WCollector::GetAndTryTagRefField`                          |            0.40 |
| `MapleRuntime::WCollector::FindToVersion`                                 |            0.37 |
| `MapleRuntime::RegionSpace::IsMarkedObject`                               |            0.36 |
| `MapleRuntime::RegionInfo::IsMarkedObject`                                |            0.33 |
| `MapleRuntime::ConcurrentMarkingWork::Execute`                            |            0.27 |
| `MapleRuntime::WCollector::IsOldPointer`                                  |            0.27 |
| `MapleRuntime::BaseObject::ForEachRefField`                               |            0.21 |
| `MapleRuntime::CollectorProxy::IsCurrentPointer`                          |            0.19 |
| `MapleRuntime::Heap::GetHeap`                                             |            0.19 |
| `MapleRuntime::WCollector::TraceObjectRefFields`                          |            0.18 |
| `MapleRuntime::BaseObject::GetSize`                                       |            0.18 |
| `MapleRuntime::RegionInfo::InitRegionInfo`                                |            0.14 |
| `MapleRuntime::CollectorProxy::GetAndTryTagRefField`                      |            0.10 |
| `MapleRuntime::Heap::GetHeap@plt`                                         |            0.10 |
| **Total**                                                                 |       **46.69** |

## Java itable stub overhead

Profiling with [async-profiler](https://github.com/async-profiler/async-profiler) reveals that JVM `itable stub` (interface method dispatch) consumes **8–16%** of total validation time. This is the Java equivalent of Cangjie's MTable overhead — the cost of resolving virtual/interface method calls at runtime.

#### Java Runtime Overhead by Category

| Draft         | itable | GC (G1) | Total      |
|:--------------|-------:|--------:|-----------:|
| Draft 4       | 11.27% |   0.14% | **11.41%** |
| Draft 6       |  9.43% |   0.12% |  **9.55%** |
| Draft 7       |  8.21% |   0.11% |  **8.32%** |
| Draft 2019-09 | 14.98% |   0.27% | **15.25%** |
| Draft 2020-12 | 15.21% |   0.29% | **15.50%** |

### Draft 4 — Java Runtime Overhead

| Method                                                                   | % of Total Time |
|--------------------------------------------------------------------------|----------------:|
| `itable stub`                                                            |           11.27 |
| `G1ParScanThreadState::trim_queue_to_threshold`                          |            0.07 |
| `G1ParScanThreadState::steal_and_trim_queue`                             |            0.02 |
| `void G1ScanEvacuatedObjClosure::do_oop_work<narrowOop>`                 |            0.01 |
| `G1MergeHeapRootsTask::G1MergeCardSetClosure::do_heap_region`            |            0.01 |
| `void OopOopIterateBackwardsDispatch<G1ScanEvacuatedObjClosure>::Tab...` |            0.01 |
| `G1ScanCollectionSetRegionClosure::do_heap_region`                       |            0.01 |
| `G1FromCardCache::clear`                                                 |            0.01 |
| `G1RemSetScanState::G1ClearCardTableTask::do_work`                       |            0.00 |
| `G1YoungRemSetSamplingClosure::do_heap_region`                           |            0.00 |
| `void G1ScanCardClosure::do_oop_work<narrowOop>`                         |            0.00 |
| `G1CodeRootSet::contains`                                                |            0.00 |
| `void WeakProcessor::Task::work<G1STWIsAliveClosure, G1KeepAliveClos...` |            0.00 |
| `G1CollectionSet::iterate_part_from`                                     |            0.00 |
| `G1RebuildFreeListTask::work`                                            |            0.00 |
| `G1ParScanThreadState::copy_to_survivor_space`                           |            0.00 |
| `G1Policy::preventive_collection_required`                               |            0.00 |
| `G1ParScanThreadState::flush`                                            |            0.00 |
| `AccessInternal::PostRuntimeDispatch<G1BarrierSet::AccessBarrier<397...` |            0.00 |
| `G1CollectionSet::add_eden_region`                                       |            0.00 |
| `G1ParCopyClosure<(G1Barrier)1, false>::do_oop`                          |            0.00 |
| `AccessInternal::PostRuntimeDispatch<G1BarrierSet::AccessBarrier<598...` |            0.00 |
| `G1CollectedHeap::allocate_new_tlab`                                     |            0.00 |
| `G1Allocator::unsafe_max_tlab_alloc`                                     |            0.00 |
| `void OopOopIterateBackwardsDispatch<G1ScanEvacuatedObjClosure>::Tab...` |            0.00 |
| `G1MergeHeapRootsTask::work`                                             |            0.00 |
| `G1CodeRootSet::nmethods_do`                                             |            0.00 |
| `VM_G1CollectForAllocation::doit`                                        |            0.00 |
| `void OopOopIterateBoundedDispatch<G1ScanCardClosure>::Table::oop_oo...` |            0.00 |
| `G1PostEvacuateCollectionSetCleanupTask2::FreeCollectionSetTask::do_...` |            0.00 |
| `G1PrepareEvacuationTask::G1PrepareRegionsClosure::do_heap_region`       |            0.00 |
| `G1PostEvacuateCollectionSetCleanupTask2::RedirtyLoggedCardsTask::do...` |            0.00 |
| `G1GCPhaseTimes::phase_name`                                             |            0.00 |
| `G1Analytics::predict_scan_card_num`                                     |            0.00 |
| `G1GCPhaseTimes::record_or_add_thread_work_item`                         |            0.00 |
| `G1Analytics::predict_card_merge_time_ms`                                |            0.00 |
| `G1CardTable::g1_mark_as_young`                                          |            0.00 |
| `G1SurvivorRegions::length`                                              |            0.00 |
| **Total**                                                                |       **11.41** |

### Draft 6 — Java Runtime Overhead

| Method                                                                   | % of Total Time |
|--------------------------------------------------------------------------|----------------:|
| `itable stub`                                                            |            9.43 |
| `G1ParScanThreadState::trim_queue_to_threshold`                          |            0.06 |
| `G1ParScanThreadState::steal_and_trim_queue`                             |            0.02 |
| `void G1ScanEvacuatedObjClosure::do_oop_work<narrowOop>`                 |            0.01 |
| `void OopOopIterateBackwardsDispatch<G1ScanEvacuatedObjClosure>::Tab...` |            0.01 |
| `G1MergeHeapRootsTask::G1MergeCardSetClosure::do_heap_region`            |            0.01 |
| `G1FromCardCache::clear`                                                 |            0.01 |
| `G1ScanCollectionSetRegionClosure::do_heap_region`                       |            0.00 |
| `G1CollectionSet::iterate_part_from`                                     |            0.00 |
| `void G1ScanCardClosure::do_oop_work<narrowOop>`                         |            0.00 |
| `G1SurvivorRegions::length`                                              |            0.00 |
| `G1CodeRootSet::contains`                                                |            0.00 |
| `G1CollectedHeap::attempt_allocation_slow`                               |            0.00 |
| `G1Allocator::unsafe_max_tlab_alloc`                                     |            0.00 |
| `void OopOopIterateBackwardsDispatch<G1ScanEvacuatedObjClosure>::Tab...` |            0.00 |
| `G1MergeHeapRootsTask::work`                                             |            0.00 |
| `G1RemSetScanState::G1ClearCardTableTask::do_work`                       |            0.00 |
| `G1ParCopyClosure<(G1Barrier)1, false>::do_oop`                          |            0.00 |
| `G1RebuildFreeListTask::work`                                            |            0.00 |
| `void WeakProcessor::Task::work<G1STWIsAliveClosure, G1KeepAliveClos...` |            0.00 |
| `G1YoungRemSetSamplingClosure::do_heap_region`                           |            0.00 |
| `G1Policy::predict_region_non_copy_time_ms`                              |            0.00 |
| `G1CollectedHeap::allocate_new_tlab`                                     |            0.00 |
| `G1Policy::preventive_collection_required`                               |            0.00 |
| `G1CodeBlobClosure::do_code_blob`                                        |            0.00 |
| `G1Allocator::survivor_attempt_allocation`                               |            0.00 |
| `G1ScanHRForRegionClosure::scan_heap_roots`                              |            0.00 |
| `G1EvacuateRegionsTask::end_work`                                        |            0.00 |
| **Total**                                                                |        **9.55** |

### Draft 7 — Java Runtime Overhead

| Method                                                                   | % of Total Time |
|--------------------------------------------------------------------------|----------------:|
| `itable stub`                                                            |            8.21 |
| `G1ParScanThreadState::trim_queue_to_threshold`                          |            0.07 |
| `G1ParScanThreadState::steal_and_trim_queue`                             |            0.02 |
| `void G1ScanEvacuatedObjClosure::do_oop_work<narrowOop>`                 |            0.01 |
| `G1MergeHeapRootsTask::G1MergeCardSetClosure::do_heap_region`            |            0.01 |
| `G1ScanCollectionSetRegionClosure::do_heap_region`                       |            0.00 |
| `void OopOopIterateBackwardsDispatch<G1ScanEvacuatedObjClosure>::Tab...` |            0.00 |
| `G1FromCardCache::clear`                                                 |            0.00 |
| `void WeakProcessor::Task::work<G1STWIsAliveClosure, G1KeepAliveClos...` |            0.00 |
| `G1RemSetScanState::G1ClearCardTableTask::do_work`                       |            0.00 |
| `void G1ScanCardClosure::do_oop_work<narrowOop>`                         |            0.00 |
| `G1ParScanThreadState::copy_to_survivor_space`                           |            0.00 |
| `G1RemSet::prepare_region_for_scan`                                      |            0.00 |
| `G1BlockOffsetTablePart::zero_bottom_entry_raw`                          |            0.00 |
| `G1CodeBlobClosure::do_code_blob`                                        |            0.00 |
| `void OopOopIterateBackwardsDispatch<G1ScanEvacuatedObjClosure>::Tab...` |            0.00 |
| `G1PrepareEvacuationTask::work`                                          |            0.00 |
| `G1ParCopyClosure<(G1Barrier)2, false>::do_oop`                          |            0.00 |
| `G1RebuildFreeListTask::work`                                            |            0.00 |
| `G1Analytics::predict_scan_card_num`                                     |            0.00 |
| `G1SurvivorRegions::length`                                              |            0.00 |
| `G1ParCopyClosure<(G1Barrier)1, false>::do_oop`                          |            0.00 |
| `G1CollectedHeap::attempt_allocation_slow`                               |            0.00 |
| `AccessInternal::PostRuntimeDispatch<G1BarrierSet::AccessBarrier<286...` |            0.00 |
| `void OopOopIterateBackwardsDispatch<G1ScanEvacuatedObjClosure>::Tab...` |            0.00 |
| `G1Policy::predict_region_non_copy_time_ms`                              |            0.00 |
| `G1ScanHRForRegionClosure::scan_heap_roots`                              |            0.00 |
| `G1ParCopyClosure<(G1Barrier)0, false>::do_oop`                          |            0.00 |
| `G1GCPhaseTimes::record_or_add_thread_work_item`                         |            0.00 |
| **Total**                                                                |        **8.32** |

### Draft 2019-09 — Java Runtime Overhead

| Method                                                                   | % of Total Time |
|--------------------------------------------------------------------------|----------------:|
| `itable stub`                                                            |           14.98 |
| `G1ParScanThreadState::trim_queue_to_threshold`                          |            0.14 |
| `void G1ScanEvacuatedObjClosure::do_oop_work<narrowOop>`                 |            0.04 |
| `G1ParScanThreadState::steal_and_trim_queue`                             |            0.03 |
| `void OopOopIterateBackwardsDispatch<G1ScanEvacuatedObjClosure>::Tab...` |            0.02 |
| `G1FromCardCache::clear`                                                 |            0.01 |
| `G1ScanCollectionSetRegionClosure::do_heap_region`                       |            0.01 |
| `G1MergeHeapRootsTask::G1MergeCardSetClosure::do_heap_region`            |            0.01 |
| `void OopOopIterateBackwardsDispatch<G1ScanEvacuatedObjClosure>::Tab...` |            0.01 |
| `G1RemSetScanState::G1ClearCardTableTask::do_work`                       |            0.00 |
| `G1RemSet::prepare_region_for_scan`                                      |            0.00 |
| `void WeakProcessor::Task::work<G1STWIsAliveClosure, G1KeepAliveClos...` |            0.00 |
| `G1Policy::preventive_collection_required`                               |            0.00 |
| `G1NUMA::index_of_current_thread`                                        |            0.00 |
| `G1ParCopyClosure<(G1Barrier)2, false>::do_oop`                          |            0.00 |
| `G1YoungRemSetSamplingClosure::do_heap_region`                           |            0.00 |
| `G1HotCardCache::drain`                                                  |            0.00 |
| `void G1ScanCardClosure::do_oop_work<narrowOop>`                         |            0.00 |
| `G1CollectionSet::iterate_part_from`                                     |            0.00 |
| `G1RebuildFreeListTask::work`                                            |            0.00 |
| `G1ParScanThreadState::copy_to_survivor_space`                           |            0.00 |
| `G1ParCopyClosure<(G1Barrier)1, false>::do_oop`                          |            0.00 |
| `G1CodeRootSet::contains`                                                |            0.00 |
| `G1PrepareEvacuationTask::G1PrepareRegionsClosure::do_heap_region`       |            0.00 |
| `G1ServiceThread::schedule`                                              |            0.00 |
| `G1EvacPhaseWithTrimTimeTracker::~G1EvacPhaseWithTrimTimeTracker`        |            0.00 |
| `G1ScanHRForRegionClosure::scan_heap_roots`                              |            0.00 |
| `AccessInternal::PostRuntimeDispatch<G1BarrierSet::AccessBarrier<286...` |            0.00 |
| `G1AllocRegion::new_alloc_region_and_allocate`                           |            0.00 |
| **Total**                                                                |       **15.25** |

### Draft 2020-12 — Java Runtime Overhead

| Method                                                                   | % of Total Time |
|--------------------------------------------------------------------------|----------------:|
| `itable stub`                                                            |           15.21 |
| `G1ParScanThreadState::trim_queue_to_threshold`                          |            0.17 |
| `G1ParScanThreadState::steal_and_trim_queue`                             |            0.04 |
| `void G1ScanEvacuatedObjClosure::do_oop_work<narrowOop>`                 |            0.03 |
| `G1FromCardCache::clear`                                                 |            0.01 |
| `G1MergeHeapRootsTask::G1MergeCardSetClosure::do_heap_region`            |            0.01 |
| `void OopOopIterateBackwardsDispatch<G1ScanEvacuatedObjClosure>::Tab...` |            0.01 |
| `void G1ScanCardClosure::do_oop_work<narrowOop>`                         |            0.01 |
| `G1ScanCollectionSetRegionClosure::do_heap_region`                       |            0.01 |
| `G1ParScanThreadState::copy_to_survivor_space`                           |            0.00 |
| `G1YoungRemSetSamplingClosure::do_heap_region`                           |            0.00 |
| `G1RemSetScanState::G1ClearCardTableTask::do_work`                       |            0.00 |
| `G1SurvRateGroup::record_surviving_words`                                |            0.00 |
| `G1ScanHRForRegionClosure::scan_heap_roots`                              |            0.00 |
| `G1CodeRootSetTable::add`                                                |            0.00 |
| `AccessInternal::PostRuntimeDispatch<G1BarrierSet::AccessBarrier<598...` |            0.00 |
| `G1SurvivorRegions::length`                                              |            0.00 |
| `G1ParCopyClosure<(G1Barrier)1, false>::do_oop`                          |            0.00 |
| `void OopOopIterateBackwardsDispatch<G1ScanEvacuatedObjClosure>::Tab...` |            0.00 |
| `void OopOopIterateDispatch<G1ScanCardClosure>::Table::oop_oop_itera...` |            0.00 |
| `G1CodeRootSet::nmethods_do`                                             |            0.00 |
| `G1Policy::phase_times`                                                  |            0.00 |
| `void OopOopIterateDispatch<G1ScanCardClosure>::Table::oop_oop_itera...` |            0.00 |
| `G1RemSet::prepare_region_for_scan`                                      |            0.00 |
| `void WeakProcessor::Task::work<G1STWIsAliveClosure, G1KeepAliveClos...` |            0.00 |
| `G1ParScanThreadState::flush`                                            |            0.00 |
| `G1Analytics::predict_scan_card_num`                                     |            0.00 |
| `G1Allocator::unsafe_max_tlab_alloc`                                     |            0.00 |
| `G1CollectedHeap::attempt_allocation_slow`                               |            0.00 |
| `G1GCPhaseTimes::phase_name`                                             |            0.00 |
| `G1NUMA::index_of_current_thread`                                        |            0.00 |
| `G1CardTable::is_in_young`                                               |            0.00 |
| `G1Analytics::predict_card_merge_time_ms`                                |            0.00 |
| **Total**                                                                |       **15.50** |

## Poor performance of iterators

- Poor performance of iterators in general and for-loops in particular. Refer to the issues in the json-schema-validator-cj repository and in cangjie_compiler repository for details:
  - [Cangjie: iterators and for-loop performance issues](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/77)
  - [Critical Performance Issue: Optimize For-Loop Performance by Adding Empty Collection Checks and Improving Iterator Generics Overhead](https://gitcode.com/Cangjie/cangjie_compiler/issues/5)
- Critical dependency on the performance of the Cangjie libraries.
  - JSON parsing and regex validation demonstrate significant performance gaps compared to the Java implementation.
  - These gaps directly impact overall JSON Schema Validator performance, as the project heavily relies on Cangjie library components.
  - Even with iterator optimizations, the standard and STDX libraries require major revisions. Achieving competitive performance with the Java implementation is unattainable without these upgrades.

## Poor performance of string operations

- A major performance bottleneck related to string key access in maps. Our benchmarks reveal that Cangjie's map operations with string keys are 3.4x slower compared to integer keys and nearly 5x slower than Java's equivalent operations. We believe this stems from missing hashCode() return value caching in standard Cangjie strings. In particular, Cangjie strings are immutable (like in Java or C#), however, hashCode is being recalculated on each hash code request (contrary to Java or C# that memoize calculated hash value after first request). Refer to the issue for more details [Cangjie: Poor map performance with string keys - missing hashCode caching for strings](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/91)
- A performance bottleneck related to **string operations**. Our benchmarks reveal that Cangjie's string operations are 3x–5x slower than Java's equivalent operations. Refer to the issue for more details: [Cangjie: Poor performance for string operations (vs Java)](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/94).

## Poor performance of Array allocations

A performance bottleneck related to **allocation of arrays and array-backed collections**. Our benchmarks reveal that array allocations are 4x–5x slower than Java's equivalent operations. Refer to the issue for more details: [Cangjie: Slow array (and list) allocations (vs Java)](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/95).

# Performance Optimizations Applied (since November 2025)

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

# Benchmark Results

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
| schemaValidateDraft4      | 93.16 us |  ±0.624 us |  ±0.7% | 93.51 us |
| schemaValidateDraft6      | 99.68 us |  ±1.064 us |  ±1.1% | 100.5 us |
| schemaValidateDraft7      | 101.5 us |  ±1.397 us |  ±1.4% | 102.8 us |
| schemaValidateDraft201909 | 334.7 us |  ±3.623 us |  ±1.1% | 335.1 us |
| schemaValidateDraft202012 | 370.9 us |  ±6.012 us |  ±1.6% | 378.8 us |

| Benchmark                         | Metric | Cangjie   | Java      | Cangjie w/o overhead | Java w/o overhead | Ratio             | Ratio w/o overhead |
|:----------------------------------|:-------|----------:|----------:|---------------------:|------------------:|------------------:|-------------------:|
| Schema Validation (Draft 4)       | Mean   |  93.51 us |  79.41 us |             59.81 us |          70.35 us |             1.18× |              0.85× |
| Schema Validation (Draft 6)       | Mean   | 100.50 us |  87.43 us |             64.06 us |          79.08 us |             1.15× |              0.81× |
| Schema Validation (Draft 7)       | Mean   | 102.80 us |  97.93 us |             64.87 us |          89.78 us |             1.05× |              0.72× |
| Schema Validation (Draft 2019-09) | Mean   | 335.10 us | 251.91 us |            182.26 us |         213.49 us |             1.33× |              0.85× |
| Schema Validation (Draft 2020-12) | Mean   | 378.80 us | 272.03 us |            203.30 us |         229.87 us |             1.39× |              0.88× |
|                                   |        |           |           |                      |                   | **Average 1.22×** |  **Average 0.82×** |

### x86-64 Linux Benchmark Results

- Ubuntu 18.04.6 LTS (bionic)
- Linux kernel version: 5.4.0-84-generic

#### Cangjie vs Java x86-64 Linux Benchmark Results

| Benchmark                 |   Median |       Err |   Err% |     Mean |
|:--------------------------|---------:|----------:|-------:|---------:|
| schemaValidateDraft4      | 88.39 us | ±0.379 us |  ±0.4% | 88.02 us |
| schemaValidateDraft6      | 91.73 us | ±0.548 us |  ±0.6% | 91.76 us |
| schemaValidateDraft7      | 93.75 us | ±0.650 us |  ±0.7% | 93.85 us |
| schemaValidateDraft201909 | 307.0 us | ±2.666 us |  ±0.9% | 306.6 us |
| schemaValidateDraft202012 | 341.6 us | ±4.108 us |  ±1.2% | 345.2 us |

| Benchmark                         | Metric | Cangjie   | Java      | Cangjie w/o overhead | Java w/o overhead | Ratio             | Ratio w/o overhead |
|:----------------------------------|:-------|----------:|----------:|---------------------:|------------------:|------------------:|-------------------:|
| Schema Validation (Draft 4)       | Mean   |  88.02 us |  60.90 us |             56.30 us |          53.95 us |             1.45× |              1.04× |
| Schema Validation (Draft 6)       | Mean   |  91.76 us |  66.60 us |             58.49 us |          60.24 us |             1.38× |              0.97× |
| Schema Validation (Draft 7)       | Mean   |  93.85 us |  71.94 us |             59.22 us |          65.95 us |             1.30× |              0.90× |
| Schema Validation (Draft 2019-09) | Mean   | 306.60 us | 210.57 us |            166.76 us |         178.46 us |             1.46× |              0.93× |
| Schema Validation (Draft 2020-12) | Mean   | 345.20 us | 228.36 us |            185.27 us |         192.96 us |             1.51× |              0.96× |
|                                   |        |           |           |                      |                   | **Average 1.42×** |  **Average 0.96×** |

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

| Benchmark                 |   Median |       Err |   Err% |     Mean |
|:--------------------------|---------:|----------:|-------:|---------:|
| schemaValidateDraft4      | 105.1 us | ±1.203 us |  ±1.1% | 105.6 us |
| schemaValidateDraft6      | 109.7 us | ±1.065 us |  ±1.0% | 107.6 us |
| schemaValidateDraft7      | 111.8 us | ±1.258 us |  ±1.1% | 109.9 us |
| schemaValidateDraft201909 | 372.7 us | ±5.130 us |  ±1.4% | 371.4 us |
| schemaValidateDraft202012 | 410.8 us | ±6.536 us |  ±1.6% | 416.4 us |

| Benchmark                         | Metric | Cangjie   | Java      | Cangjie w/o overhead | Java w/o overhead | Ratio             | Ratio w/o overhead |
|:----------------------------------|:-------|----------:|----------:|---------------------:|------------------:|------------------:|-------------------:|
| Schema Validation (Draft 4)       | Mean   | 105.60 us |  93.07 us |             67.54 us |          82.45 us |             1.13× |              0.82× |
| Schema Validation (Draft 6)       | Mean   | 107.60 us | 100.66 us |             68.58 us |          91.05 us |             1.07× |              0.75× |
| Schema Validation (Draft 7)       | Mean   | 109.90 us | 110.63 us |             69.35 us |         101.43 us |             0.99× |              0.68× |
| Schema Validation (Draft 2019-09) | Mean   | 371.40 us | 287.66 us |            202.00 us |         243.79 us |             1.29× |              0.83× |
| Schema Validation (Draft 2020-12) | Mean   | 416.40 us | 320.91 us |            223.48 us |         271.17 us |             1.30× |              0.82× |
|                                   |        |           |           |                      |                   | **Average 1.16×** |  **Average 0.78×** |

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
| schemaValidateDraft4      | 85.63 us | ±2.559 us |  ±3.0% | 93.38 us |
| schemaValidateDraft6      | 88.12 us | ±2.609 us |  ±3.0% | 94.57 us |
| schemaValidateDraft7      | 87.37 us | ±2.998 us |  ±3.4% | 97.43 us |
| schemaValidateDraft201909 | 319.9 us | ±8.690 us |  ±2.7% | 326.2 us |
| schemaValidateDraft202012 | 357.2 us | ±9.145 us |  ±2.6% | 372.4 us |

| Benchmark                         | Metric | Cangjie   | Java      | Cangjie w/o overhead | Java w/o overhead | Ratio             | Ratio w/o overhead |
|:----------------------------------|:-------|----------:|----------:|---------------------:|------------------:|------------------:|-------------------:|
| Schema Validation (Draft 4)       | Mean   |  93.38 us |  58.37 us |             59.73 us |          51.71 us |             1.60× |              1.16× |
| Schema Validation (Draft 6)       | Mean   |  94.57 us |  61.97 us |             60.28 us |          56.05 us |             1.53× |              1.08× |
| Schema Validation (Draft 7)       | Mean   |  97.43 us |  67.33 us |             61.48 us |          61.73 us |             1.45× |              1.00× |
| Schema Validation (Draft 2019-09) | Mean   | 326.20 us | 183.25 us |            177.42 us |         155.30 us |             1.78× |              1.14× |
| Schema Validation (Draft 2020-12) | Mean   | 372.40 us | 203.88 us |            199.87 us |         172.28 us |             1.83× |              1.16× |
|                                   |        |           |           |                      |                   | **Average 1.64×** |  **Average 1.11×** |

### AArch64 Linux Benchmark Results

- Ubuntu 18.04

#### Cangjie vs Java AArch64 Linux Benchmark Results

| Benchmark                 |   Median |       Err |   Err% |     Mean |
|:--------------------------|---------:|----------:|-------:|---------:|
| schemaValidateDraft4      | 77.92 us | ±0.617 us |  ±0.8% | 78.18 us |
| schemaValidateDraft6      | 79.14 us | ±0.862 us |  ±1.1% | 78.52 us |
| schemaValidateDraft7      | 78.41 us | ±0.750 us |  ±1.0% | 79.44 us |
| schemaValidateDraft201909 | 296.2 us | ±11.79 us |  ±4.0% | 304.3 us |
| schemaValidateDraft202012 | 330.1 us | ±4.441 us |  ±1.3% | 331.7 us |

| Benchmark                         | Metric | Cangjie   | Java      | Cangjie w/o overhead | Java w/o overhead | Ratio             | Ratio w/o overhead |
|:----------------------------------|:-------|----------:|----------:|---------------------:|------------------:|------------------:|-------------------:|
| Schema Validation (Draft 4)       | Mean   |  78.18 us |  76.83 us |             50.00 us |          68.06 us |             1.02× |              0.73× |
| Schema Validation (Draft 6)       | Mean   |  78.52 us |  84.99 us |             50.05 us |          76.87 us |             0.92× |              0.65× |
| Schema Validation (Draft 7)       | Mean   |  79.44 us |  93.69 us |             50.13 us |          85.89 us |             0.85× |              0.58× |
| Schema Validation (Draft 2019-09) | Mean   | 304.30 us | 278.87 us |            165.51 us |         236.34 us |             1.09× |              0.70× |
| Schema Validation (Draft 2020-12) | Mean   | 331.70 us | 248.17 us |            178.02 us |         209.70 us |             1.34× |              0.85× |
|                                   |        |           |           |                      |                   | **Average 1.04×** |  **Average 0.70×** |

## Summary

### Runtime Overhead Comparison

Both Cangjie and Java runtimes spend time on virtual/interface method dispatch, GC, and memory barriers during validation. Cangjie's MapleRuntime overhead was profiled with `perf`, Java's overhead with [async-profiler](https://github.com/async-profiler/async-profiler).

| Draft         | Cangjie runtime overhead | Java runtime overhead |
|:--------------|-------------------------:|----------------------:|
| Draft 4       |                   36.28% |                11.41% |
| Draft 6       |                   35.87% |                 9.55% |
| Draft 7       |                   36.69% |                 8.32% |
| Draft 2019-09 |                   46.07% |                15.25% |
| Draft 2020-12 |                   46.69% |                15.50% |

### Schema Validation Performance (by platform)

The comparison table for Cangjie/Java ratio across all environments, April 2026 (lower is better — values below 1.0× mean Cangjie is faster than Java).

| Test Environment     | Average Ratio | Average Ratio w/o overhead |
|:---------------------|--------------:|---------------------------:|
| Linux AArch64        |     **1.04×** |                  **0.70×** |
| Linux x86-64 (AMD)   |     **1.16×** |                  **0.78×** |
| Windows x86-64       |     **1.22×** |                  **0.82×** |
| Linux x86-64 (Intel) |     **1.42×** |                  **0.96×** |
| macOS AArch64        |     **1.64×** |                  **1.11×** |

#### Performance Progress Over Time

| Test Environment     | August 2025 | November 2025 | December 2025 | April 2026 | April 2026* |
|:---------------------|------------:|--------------:|--------------:|-----------:|------------:|
| Linux AArch64        | 49.1×       | 5.0×          | 3.7×          |  **1.04×** |   **0.70×** |
| Linux x86-64 (AMD)   | ----        | ---           | ---           |  **1.16×** |   **0.78×** |
| Windows x86-64       | 65.9×       | 6.3×          | 3.5×          |  **1.22×** |   **0.82×** |
| Linux x86-64 (Intel) | 70.6×       | 6.5×          | 3.8×          |  **1.42×** |   **0.96×** |
| macOS AArch64        | 60.8×       | 5.3×          | 4.6×          |  **1.64×** |   **1.11×** |

> **\* April 2026 (w/o runtime overhead):** Both Cangjie MapleRuntime overhead (MTable dispatch + GC + barriers, 36–47%) and Java runtime overhead (itable dispatch + G1 GC, 8–16%) are excluded, providing a fair application-to-application comparison. The raw (unadjusted) ratios are in the "April 2026" column. Detailed per-draft overhead breakdowns are available in the per-platform benchmark tables above.

### Key Achievements (November 2025 - March 2026)

The Cangjie JSON Schema Validator performance improved by **50×–70×**:

- **August 2025** — initial implementation was 49×–71× slower than the Java reference. The vast majority of time was spent in Cangjie runtime overhead (iterators, for-loops, string hashing, map operations) rather than in the validation logic itself.
- **November 2025** — after enabling `-O2` compilation, implementing lazy collections, early-exit on empty collections, and initial validator refactoring, the gap narrowed to 5×–6.5×.
- **December 2025** — hashCode caching for key types, enum validator speedup, global error storage, and execution context optimizations brought the ratio down to 3.5×–4.6×.
- **February 2026** — the custom JSON library with string interning, interned-key JSON objects, byte-level parser, optimized serializer, and comprehensive validator rewrites closed the gap to 1.0×–1.5×.
- **March, April 2026** — optimizations pushed performance to **1.04** - **1.64** (or to **0.70×–1.11×** with both runtime overheads excluded). Cangjie validator application code (w/o runtime overhead) **outperforms Java on four out of five platforms**; macOS AArch64 remains 1.10× (~10% slower). Key improvements:
  - Cuckoo hash map for JSON objects enables faster key lookup
  - use concrete types instead of interfaces to avoid dispatch on hot paths
  - cache frequently accessed flags to eliminate repeated virtual method calls
  - inline type checks to short-circuit before expensive method calls
  - reuse objects instead of allocating new ones
  - replace ArrayList with Array for indexed iteration in tight loops
  - skip empty HashMap lookups
  - specialize hot validation paths (early exit, split walk/validate, skip annotation tracking)

The remaining raw (unadjusted) gap is dominated by MapleRuntime overhead in the Cangjie runtime (36–47% of total time vs Java's 8–16%). The language is still in its early stages — the compiler, runtime, and standard libraries are under active development. As the runtime optimizes MTable dispatch, memory allocation paths, and iterator performance, these results are expected to improve without any additional changes at the application level.

### Key Findings

- **Cangjie validator application code can match or beat Java** on real-world schema validation workloads — the initial 50×–70× gap was not a fundamental language limitation but a combination of unoptimized runtime/library code and missing standard optimizations (hash code caching, efficient iterators, `-O2` compilation).
- **Linux AArch64 delivers the best results** — **1.04×** raw ratio, **0.70×** with both runtime overheads excluded (Cangjie validator code 30% faster than Java).
- **Both runtimes pay a dispatch tax** — Cangjie's MapleRuntime (MTable + GC + barriers) consumes 36–47% of total time; Java's runtime (`itable stub` + G1 GC) consumes 8–16%. Raw ratios are **1.04×–1.64×**; when both overheads are excluded, Cangjie validator code is **0.70×–0.96×** of Java on Linux/Windows.
- **macOS AArch64 is the slowest platform** — **1.64×** raw ratio, **1.11×** with runtime overhead excluded, suggesting the Cangjie macOS compiler/runtime backend has room for improvement.
- **Application-level optimizations have reached diminishing returns.** The largest remaining bottleneck is the Cangjie runtime's MTable lookup and generic type-info resolution, which is outside the project's control.

### Remaining Issues and Optimization Potential

All major application-level optimizations have been implemented. Further performance improvements depend on fixes in the Cangjie ecosystem:

- **MapleRuntime overhead** — MTable dispatch (`FindMTable`, `GetMTable`, `TryInitMTable`), GC, and write/read barriers together consume 36–47% of total validation time (vs Java's 8–16%). Reducing this gap is the single highest-impact opportunity.
  - [Cangjie: MapleRuntime Overhead (MTable Operations and GC)](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/96)
- **String operations and memory allocations** — string operations are 3×–5× slower and array allocations are 4×–5× slower compared to Java.
  - [Cangjie: Poor performance for string operations (vs Java)](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/94)
  - [Cangjie: Slow array (and list) allocations (vs Java)](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/95)
- **Iterator and for-loop overhead** — partially mitigated by early-exit checks and manual loop rewrites, but the fundamental compiler issue remains open. Optimized versions of the standard library and STDX library are also needed.
  - [Cangjie: iterators and for-loop performance issues](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/77)
  - [Critical Performance Issue: Optimize For-Loop Performance](https://gitcode.com/Cangjie/cangjie_compiler/issues/5)
- **HashMap performance with string keys** — native hash code caching for Cangjie strings would benefit all map-heavy workloads beyond this and other projects.
  - [Cangjie: Poor map performance with string keys - missing hashCode caching for strings](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/91)
