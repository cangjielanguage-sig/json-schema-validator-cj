package jsonschemavalidatorbenchmarks;

import jsonschemavalidatorbenchmarks.jobs.BenchmarkJob;
import java.time.Duration;


public class BenchmarkRunner {
    BenchmarkResult run(BenchmarkJob benchmarkJob, int numberOfIterations)  {
        return benchmark(i -> { benchmarkJob.runIteration(); }, numberOfIterations);
    }

    BenchmarkResult benchmark(BenchmarkAction action, int numberOfIterations) {
        long begin = System.nanoTime();
        action.perform(0);

        long firstIterationDuration = System.nanoTime() - begin;

        for (int i = 1; i < numberOfIterations; i++) {
            action.perform(i);
        }

        long totalDuration = System.nanoTime() - begin;

        return new BenchmarkResult(numberOfIterations, Duration.ofNanos(firstIterationDuration), Duration.ofNanos(totalDuration));
    }

    public void printResult(String benchmarkName, BenchmarkResult benchmarkResult) {
        double numberOfIterations = Double.valueOf(String.valueOf(benchmarkResult.numberOfIterations));
        double totalDurationMilis = Double.valueOf(String.valueOf(benchmarkResult.totalDuration.toNanos())) / 1000000.0d;
        double totalDurationMicro = Double.valueOf(String.valueOf(benchmarkResult.totalDuration.toNanos())) / 1000.0d;

        final double avgIterationDurationMilis = totalDurationMilis / numberOfIterations;
        final double avgIterationDurationMicro = totalDurationMicro / numberOfIterations;

        System.out.println(benchmarkName);
        System.out.println(String.format("         Iterations: %1$d", benchmarkResult.numberOfIterations));

        System.out.println(String.format("    First iteration: %1$.0f ms", (Double.valueOf(String.valueOf(benchmarkResult.firstIterationDuration.toNanos())) / 1000000.0d)));
        System.out.println(String.format("                   : %1$.0f us", (Double.valueOf(String.valueOf(benchmarkResult.firstIterationDuration.toNanos())) / 1000.0d)));

        System.out.println(String.format("  Average iteration: %1$f ms", avgIterationDurationMilis));
        System.out.println(String.format("                   : %1$f us", avgIterationDurationMicro));

        System.out.println(String.format("         Total time: %1$.0f ms", totalDurationMilis));
        System.out.println(String.format("                   : %1$.0f us", totalDurationMicro));
    }

    @FunctionalInterface
    public interface BenchmarkAction {
        void perform(int i);
    }
}
