package jsonschemavalidatorbenchmarks;

import java.time.Duration;

public class BenchmarkResult {
    public final int numberOfIterations;
    public final Duration firstIterationDuration;
    public final Duration totalDuration;

    public BenchmarkResult(int numberOfIterations, Duration firstIterationDuration, Duration totalDuration) {
        this.numberOfIterations = numberOfIterations;
        this.firstIterationDuration = firstIterationDuration;
        this.totalDuration = totalDuration;
    }

}
