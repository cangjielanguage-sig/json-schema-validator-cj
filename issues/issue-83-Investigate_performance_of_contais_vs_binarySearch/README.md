## Issue #83 - Array.contains vs binary search vs HashSet.contains Benchmark

### Overview

- Measure performance of three lookup strategies over a string dataset:
    - Linear scan: `Array.contains`
    - Binary search: custom implementation over a pre-sorted array
    - Hash lookup: `HashSet.contains`
- Input data (pre-sorted random-generated strings) is stored
  in [resources/sorted_random_lines.txt](resources/sorted_random_lines.txt).

### Bench Cases

#### The suite defines 3 @Bench cases:
- [HitBenchmarkTest](src/sorted_random_lines_search_benchmark_test.cj#L36):
    - `linearHit`
    - `binaryHit`
    - `hashSetHit`
- [HitFirstBenchmarkTest](src/sorted_random_lines_search_benchmark_test.cj#L60):
    - `linearHitFirst`
    - `binaryHitFirst`
    - `hashSetHitFirst`
- [MissBenchmarkTest](src/sorted_random_lines_search_benchmark_test.cj#L84):
    - `linearMiss`
    - `binaryMiss`
    - `hashSetMiss`

### How to Run

- Run benchmarks by calling this script:
    - `./run_benchmark.sh`

### Example Results

##### HitBenchmarkTest

| Case       |   Median |       Err |  Err% |     Mean |               Ratio               |
|:-----------|---------:|----------:|------:|---------:|:---------------------------------:|
| linearHit  | 16.68 us | ±0.153 us | ±0.9% | 16.66 us |               100%                |
| binaryHit  | 174.5 ns | ±3.670 ns | ±2.1% | 163.1 ns | <font color="green">-99.0%</font> |
| hashSetHit | 83.42 ns | ±1.074 ns | ±1.3% | 80.82 ns | <font color="green">-99.5%</font> |

#### HitFirstBenchmarkTest

| Case            |   Median |       Err |  Err% |     Mean |               Ratio               |
|:----------------|---------:|----------:|------:|---------:|:---------------------------------:|
| linearHitFirst  | 64.57 us | ±0.563 us | ±0.9% | 65.12 us |               100%                |
| binaryHitFirst  | 153.4 ns | ±4.004 ns | ±2.6% | 156.1 ns | <font color="green">-99.8%</font> |
| hashSetHitFirst | 87.53 ns | ±0.909 ns | ±1.0% | 85.85 ns | <font color="green">-99.9%</font> |

#### MissBenchmarkTest

| Case        |   Median |       Err |  Err% |     Mean |               Ratio               |
|:------------|---------:|----------:|------:|---------:|:---------------------------------:|
| linearMiss  | 65.65 us | ±0.449 us | ±0.7% | 65.66 us |               100%                |
| binaryMiss  | 160.1 ns | ±3.524 ns | ±2.2% | 159.5 ns | <font color="green">-99.8%</font> |
| hashSetMiss | 64.64 ns | ±0.420 ns | ±0.6% | 64.95 ns | <font color="green">-99.9%</font> |
