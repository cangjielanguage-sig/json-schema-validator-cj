package jsonschemavalidatorbenchmarks

struct BenchmarkResult {
    let numberOfIterations: Int64
    let firstIterationDuration: Duration
    let totalDuration: Duration

    public init(numberOfIterations: Int64, firstIterationDuration: Duration, totalDuration: Duration) {
        this.numberOfIterations = numberOfIterations
        this.firstIterationDuration = firstIterationDuration
        this.totalDuration = totalDuration
    }
}
