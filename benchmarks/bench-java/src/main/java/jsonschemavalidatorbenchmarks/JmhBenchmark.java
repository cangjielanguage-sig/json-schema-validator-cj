package jsonschemavalidatorbenchmarks;

import jsonschemavalidatorbenchmarks.jobs.AccessMapByIntKeyJob;
import jsonschemavalidatorbenchmarks.jobs.AccessMapByStringKeyJob;
import jsonschemavalidatorbenchmarks.jobs.DomainValidatorJob;
import jsonschemavalidatorbenchmarks.jobs.EnumValidatorJob;
import jsonschemavalidatorbenchmarks.jobs.InetAddressValidatorJob;
import jsonschemavalidatorbenchmarks.jobs.ArrayFloatAllocationJob;
import jsonschemavalidatorbenchmarks.jobs.ArrayIntAllocationJob;
import jsonschemavalidatorbenchmarks.jobs.ArrayListFloatAllocationJob;
import jsonschemavalidatorbenchmarks.jobs.ArrayListIntAllocationJob;
import jsonschemavalidatorbenchmarks.jobs.ArrayListStringAllocationJob;
import jsonschemavalidatorbenchmarks.jobs.ArrayStringAllocationJob;
import jsonschemavalidatorbenchmarks.jobs.ParseJsonFromFileJob;
import jsonschemavalidatorbenchmarks.jobs.ParseJsonFromStringJob;
import jsonschemavalidatorbenchmarks.jobs.RegexPatternMatchingJob;
import jsonschemavalidatorbenchmarks.jobs.SchemaValidationDraft201909Job;
import jsonschemavalidatorbenchmarks.jobs.SchemaValidationDraft202012Job;
import jsonschemavalidatorbenchmarks.jobs.SchemaValidationDraft4Job;
import jsonschemavalidatorbenchmarks.jobs.SchemaValidationDraft6Job;
import jsonschemavalidatorbenchmarks.jobs.SchemaValidationDraft7Job;
import jsonschemavalidatorbenchmarks.jobs.StringOperationsJob;
import jsonschemavalidatorbenchmarks.jobs.IterateMapEntriesJob;
import jsonschemavalidatorbenchmarks.jobs.ArrayRandomAccessJob;
import jsonschemavalidatorbenchmarks.jobs.ArrayListRandomAccessJob;
import jsonschemavalidatorbenchmarks.jobs.StringConcatenationJob;
import jsonschemavalidatorbenchmarks.jobs.StringReplaceJob;
import jsonschemavalidatorbenchmarks.jobs.StringEqualsJob;
import jsonschemavalidatorbenchmarks.jobs.StringEqualsManyDuplicatesJob;
import jsonschemavalidatorbenchmarks.jobs.VirtualFunctionCallJob;

import org.openjdk.jmh.annotations.Benchmark;
import org.openjdk.jmh.annotations.BenchmarkMode;
import org.openjdk.jmh.annotations.Fork;
import org.openjdk.jmh.annotations.Measurement;
import org.openjdk.jmh.annotations.Mode;
import org.openjdk.jmh.annotations.Scope;
import org.openjdk.jmh.annotations.State;
import org.openjdk.jmh.annotations.OutputTimeUnit;
import org.openjdk.jmh.annotations.Warmup;
import org.openjdk.jmh.profile.GCProfiler;
import org.openjdk.jmh.infra.Blackhole;
import org.openjdk.jmh.results.RunResult;
import org.openjdk.jmh.runner.Runner;
import org.openjdk.jmh.runner.RunnerException;
import org.openjdk.jmh.runner.options.Options;
import org.openjdk.jmh.runner.options.OptionsBuilder;
import org.openjdk.jmh.results.format.ResultFormatType;

import java.util.Collection;
import java.util.concurrent.TimeUnit;

import java.io.IOException;

@BenchmarkMode(Mode.AverageTime)
@OutputTimeUnit(TimeUnit.MICROSECONDS)
public class JmhBenchmark {

    @State(Scope.Thread)
    public static class JobsState {
        public final AccessMapByStringKeyJob accessString = new AccessMapByStringKeyJob();
        public final ArrayStringAllocationJob arrayString = new ArrayStringAllocationJob();
        public final ArrayListStringAllocationJob arrayListString = new ArrayListStringAllocationJob();
        public final StringOperationsJob stringOps = new StringOperationsJob();
        public final StringConcatenationJob stringConcatenation = new StringConcatenationJob();
        public final StringReplaceJob stringReplace = new StringReplaceJob();
        public final StringEqualsJob stringEquals = new StringEqualsJob();
        public final VirtualFunctionCallJob virtualFunctionCall = new VirtualFunctionCallJob();

        // Obsolete tests
        // public final AccessMapByIntKeyJob accessInt = new AccessMapByIntKeyJob();
        // public final ArrayIntAllocationJob arrayInt = new ArrayIntAllocationJob();
        // public final ArrayFloatAllocationJob arrayFloat = new ArrayFloatAllocationJob();
        // public final ArrayListIntAllocationJob arrayListInt = new ArrayListIntAllocationJob();
        // public final ArrayListFloatAllocationJob arrayListFloat = new ArrayListFloatAllocationJob();
        // public final ParseJsonFromFileJob parseFromFile = new ParseJsonFromFileJob();
        // public final ParseJsonFromStringJob parseFromString = new ParseJsonFromStringJob();
        // public final RegexPatternMatchingJob regex = new RegexPatternMatchingJob();
        // public final InetAddressValidatorJob inet = new InetAddressValidatorJob();
        // public final EnumValidatorJob enumJob = new EnumValidatorJob();
        // public final DomainValidatorJob domainJob = new DomainValidatorJob();
        // public final IterateMapEntriesJob iterateMapEntries = new IterateMapEntriesJob();
        // public final ArrayRandomAccessJob arrayRandomAccess = new ArrayRandomAccessJob();
        // public final ArrayListRandomAccessJob arrayListRandomAccess = new ArrayListRandomAccessJob();
        // public final StringEqualsManyDuplicatesJob stringEqualsManyDuplicates = new StringEqualsManyDuplicatesJob();
    }

    @State(Scope.Thread)
    public static class SchemaJobsState {
        public final SchemaValidationDraft4Job draft4;
        public final SchemaValidationDraft6Job draft6;
        public final SchemaValidationDraft7Job draft7;
        public final SchemaValidationDraft201909Job draft2019_09;
        public final SchemaValidationDraft202012Job draft2020_12;

        public SchemaJobsState() {
            try {
                draft4 = new SchemaValidationDraft4Job();
                draft6 = new SchemaValidationDraft6Job();
                draft7 = new SchemaValidationDraft7Job();
                draft2019_09 = new SchemaValidationDraft201909Job();
                draft2020_12 = new SchemaValidationDraft202012Job();
            } catch (IOException e) {
                throw new RuntimeException("Failed to initialize schema validation jobs", e);
            }
        }
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void allocateArrayString(JobsState state, Blackhole bh) {
        state.arrayString.runIteration();
        bh.consume(state.arrayString.getSink());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void allocateArrayListString(JobsState state, Blackhole bh) {
        state.arrayListString.runIteration();
        bh.consume(state.arrayListString.getSink());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void accessMapByStringKey(JobsState state, Blackhole bh) {
        state.accessString.runIteration();
        bh.consume(state.accessString.getTotalLength());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void stringOperations(JobsState state, Blackhole bh) {
        state.stringOps.runIteration();
        bh.consume(state.stringOps.getOperationCount());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void stringConcatenation(JobsState state, Blackhole bh) {
        state.stringConcatenation.runIteration();
        bh.consume(state.stringConcatenation.getTotalLength());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void stringReplace(JobsState state, Blackhole bh) {
        state.stringReplace.runIteration();
        bh.consume(state.stringReplace.getTotalLength());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void stringEquals(JobsState state, Blackhole bh) {
        state.stringEquals.runIteration();
        bh.consume(state.stringEquals.getComparisonCount());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void virtualFunctionCall(JobsState state, Blackhole bh) {
        state.virtualFunctionCall.runIteration();
        bh.consume(state.virtualFunctionCall.getResult());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void schemaValidateDraft4(SchemaJobsState state, Blackhole bh) {
        state.draft4.runIteration();
        bh.consume(state.draft4.getValidationCount());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void schemaValidateDraft6(SchemaJobsState state, Blackhole bh) {
        state.draft6.runIteration();
        bh.consume(state.draft6.getValidationCount());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void schemaValidateDraft7(SchemaJobsState state, Blackhole bh) {
        state.draft7.runIteration();
        bh.consume(state.draft7.getValidationCount());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void schemaValidateDraft201909(SchemaJobsState state, Blackhole bh) {
        state.draft2019_09.runIteration();
        bh.consume(state.draft2019_09.getValidationCount());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void schemaValidateDraft202012(SchemaJobsState state, Blackhole bh) {
        state.draft2020_12.runIteration();
        bh.consume(state.draft2020_12.getValidationCount());
    }

    public static void main(String[] args) throws RunnerException {
        try {
            java.nio.file.Files.createDirectories(java.nio.file.Paths.get("build/reports/jmh"));
        } catch (Exception ignored) {
        }

        String filter = System.getProperty("bench.filter", JmhBenchmark.class.getSimpleName());
        Options opt = new OptionsBuilder()
                .include(filter)
                .shouldDoGC(true)
                .addProfiler(GCProfiler.class)
                .resultFormat(ResultFormatType.JSON)
                .result("build/reports/jmh/jmh.json")
                // Option 1: Use Epsilon GC (no-op garbage collector) - CAUSES OOM FOR LONG TESTS!
                // .jvmArgs("-XX:+UnlockExperimentalVMOptions", "-XX:+UseEpsilonGC")
                // Option 2: Large heap to minimize GC - RECOMMENDED
                .jvmArgs("-Xms4g", "-Xmx4g", "-XX:+UseG1GC", "-XX:MaxGCPauseMillis=1000")
                // Option 3: Alternative - Disable explicit GC calls
                // .jvmArgs("-XX:+DisableExplicitGC", "-Xms4g", "-Xmx4g")
                .build();

        Collection<RunResult> results = new Runner(opt).run();

        // Use custom statistics formatter for formatted output
        JmhStatisticsResultFormat formatter = new JmhStatisticsResultFormat(System.out);
        System.out.println("\n=== JMH Benchmark Statistics (GC Minimized) ===");
        formatter.writeOut(results);
        formatter.close();
    }

    // ====================================================================
    // Obsolete tests with the latest Cangjie vs Java resuts (Linux x86-64)
    // ====================================================================

    //                 Case                 |                           Cangjie                           |                          Java                          |  Ratio
    //                                      |   Mean  |   P50   |   P95   |   P99    | Err (μs) | Err (%) |  Mean  |  P50   |  P95   |  P99   | Err (μs) | Err (%) | C/J (×)
    // -------------------------------------+---------+---------+---------+----------+----------+---------+--------+--------+--------+--------+----------+---------+--------
    // Allocate Array of Int64              | 1.321   | 1.323   | 2.017   | 10.252   | 0.007    | 0.501   | 0.837  | 0.834  | 0.846  | 0.846  | 0.020    | 2.417   | 1.578
    // Allocate Array of Float64            | 1.317   | 1.323   | 1.679   | 2.289    | 0.009    | 0.703   | 0.829  | 0.830  | 0.843  | 0.843  | 0.038    | 4.552   | 1.588
    // Allocate ArrayList of Int64          | 4.535   | 4.550   | 4.978   | 6.672    | 0.006    | 0.138   | 3.175  | 2.881  | 3.773  | 3.773  | 1.288    | 40.583  | 1.428
    // Allocate ArrayList of Float64        | 1.896   | 1.899   | 3.851   | 5.725    | 0.010    | 0.516   | 4.265  | 4.041  | 4.769  | 4.769  | 1.081    | 25.334  | 0.445
    // Access map (int keys)                | 1.473   | 1.495   | 1.580   | 2.193    | 0.022    | 1.445   | 1.167  | 1.151  | 1.279  | 1.279  | 0.175    | 15.015  | 1.262
    // Array random access                  | 0.039   | 0.039   | 0.042   | 0.048    | 0.000    | 0.154   | 0.053  | 0.055  | 0.055  | 0.055  | 0.010    | 19.355  | 0.742
    // ArrayList random access              | 0.059   | 0.059   | 0.060   | 0.064    | 0.000    | 0.114   | 0.105  | 0.105  | 0.106  | 0.106  | 0.000    | 0.270   | 0.557
    // Iterate map entries                  | 0.297   | 0.299   | 0.309   | 0.334    | 0.002    | 0.741   | 1.268  | 1.259  | 1.308  | 1.308  | 0.059    | 4.636   | 0.235
    // String equals many duplicates        | 12.654  | 12.606  | 13.200  | 14.748   | 0.025    | 0.197   | 6.056  | 6.107  | 6.117  | 6.117  | 0.243    | 4.014   | 2.090
    // String concatenation (interpolation) | 2.772   | 2.783   | 3.314   | 3.511    | 0.008    | 0.301   |        |        |        |        |          |         |
    // Parse JSON (file)                    | 379.654 | 415.170 | 524.870 | 3743.796 | 20.417   | 4.918   | 93.692 | 93.603 | 94.304 | 94.304 | 1.036    | 1.105   | 4.052
    // Parse JSON (string)                  | 289.909 | 279.879 | 387.960 | 1787.384 | 11.463   | 4.096   | 80.504 | 80.720 | 83.947 | 83.947 | 6.291    | 7.815   | 3.601
    // Regex pattern matching               | 25.049  | 25.063  | 25.577  | 26.276   | 0.037    | 0.146   | 20.756 | 20.771 | 21.688 | 21.688 | 1.608    | 7.749   | 1.207
    // Domain validation                    | 17.291  | 19.330  | 88.197  | 98.089   | 0.762    | 3.941   | 4.963  | 4.913  | 5.070  | 5.070  | 0.232    | 4.677   | 3.484
    // Inet address validation              | 17.999  | 22.612  | 120.727 | 156.047  | 2.003    | 8.859   | 2.552  | 2.553  | 2.598  | 2.598  | 0.085    | 3.327   | 7.054
    // Enum validation                      | 25.961  | 25.652  | 41.248  | 61.476   | 0.244    | 0.952   | 1.825  | 1.826  | 1.845  | 1.845  | 0.053    | 2.891   | 14.228
    // -------------------------------------+---------+---------+---------+----------+----------+---------+--------+--------+--------+--------+----------+---------+--------
    //

    // @Fork(2)
    // @Warmup(iterations = 1, time = 1)
    // @Measurement(iterations = 3, time = 2)
    // @Benchmark
    // public void allocateArrayInt(JobsState state, Blackhole bh) {
    //     state.arrayInt.runIteration();
    //     bh.consume(state.arrayInt.getChecksum());
    // }

    // @Fork(2)
    // @Warmup(iterations = 1, time = 1)
    // @Measurement(iterations = 3, time = 2)
    // @Benchmark
    // public void allocateArrayFloat(JobsState state, Blackhole bh) {
    //     state.arrayFloat.runIteration();
    //     bh.consume(state.arrayFloat.getChecksum());
    // }

    // @Fork(2)
    // @Warmup(iterations = 1, time = 1)
    // @Measurement(iterations = 3, time = 2)
    // @Benchmark
    // public void allocateArrayListInt(JobsState state, Blackhole bh) {
    //     state.arrayListInt.runIteration();
    //     bh.consume(state.arrayListInt.getChecksum());
    // }

    // @Fork(2)
    // @Warmup(iterations = 1, time = 1)
    // @Measurement(iterations = 3, time = 2)
    // @Benchmark
    // public void allocateArrayListFloat(JobsState state, Blackhole bh) {
    //     state.arrayListFloat.runIteration();
    //     bh.consume(state.arrayListFloat.getChecksum());
    // }

    // @Fork(2)
    // @Warmup(iterations = 1, time = 1)
    // @Measurement(iterations = 3, time = 2)
    // @Benchmark
    // public void accessMapByIntKey(JobsState state, Blackhole bh) {
    //     state.accessInt.runIteration();
    //     bh.consume(state.accessInt.getTotalLength());
    // }

    // @Fork(2)
    // @Warmup(iterations = 1, time = 1)
    // @Measurement(iterations = 3, time = 2)
    // @Benchmark
    // public void arrayRandomAccess(JobsState state, Blackhole bh) {
    //     state.arrayRandomAccess.runIteration();
    //     bh.consume(state.arrayRandomAccess.getChecksum());
    // }

    // @Fork(2)
    // @Warmup(iterations = 1, time = 1)
    // @Measurement(iterations = 3, time = 2)
    // @Benchmark
    // public void arrayListRandomAccess(JobsState state, Blackhole bh) {
    //     state.arrayListRandomAccess.runIteration();
    //     bh.consume(state.arrayListRandomAccess.getChecksum());
    // }

    // @Fork(2)
    // @Warmup(iterations = 1, time = 1)
    // @Measurement(iterations = 3, time = 2)
    // @Benchmark
    // public void iterateMapEntries(JobsState state, Blackhole bh) {
    //     state.iterateMapEntries.runIteration();
    //     bh.consume(state.iterateMapEntries.getEntryCount());
    // }

    // @Fork(2)
    // @Warmup(iterations = 1, time = 1)
    // @Measurement(iterations = 3, time = 2)
    // @Benchmark
    // public void stringEqualsManyDuplicates(JobsState state, Blackhole bh) {
    //     state.stringEqualsManyDuplicates.runIteration();
    //     bh.consume(state.stringEqualsManyDuplicates.getComparisonCount());
    // }

    // @Fork(2)
    // @Warmup(iterations = 1, time = 1)
    // @Measurement(iterations = 3, time = 2)
    // @Benchmark
    // public void parseJsonFromFile(JobsState state, Blackhole bh) {
    //     state.parseFromFile.runIteration();
    //     bh.consume(state.parseFromFile.getLastCount());
    // }

    // @Fork(2)
    // @Warmup(iterations = 1, time = 1)
    // @Measurement(iterations = 3, time = 2)
    // @Benchmark
    // public void parseJsonFromString(JobsState state, Blackhole bh) {
    //     state.parseFromString.runIteration();
    //     bh.consume(state.parseFromString.getLastCount());
    // }

    // @Fork(2)
    // @Warmup(iterations = 1, time = 1)
    // @Measurement(iterations = 3, time = 2)
    // @Benchmark
    // public void domainValidation(JobsState state, Blackhole bh) {
    //     state.domainJob.runIteration();
    //     bh.consume(state.domainJob.getValidationCount());
    // }

    // @Fork(2)
    // @Warmup(iterations = 1, time = 1)
    // @Measurement(iterations = 3, time = 2)
    // @Benchmark
    // public void inetAddressValidation(JobsState state, Blackhole bh) {
    //     state.inet.runIteration();
    //     bh.consume(state.inet.getValidationCount());
    // }

    // @Fork(2)
    // @Warmup(iterations = 1, time = 1)
    // @Measurement(iterations = 3, time = 2)
    // @Benchmark
    // public void regexPatternMatching(JobsState state, Blackhole bh) {
    //     state.regex.runIteration();
    //     bh.consume(state.regex.getMatchCount());
    // }

    // @Fork(2)
    // @Warmup(iterations = 1, time = 1)
    // @Measurement(iterations = 3, time = 2)
    // @Benchmark
    // public void enumValidation(JobsState state, Blackhole bh) {
    //     state.enumJob.runIteration();
    //     bh.consume(state.enumJob.getValidationCount());
    // }
}
