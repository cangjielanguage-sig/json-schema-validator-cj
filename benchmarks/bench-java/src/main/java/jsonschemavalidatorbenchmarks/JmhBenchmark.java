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

import java.io.IOException;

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
import java.util.Map;
import java.util.Set;


@BenchmarkMode(Mode.AverageTime)
@OutputTimeUnit(TimeUnit.MICROSECONDS)
public class JmhBenchmark {

    @State(Scope.Thread)
    public static class JobsState {
        public final AccessMapByIntKeyJob accessInt = new AccessMapByIntKeyJob();
        public final AccessMapByStringKeyJob accessString = new AccessMapByStringKeyJob();
        public final ArrayStringAllocationJob arrayString = new ArrayStringAllocationJob();
        public final ArrayIntAllocationJob arrayInt = new ArrayIntAllocationJob();
        public final ArrayFloatAllocationJob arrayFloat = new ArrayFloatAllocationJob();
        public final ArrayListStringAllocationJob arrayListString = new ArrayListStringAllocationJob();
        public final ArrayListIntAllocationJob arrayListInt = new ArrayListIntAllocationJob();
        public final ArrayListFloatAllocationJob arrayListFloat = new ArrayListFloatAllocationJob();
        public final ParseJsonFromFileJob parseFromFile = new ParseJsonFromFileJob();
        public final ParseJsonFromStringJob parseFromString = new ParseJsonFromStringJob();
        public final RegexPatternMatchingJob regex = new RegexPatternMatchingJob();
        public final InetAddressValidatorJob inet = new InetAddressValidatorJob();
        public final EnumValidatorJob enumJob = new EnumValidatorJob();
        public final DomainValidatorJob domainJob = new DomainValidatorJob();
        public final StringOperationsJob stringOps = new StringOperationsJob();
        public final IterateMapEntriesJob iterateMapEntries = new IterateMapEntriesJob();
        public final ArrayRandomAccessJob arrayRandomAccess = new ArrayRandomAccessJob();
        public final ArrayListRandomAccessJob arrayListRandomAccess = new ArrayListRandomAccessJob();
        public final StringConcatenationJob stringConcatenation = new StringConcatenationJob();
        public final StringReplaceJob stringReplace = new StringReplaceJob();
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
    @Warmup(iterations = 1, time = 3)
    @Measurement(iterations = 3, time = 3)
    @Benchmark
    public void schemaValidateDraft4(SchemaJobsState state) {
        state.draft4.runIteration();
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 3)
    @Measurement(iterations = 3, time = 3)
    @Benchmark
    public void schemaValidateDraft6(SchemaJobsState state) {
        state.draft6.runIteration();
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 3)
    @Measurement(iterations = 3, time = 3)
    @Benchmark
    public void schemaValidateDraft7(SchemaJobsState state) {
        state.draft7.runIteration();
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 3)
    @Measurement(iterations = 3, time = 3)
    @Benchmark
    public void schemaValidateDraft201909(SchemaJobsState state) {
        state.draft2019_09.runIteration();
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 3)
    @Measurement(iterations = 3, time = 3)
    @Benchmark
    public void schemaValidateDraft202012(SchemaJobsState state) {
        state.draft2020_12.runIteration();
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 3)
    @Measurement(iterations = 3, time = 3)
    @Benchmark
    public void parseJsonFromFile(JobsState state, Blackhole bh) {
        state.parseFromFile.runIteration();
        bh.consume(state.parseFromFile.getLastCount());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 3)
    @Measurement(iterations = 3, time = 3)
    @Benchmark
    public void parseJsonFromString(JobsState state, Blackhole bh) {
        state.parseFromString.runIteration();
        bh.consume(state.parseFromString.getLastCount());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 3)
    @Measurement(iterations = 3, time = 3)
    @Benchmark
    public void regexPatternMatching(JobsState state) {
        state.regex.runIteration();
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 3)
    @Measurement(iterations = 3, time = 3)
    @Benchmark
    public void domainValidation(JobsState state) {
        state.domainJob.runIteration();
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 3)
    @Measurement(iterations = 3, time = 3)
    @Benchmark
    public void inetAddressValidation(JobsState state) {
        state.inet.runIteration();
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 3)
    @Measurement(iterations = 3, time = 3)
    @Benchmark
    public void enumValidation(JobsState state) {
        state.enumJob.runIteration();
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 3)
    @Measurement(iterations = 3, time = 3)
    @Benchmark
    public void accessMapByIntKey(JobsState state) {
        state.accessInt.runIteration();
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 3)
    @Measurement(iterations = 3, time = 3)
    @Benchmark
    public void accessMapByStringKey(JobsState state) {
        state.accessString.runIteration();
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 3)
    @Measurement(iterations = 3, time = 3)
    @Benchmark
    public void stringOperations(JobsState state) {
        state.stringOps.runIteration();
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 3)
    @Measurement(iterations = 3, time = 3)
    @Benchmark
    public void iterateMapEntries(JobsState state) {
        state.iterateMapEntries.runIteration();
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 3)
    @Measurement(iterations = 3, time = 3)
    @Benchmark
    public void arrayRandomAccess(JobsState state) {
        state.arrayRandomAccess.runIteration();
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 3)
    @Measurement(iterations = 3, time = 3)
    @Benchmark
    public void arrayListRandomAccess(JobsState state) {
        state.arrayListRandomAccess.runIteration();
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 3)
    @Measurement(iterations = 3, time = 3)
    @Benchmark
    public void stringConcatenation(JobsState state) {
        state.stringConcatenation.runIteration();
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 3)
    @Measurement(iterations = 3, time = 3)
    @Benchmark
    public void stringReplace(JobsState state) {
        state.stringReplace.runIteration();
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 3)
    @Measurement(iterations = 3, time = 3)
    @Benchmark
    public void allocateArrayString(JobsState state) {
        state.arrayString.runIteration();
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 3)
    @Measurement(iterations = 3, time = 3)
    @Benchmark
    public void allocateArrayInt(JobsState state) {
        state.arrayInt.runIteration();
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 3)
    @Measurement(iterations = 3, time = 3)
    @Benchmark
    public void allocateArrayFloat(JobsState state) {
        state.arrayFloat.runIteration();
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 3)
    @Measurement(iterations = 3, time = 3)
    @Benchmark
    public void allocateArrayListString(JobsState state) {
        state.arrayListString.runIteration();
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 3)
    @Measurement(iterations = 3, time = 3)
    @Benchmark
    public void allocateArrayListInt(JobsState state) {
        state.arrayListInt.runIteration();
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 3)
    @Measurement(iterations = 3, time = 3)
    @Benchmark
    public void allocateArrayListFloat(JobsState state) {
        state.arrayListFloat.runIteration();
    }

    public static void main(String[] args) throws RunnerException {
        try {
            java.nio.file.Files.createDirectories(java.nio.file.Paths.get("build/reports/jmh"));
        } catch (Exception ignored) {
        }

        Options opt = new OptionsBuilder()
                .include(JmhBenchmark.class.getSimpleName())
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
}
