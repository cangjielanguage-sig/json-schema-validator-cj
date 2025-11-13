package jsonschemavalidatorbenchmarks;

import java.time.Duration;

public class BenchmarkResult {
    public final int numberOfIterations;
    public final Duration firstIterationDuration;
    public final Duration warmupDuration;
    public final Duration benchmarkDuration;

    public BenchmarkResult(
            int numberOfIterations,
            Duration firstIterationDuration,
            Duration warmupDuration,
            Duration benchmarkDuration) {
        this.numberOfIterations = numberOfIterations;
        this.firstIterationDuration = firstIterationDuration;
        this.warmupDuration = warmupDuration;
        this.benchmarkDuration = benchmarkDuration;
    }
}
