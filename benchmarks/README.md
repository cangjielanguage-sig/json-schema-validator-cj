# JSON Schema Validator Benchmarks

## Table of Contents

- [Introduction](#introduction)
- [Test Data](#test-data)
- [What is being tested](#what-is-being-tested)
- [Benchmarks Architecture](#benchmarks-architecture)
  - [SchemaValidationJob](#schemavalidationjob)
  - [Additional Benchmark Jobs](#additional-benchmark-jobs)
  - [Test Extensibility](#test-extensibility)
    - [Adding New Benchmarks](#adding-new-benchmarks)
    - [Adding Test Data](#adding-test-data)
  - [Benchmark Parameters](#benchmark-parameters)
- [Running Benchmarks](#running-benchmarks)
  - [Cangjie Benchmarks](#cangjie-benchmarks)
  - [Java Benchmarks](#java-benchmarks)
- [Benchmark Results](#benchmark-results)
  - [Test Environment x86-64 i7-13700K](#test-environment-x86-64-i7-13700k)
    - [x86-64 Windows Benchmark Results](#x86-64-windows-benchmark-results)
    - [x86-64 Linux Benchmark Results](#x86-64-linux-benchmark-results)
  - [Test Environment MacBook Pro 14](#test-environment-macbook-pro-14)
    - [AArch64 macOS Benchmark Results](#aarch64-macos-benchmark-results)
    - [AArch64 Linux Benchmark Results](#aarch64-linux-benchmark-results)
- [Summary](#summary)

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

## Additional Benchmark Jobs

The benchmark suite includes additional jobs for both Cangjie and Java implementations, enabling direct performance comparisons between components of the Cangjie core and STDX libraries and their Java equivalents.
This comparative analysis is essential for evaluating optimization effectiveness across implementations.

### ParseJsonFromFileJob / ParseJsonFromStringJob

- Objective: Benchmark JSON parsing performance
- Testing Method:
  - File parsing: Measure the `perftest.json` loading and parsing from disk
  - In-memory parsing: Process pre-loaded JSON string
- Value: Provides direct performance comparison between Cangjie and Java's Jackson parsers

### InetAddressValidatorJob

- Objective: Evaluate the performance of IP address validation which is based on regular expressions.
- Testing Method: Validation of 12 test cases (valid/invalid IPs).
- Value: Provides a performance comparison between Cangjie and Java regular-expression (regex) implementations for IP validators.

### RegexPatternMatchingJob

- Objective: Evaluate the pattern-matching efficiency of a complex email-validation regex.
- Testing Method: Use a complex regex to validate email-like strings.
- Value: Provides a performance comparison between Cangjie and Java regex implementations for email validation.

### EnumValidatorJob

- Objective: Measure the performance of the `enum` keyword implementation, including hashing and text rendering in `BaseJsonNode`.
- Testing Method: Run a high-variance mix of valid and invalid JSON values through the `EnumValidator`.
- Value: Captures regressions in enum handling, especially around caching behavior and complex value comparisons.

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

#### Register the test in main.cj

```cangjie
BenchmarkRunner.printResult("My Custom Test", 
    BenchmarkRunner.run(MyCustomJob(), 1500, 3000))
```

### Adding Test Data

- Place JSON files in `resources/`
- Use `readAllTextFromFile()` for loading
- Apply `getNodes()` to extract objects from JSON

## Benchmark Parameters

- **numberOfWarmupIterations**: 1500 - JIT/optimization warmup
- **numberOfIterations**: 3000 - number of measurements for statistics
- Configurable through `BenchmarkRunner.run()` parameters

These parameters allow to fine tune the number of comparison iterations for each benchmark job.

# Running Benchmarks

## Cangjie Benchmarks

Change to the Cangjie benchmarks directory
```
$ cd json-schema-validator-cj/benchmarks/bench-cangjie
```

Run the `cjpm run` command
```
$ cjpm run
```

The expected output should look like this:
```
====================
Parse JSON from file
    # of Iterations: 3000
         Total time: 1294 ms
                   : 1294320 us
    First iteration: 0 ms
                   : 804 us
  Average iteration: 0.431333 ms
                   : 431.440000 us
====================
Parse JSON from string
    # of Iterations: 3000
         Total time: 949 ms
                   : 949304 us
    First iteration: 0 ms
                   : 315 us
  Average iteration: 0.316333 ms
                   : 316.434667 us
====================
Inet Address Validator
    # of Iterations: 3000
         Total time: 108 ms
                   : 108416 us
    First iteration: 0 ms
                   : 81 us
  Average iteration: 0.036000 ms
                   : 36.138667 us
====================
Regex pattern matching
    # of Iterations: 3000
         Total time: 78 ms
                   : 78382 us
    First iteration: 0 ms
                   : 135 us
  Average iteration: 0.026000 ms
                   : 26.127333 us
====================
Schema validation
    # of Iterations: 3000
         Total time: 11730 ms
                   : 11730580 us
    First iteration: 10 ms
                   : 10498 us
  Average iteration: 3.910000 ms
                   : 3910.193333 us
====================

cjpm run finished
```

Run the `cjpm bench` command

```
$ cjpm bench
```
The expected output should look like this:
```
...
TP: jsonschemavalidatorbenchmarks.jobs, time elapsed: 21496549869 ns, RESULT:
    TCS: InetAddressValidatorTest, time elapsed: 3935676624 ns, RESULT:
    | Case              |   Median |       Err |   Err% |     Mean |
    |:------------------|---------:|----------:|-------:|---------:|
    | benchmarkValidate | 30.25 us | ±0.660 us |  ±2.2% | 29.21 us |
    TCS: ParseJsonFromFileTest, time elapsed: 4126252803 ns, RESULT:
    | Case              |   Median |       Err |   Err% |     Mean |
    |:------------------|---------:|----------:|-------:|---------:|
    | benchmarkValidate | 394.7 us | ±20.27 us |  ±5.1% | 358.2 us |
    TCS: ParseJsonFromStringTest, time elapsed: 4078413404 ns, RESULT:
    | Case              |   Median |       Err |   Err% |     Mean |
    |:------------------|---------:|----------:|-------:|---------:|
    | benchmarkValidate | 259.1 us | ±10.87 us |  ±4.2% | 275.1 us |
    TCS: RegexPatternMatchingTest, time elapsed: 4414129027 ns, RESULT:
    | Case              |   Median |        Err |   Err% |     Mean |
    |:------------------|---------:|-----------:|-------:|---------:|
    | benchmarkValidate | 25.17 us | ±0.0230 us |  ±0.1% | 25.18 us |
    TCS: SchemaValidationTest, time elapsed: 4941719203 ns, RESULT:
    | Case              |   Median |       Err |   Err% |     Mean |
    |:------------------|---------:|----------:|-------:|---------:|
    | benchmarkValidate | 3.847 ms | ±0.138 ms |  ±3.6% | 4.149 ms |
Summary: TOTAL: 5
    PASSED: 5, SKIPPED: 0, ERROR: 0
    FAILED: 0

Project tests finished, time elapsed: 21503454433 ns, RESULT:
TP: jsonschemavalidatorbenchmarks.*, time elapsed: 21503397296 ns, RESULT:
    PASSED:
    TP: jsonschemavalidatorbenchmarks.jobs, time elapsed: 21496549869 ns
Summary: TOTAL: 5
    PASSED: 5, SKIPPED: 0, ERROR: 0
    FAILED: 0

cjpm bench success
```

The last row in the table is the average duration of the schema validation operation.

## Java Benchmarks

Change to the Java benchmarks directory
```
$ cd json-schema-validator-cj/benchmarks/bench-java
```

Run the `gradlew clean run` command
```
$ ./gradlew clean run
```

The expected output should look like this:
```
Starting a Gradle Daemon, 3 incompatible and 1 stopped Daemons
could not be reused, use --status for details
Configuration on demand is an incubating feature.

> Task :run
====================
Parse JSON from file
    # of Iterations: 3000
         Total time: 323 ms
                   : 323579 us
    First iteration: 8 ms
                   : 8638 us
  Average iteration: 0.107667 ms
                   : 107.859612 us
====================
Parse JSON from string
    # of Iterations: 3000
         Total time: 244 ms
                   : 244448 us
    First iteration: 0 ms
                   : 366 us
  Average iteration: 0.081333 ms
                   : 81.482833 us
====================
Inet Address Validator
    # of Iterations: 3000
         Total time: 27 ms
                   : 27381 us
    First iteration: 0 ms
                   : 890 us
  Average iteration: 0.009000 ms
                   : 9.127050 us
====================
Regex pattern matching
    # of Iterations: 3000
         Total time: 66 ms
                   : 66643 us
    First iteration: 0 ms
                   : 574 us
  Average iteration: 0.022000 ms
                   : 22.214295 us
====================
SLF4J(W): No SLF4J providers were found.
SLF4J(W): Defaulting to no-operation (NOP) logger implementation
SLF4J(W): See https://www.slf4j.org/codes.html#noProviders for further details.
Schema validation
    # of Iterations: 3000
         Total time: 168 ms
                   : 168268 us
    First iteration: 7 ms
                   : 7092 us
  Average iteration: 0.056000 ms
                   : 56.089306 us
====================
```

The last line is the average duration of the schema validation operation.

# Benchmark Results

As of November 2025, the Cangjie SDK contains several issues affecting overall schema-validation benchmark results.

- Poor performance of iterators in general and for-loops in particular. See the issue for details:
  - [Cangjie: iterators and for-loop performance issues](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/77)
- Critical dependency on the performance of the Cangjie libraries.
  - JSON parsing and regex validation demonstrate significant performance gaps compared to the Java implementation.
  - These gaps directly impact overall JSON Schema Validator performance, as the project heavily relies on Cangjie library components.
  - Even with iterator optimizations, the standard and STDX libraries require major revisions. Achieving competitive performance with the Java implementation is unattainable without these upgrades.
- [Cangjie: Poor map performance with string keys - missing hashCode caching for strings](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/91)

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

#### Cangjie x86-64 Windows Benchmark Results

| Benchmark              | Median    | Err (Err%)         | Mean      |
|:-----------------------|----------:|:-------------------|----------:|
| Inet Address Validator |  33.77 us | ±1.944 us (±5.8%)  |  35.29 us |
| Parse JSON from File   | 454.60 us | ±36.79 us (±8.1%)  | 483.10 us |
| Parse JSON from String | 269.70 us | ±19.30 us (±7.2%)  | 311.70 us |
| Regex Pattern Matching |  47.46 us | ±0.281 us (±0.6%)  |  47.77 us |
| Schema Validation      | 421.40 us | ±47.84 us (±11.4%) | 478.50 us |

#### Cangjie vs Java x86-64 Windows Benchmark Results

| Benchmark              | Metric | Cangjie   | Java      | Ratio (Cangjie/Java) |
|:-----------------------|:-------|----------:|----------:|---------------------:|
| Parse JSON from File   | Mean   | 582.94 us | 138.65 us | 4.20×                |
| Parse JSON from String | Mean   | 370.61 us |  91.08 us | 4.07×                |
| Inet Address Validator | Mean   |  66.17 us |   9.46 us | 7.00×                |
| Regex Pattern Matching | Mean   |  33.32 us |  30.63 us | 1.09×                |
| Schema Validation      | Mean   |  478.5 us |  75.56 us | 6.3×                 |

### x86-64 Linux Benchmark Results

- Ubuntu 18.04.6 LTS (bionic)
- Linux kernel version: 5.4.0-84-generic

#### Cangjie x86-64 Linux Benchmark Results

| Benchmark              | Median    | Err (Err%)        | Mean      |
|:-----------------------|----------:|:------------------|----------:|
| Inet Address Validator |  30.25 us |  ±0.66 us (±2.2%) |  29.21 us |
| Parse JSON from File   | 394.70 us | ±20.27 us (±5.1%) | 358.20 us |
| Parse JSON from String | 259.10 us | ±10.87 us (±4.2%) | 275.10 us |
| Regex Pattern Matching |  25.17 us |  ±0.02 us (±0.1%) |  25.18 us |
| Schema Validation      | 377.20 us |  ±1.45 us (±0.4%) | 377.10 us |

#### Cangjie vs Java x86-64 Linux Benchmark Results

| Benchmark              | Metric | Cangjie   | Java      | Ratio (Cangjie/Java) |
|:-----------------------|:-------|----------:|----------:|---------------------:|
| Parse JSON from File   | Mean   | 431.44 us | 109.15 us | 3.95×                |
| Parse JSON from String | Mean   | 316.43 us |  84.58 us | 3.74×                |
| Inet Address Validator | Mean   |  36.14 us |   8.03 us | 4.50×                |
| Regex Pattern Matching | Mean   |  26.13 us |  22.52 us | 1.16×                |
| Schema Validation      | Mean   | 377.10 us |  58.07 us | 6.49×                |

## Test Environment MacBook Pro 14

- MacBook Pro 14"
- CPU: M4 Pro 10P + 4E cores
- RAM: 48 GB
- SSD: 1 TB

### AArch64 macOS Benchmark Results

- macOS Sequoia 15.6

#### Cangjie AArch64 macOS Benchmark Results

| Benchmark              | Median    | Err (Err%)        | Mean      |
|:-----------------------|----------:|:------------------|----------:|
| Inet Address Validator |  28.94 us | ±0.285 us (±1.0%) |  29.49 us |
| Parse JSON from File   | 249.60 us | ±9.769 us (±3.9%) | 262.90 us |
| Parse JSON from String | 176.30 us | ±1.126 us (±0.6%) | 177.50 us |
| Regex Pattern Matching |  22.23 us | ±0.103 us (±0.5%) |  22.38 us |
| Schema Validation      | 306.20 us | ±2.476 us (±0.8%) | 306.40 us |

#### Cangjie vs Java AArch64 macOS Benchmark Results

| Benchmark              | Metric | Cangjie   | Java      | Ratio (Cangjie/Java) |
|:-----------------------|:-------|----------:|----------:|---------------------:|
| Parse JSON from File   | Mean   | 285.70 us | 112.13 us | 2.55×                |
| Parse JSON from String | Mean   | 202.39 us |  85.77 us | 2.36×                |
| Inet Address Validator | Mean   |  26.88 us |   6.21 us | 4.33×                |
| Regex Pattern Matching | Mean   |  23.06 us |  36.27 us | 0.64×                |
| Schema Validation      | Mean   | 306.40 us |  57.44 us | 5.3×                 |

### AArch64 Linux Benchmark Results

- Ubuntu 18.04

#### Cangjie AArch64 Linux Benchmark Results

| Benchmark              | Median    | Err (Err%)        | Mean      |
|:-----------------------|----------:|:------------------|----------:|
| Inet Address Validator |  34.67 us |  ±1.01 us (±2.9%) |  35.14 us |
| Parse JSON from File   | 281.20 us | ±12.13 us (±4.3%) | 284.50 us |
| Parse JSON from String | 200.70 us |  ±6.59 us (±3.3%) | 212.70 us |
| Regex Pattern Matching |  22.44 us |  ±0.05 us (±0.2%) |  22.43 us |
| Schema Validation      | 364.71 us |  ±3.02 us (±0.8%) | 367.80 us |

#### Cangjie vs Java AArch64 Linux Benchmark Results

| Benchmark              | Metric | Cangjie   | Java     | Ratio (Cangjie/Java) |
|:-----------------------|:-------|----------:|---------:|---------------------:|
| Parse JSON from File   | Mean   | 314.08 us | 92.68 us | 3.39×                |
| Parse JSON from String | Mean   | 234.42 us | 73.21 us | 3.20×                |
| Inet Address Validator | Mean   |  23.31 us |  5.32 us | 4.38×                |
| Regex Pattern Matching | Mean   |  30.54 us | 32.41 us | 0.94×                |
| Schema Validation      | Mean   | 367.80 us | 73.96 us | 4.97×                |

## Summary

### Schema Validation Performance (by platform)

The most significant bottleneck across all environments (lower is better):

| Test Environment | Ratio (Cangjie/Java), August 2025 | Ratio (Cangjie/Java), November 2025 |
|:-----------------|----------------------------------:|------------------------------------:|
| Linux AArch64    | 49.1×                             | 5.0×                                |
| macOS AArch64    | 60.8×                             | 5.3×                                |
| Windows x86-64   | 65.9×                             | 6.3×                                |
| Linux x86-64     | 70.6×                             | 6.5×                                |

### Individual Benchmark Performance (average across platforms)

| Benchmark               | Ratio (Cangjie/Java) | Performance Assessment      | Root Cause                          |
|:------------------------|:--------------------:|:----------------------------|:------------------------------------|
| Email validation        | 0.96×                | Nearly equal to Java        |                                     |
| Parse JSON from String  | 3.34×                | Significant difference      | Cangjie STDX library                |
| Parse JSON from File    | 3.52×                | Significant difference      | Cangjie standard and STDX libraries |
| Inet Address Validation | 5.05×                | Significant difference      | Cangjie regex validation            |
| Schema Validation       | 5.78×                | Significant difference      | Cangjie compiler, Cangjie libraries |

**Important Note**: The performance gaps in JSON parsing and regex validation are **not issues of the JSON Schema Validator project itself**, but rather **performance limitations of the underlying Cangjie standard library and STDX library components**. The overall schema validation performance is heavily impacted by dependencies on Cangjie library components and inefficiencies in the Cangjie compiler.

### Key Findings

- AArch64 platforms consistently outperform x86-64.

#### Critical Performance Issues

- The JSON Schema Validator project performance is heavily dependent on Cangjie libraries
  - Cangjie JSON parsing performance is 3-4× slower than Java. This is a performance issue in the Cangjie STDX library
  - Regex performance gaps can be up to 5× slower for IP validation. This is a performance issue in the Cangjie standard library
  - Overall performance bottleneck (5-7× slower) due to iterator and for-loop performance problems that affect the underlying Cangjie libraries and poor map performance with string keys.

### Optimization Potential

Competitive performance with Java implementations remains unachievable without resolving fundamental bottlenecks in Cangjie's ecosystem. Project benchmarks should be re-evaluated after fixing the following issues:

- Fix iterator and for-loop performance issues in the Cangjie compiler
  - [Cangjie: iterators and for-loop performance issues](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/77)
  - Release new optimized versions of both the Cangjie standard library and the Cangjie STDX library
- Fix HashMap performance with string keys
  - [Cangjie: Poor map performance with string keys - missing hashCode caching for strings](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/91)
