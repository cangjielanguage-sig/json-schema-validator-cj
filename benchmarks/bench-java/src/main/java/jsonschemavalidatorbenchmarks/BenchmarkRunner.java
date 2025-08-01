package jsonschemavalidatorbenchmarks;

import jsonschemavalidatorbenchmarks.jobs.BenchmarkJob;
import java.time.Duration;

public class BenchmarkRunner {
    BenchmarkResult run(BenchmarkJob benchmarkJob, int numberOfWarmupIterations, int numberOfIterations) {
        Duration firstIterationDuration = measure(() -> benchmarkJob.runIteration());

        // Warmup iterations are used to avoid cold start effects.
        Duration warmupDuration = measure(() -> {
            for (int i = 1; i <= numberOfWarmupIterations; i++) {
                benchmarkJob.runIteration();
            }
        });

        Duration benchmarkDuration = measure(() -> {
            for (int i = 1; i <= numberOfIterations; i++) {
                benchmarkJob.runIteration();
            }
        });

        return new BenchmarkResult(numberOfIterations, firstIterationDuration, warmupDuration, benchmarkDuration);
    }

    public void printResult(String benchmarkName, BenchmarkResult benchmarkResult) {
        double numberOfIterations = (double) benchmarkResult.numberOfIterations;
        
        double benchmarkDurationMilis = (double) benchmarkResult.benchmarkDuration.toMillis();
        double benchmarkDurationMicro = (double) benchmarkResult.benchmarkDuration.toNanos() / 1000.0d;

        double firstIterationMilis = (double) benchmarkResult.firstIterationDuration.toMillis();
        double firstIterationMicro = (double) benchmarkResult.firstIterationDuration.toNanos() / 1000.0d;

        final double avgIterationDurationMilis = benchmarkDurationMilis / numberOfIterations;
        final double avgIterationDurationMicro = benchmarkDurationMicro / numberOfIterations;

        System.out.println(benchmarkName);
        System.out.println(String.format("    # of Iterations: %1$d", benchmarkResult.numberOfIterations));
        System.out.println(String.format("         Total time: %1$.0f ms", benchmarkDurationMilis));
        System.out.println(String.format("                   : %1$.0f us", benchmarkDurationMicro));
        System.out.println(String.format("    First iteration: %1$.0f ms", firstIterationMilis));
        System.out.println(String.format("                   : %1$.0f us", firstIterationMicro));
        System.out.println(String.format("  Average iteration: %1$f ms", avgIterationDurationMilis));
        System.out.println(String.format("                   : %1$f us", avgIterationDurationMicro));
    }

    private Duration measure(Runnable action) {
        long begin = System.nanoTime();
        action.run();
        return Duration.ofNanos(System.nanoTime() - begin);
    }
}
