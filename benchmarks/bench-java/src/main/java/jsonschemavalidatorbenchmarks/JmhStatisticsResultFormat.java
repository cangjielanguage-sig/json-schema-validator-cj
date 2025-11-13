package jsonschemavalidatorbenchmarks;

import org.openjdk.jmh.results.*;
import org.openjdk.jmh.results.format.ResultFormat;
import org.openjdk.jmh.util.Statistics;

import java.io.PrintStream;
import java.util.*;

public class JmhStatisticsResultFormat implements ResultFormat {
    private final PrintStream out;

    public JmhStatisticsResultFormat(PrintStream out) {
        this.out = out;
    }

    @Override
    public void writeOut(Collection<RunResult> results) {
        // Header with measurement time and latency - properly aligned
        out.printf("| %-25s | %6s | %10s | %9s | %6s | %10s | %8s | %8s | %8s | %10s |\n",
                "Benchmark", "Time(s)", "Mean(μs)", "StdDev", "Err%", "Median(μs)", "P90(μs)", "P95(μs)", "P99(μs)", "Ops/sec");
        out.println("|:--------------------------|-------:|-----------:|----------:|-------:|-----------:|---------:|---------:|---------:|-----------:|");

        for (RunResult rr : results) {
            Result<?> primary = rr.getPrimaryResult();
            Statistics s = primary.getStatistics();

            // Extract just the test method name from full benchmark name
            String fullName = rr.getParams().getBenchmark();
            String shortName = fullName.substring(fullName.lastIndexOf('.') + 1);

            // Calculate measurement time (excluding warmup)
            // Get measurement iterations duration from BenchmarkParams
            int measurementIterations = rr.getParams().getMeasurement().getCount();
            long measurementTime = rr.getParams().getMeasurement().getTime().convertTo(java.util.concurrent.TimeUnit.SECONDS);
            double totalMeasurementTime = measurementIterations * measurementTime;

            // Convert from throughput (ops/s) to latency (microseconds per operation)
            double meanOpsPerSec = s.getMean();
            double meanLatencyMicros = 1_000_000.0 / meanOpsPerSec;
            
            // Convert all statistics to latency (microseconds)
            double stddevLatencyMicros = (s.getStandardDeviation() / (meanOpsPerSec * meanOpsPerSec)) * 1_000_000.0;
            double errPercent = (stddevLatencyMicros / meanLatencyMicros) * 100.0;
            double medianLatencyMicros = 1_000_000.0 / s.getPercentile(50);
            // IMPORTANT: Latency percentiles are inverted from throughput percentiles!
            // P90 latency = slowest 10% = 1/P10 throughput (fastest 10%)
            double p90LatencyMicros = 1_000_000.0 / s.getPercentile(10); // P90 latency = P10 throughput
            double p95LatencyMicros = 1_000_000.0 / s.getPercentile(5);  // P95 latency = P5 throughput
            double p99LatencyMicros = 1_000_000.0 / s.getPercentile(1);  // P99 latency = P1 throughput

            out.printf("| %-25s | %6.0f | %10.2f | ±%8.2f | ±%4.1f%% | %10.2f | %8.2f | %8.2f | %8.2f | %10.0f |\n",
                    shortName,
                    totalMeasurementTime,
                    meanLatencyMicros,
                    stddevLatencyMicros,
                    errPercent,
                    medianLatencyMicros,
                    p90LatencyMicros,
                    p95LatencyMicros,
                    p99LatencyMicros,
                    meanOpsPerSec);
        }
    }

    public void close() {
        // nothing to close
    }
}
