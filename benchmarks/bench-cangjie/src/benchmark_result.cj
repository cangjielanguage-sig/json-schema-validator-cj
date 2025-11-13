package jsonschemavalidatorbenchmarks

struct BenchmarkResult {
    let numberOfIterations: Int64
    let firstIterationDuration: Duration
    let warmupDuration: Duration
    let benchmarkDuration: Duration

    public init(
        numberOfIterations: Int64,
        firstIterationDuration: Duration,
        warmupDuration: Duration,
        benchmarkDuration: Duration
    ) {
        this.numberOfIterations = numberOfIterations
        this.firstIterationDuration = firstIterationDuration
        this.warmupDuration = warmupDuration
        this.benchmarkDuration = benchmarkDuration
    }
}
