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
import jsonschemavalidatorbenchmarks.jobs.SchemaValidationInvalidDraft4Job;
import jsonschemavalidatorbenchmarks.jobs.SchemaValidationInvalidDraft6Job;
import jsonschemavalidatorbenchmarks.jobs.SchemaValidationInvalidDraft7Job;
import jsonschemavalidatorbenchmarks.jobs.SchemaValidationInvalidDraft201909Job;
import jsonschemavalidatorbenchmarks.jobs.SchemaValidationInvalidDraft202012Job;
import jsonschemavalidatorbenchmarks.jobs.StringOperationsJob;
import jsonschemavalidatorbenchmarks.jobs.IterateMapEntriesJob;
import jsonschemavalidatorbenchmarks.jobs.ArrayRandomAccessJob;
import jsonschemavalidatorbenchmarks.jobs.ArrayListRandomAccessJob;
import jsonschemavalidatorbenchmarks.jobs.StringConcatenationJob;
import jsonschemavalidatorbenchmarks.jobs.StringReplaceJob;
import jsonschemavalidatorbenchmarks.jobs.StringEqualsJob;
import jsonschemavalidatorbenchmarks.jobs.StringEqualsManyDuplicatesJob;
import jsonschemavalidatorbenchmarks.jobs.StringEqualsLongJob;
import jsonschemavalidatorbenchmarks.jobs.StringEqualsManyDuplicatesLongJob;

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
        public final StringEqualsJob stringEquals = new StringEqualsJob();
        public final StringEqualsManyDuplicatesJob stringEqualsManyDuplicates = new StringEqualsManyDuplicatesJob();
        public final StringEqualsLongJob stringEqualsLong = new StringEqualsLongJob();
        public final StringEqualsManyDuplicatesLongJob stringEqualsManyDuplicatesLong = new StringEqualsManyDuplicatesLongJob();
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

    @State(Scope.Thread)
    public static class SchemaJobsInvalidState {
        public final SchemaValidationInvalidDraft4Job draft4;
        public final SchemaValidationInvalidDraft6Job draft6;
        public final SchemaValidationInvalidDraft7Job draft7;
        public final SchemaValidationInvalidDraft201909Job draft2019_09;
        public final SchemaValidationInvalidDraft202012Job draft2020_12;

        public SchemaJobsInvalidState() {
            try {
                draft4 = new SchemaValidationInvalidDraft4Job();
                draft6 = new SchemaValidationInvalidDraft6Job();
                draft7 = new SchemaValidationInvalidDraft7Job();
                draft2019_09 = new SchemaValidationInvalidDraft201909Job();
                draft2020_12 = new SchemaValidationInvalidDraft202012Job();
            } catch (IOException e) {
                throw new RuntimeException("Failed to initialize invalid schema validation jobs", e);
            }
        }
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

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void schemaValidateInvalidDraft4(SchemaJobsInvalidState state, Blackhole bh) {
        state.draft4.runIteration();
        bh.consume(state.draft4.getValidationCount());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void schemaValidateInvalidDraft6(SchemaJobsInvalidState state, Blackhole bh) {
        state.draft6.runIteration();
        bh.consume(state.draft6.getValidationCount());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void schemaValidateInvalidDraft7(SchemaJobsInvalidState state, Blackhole bh) {
        state.draft7.runIteration();
        bh.consume(state.draft7.getValidationCount());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void schemaValidateInvalidDraft201909(SchemaJobsInvalidState state, Blackhole bh) {
        state.draft2019_09.runIteration();
        bh.consume(state.draft2019_09.getValidationCount());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void schemaValidateInvalidDraft202012(SchemaJobsInvalidState state, Blackhole bh) {
        state.draft2020_12.runIteration();
        bh.consume(state.draft2020_12.getValidationCount());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void parseJsonFromFile(JobsState state, Blackhole bh) {
        state.parseFromFile.runIteration();
        bh.consume(state.parseFromFile.getLastCount());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void parseJsonFromString(JobsState state, Blackhole bh) {
        state.parseFromString.runIteration();
        bh.consume(state.parseFromString.getLastCount());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void regexPatternMatching(JobsState state, Blackhole bh) {
        state.regex.runIteration();
        bh.consume(state.regex.getMatchCount());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void domainValidation(JobsState state, Blackhole bh) {
        state.domainJob.runIteration();
        bh.consume(state.domainJob.getValidationCount());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void inetAddressValidation(JobsState state, Blackhole bh) {
        state.inet.runIteration();
        bh.consume(state.inet.getValidationCount());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void enumValidation(JobsState state, Blackhole bh) {
        state.enumJob.runIteration();
        bh.consume(state.enumJob.getValidationCount());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void accessMapByIntKey(JobsState state, Blackhole bh) {
        state.accessInt.runIteration();
        bh.consume(state.accessInt.getTotalLength());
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
    public void iterateMapEntries(JobsState state, Blackhole bh) {
        state.iterateMapEntries.runIteration();
        bh.consume(state.iterateMapEntries.getEntryCount());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void arrayRandomAccess(JobsState state, Blackhole bh) {
        state.arrayRandomAccess.runIteration();
        bh.consume(state.arrayRandomAccess.getChecksum());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void arrayListRandomAccess(JobsState state, Blackhole bh) {
        state.arrayListRandomAccess.runIteration();
        bh.consume(state.arrayListRandomAccess.getChecksum());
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
    public void stringEqualsManyDuplicates(JobsState state, Blackhole bh) {
        state.stringEqualsManyDuplicates.runIteration();
        bh.consume(state.stringEqualsManyDuplicates.getComparisonCount());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void stringEqualsLong(JobsState state, Blackhole bh) {
        state.stringEqualsLong.runIteration();
        bh.consume(state.stringEqualsLong.getComparisonCount());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void stringEqualsManyDuplicatesLong(JobsState state, Blackhole bh) {
        state.stringEqualsManyDuplicatesLong.runIteration();
        bh.consume(state.stringEqualsManyDuplicatesLong.getComparisonCount());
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
    public void allocateArrayInt(JobsState state, Blackhole bh) {
        state.arrayInt.runIteration();
        bh.consume(state.arrayInt.getChecksum());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void allocateArrayFloat(JobsState state, Blackhole bh) {
        state.arrayFloat.runIteration();
        bh.consume(state.arrayFloat.getChecksum());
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
    public void allocateArrayListInt(JobsState state, Blackhole bh) {
        state.arrayListInt.runIteration();
        bh.consume(state.arrayListInt.getChecksum());
    }

    @Fork(2)
    @Warmup(iterations = 1, time = 1)
    @Measurement(iterations = 3, time = 2)
    @Benchmark
    public void allocateArrayListFloat(JobsState state, Blackhole bh) {
        state.arrayListFloat.runIteration();
        bh.consume(state.arrayListFloat.getChecksum());
    }

    public static void main(String[] args) throws RunnerException {
        try {
            java.nio.file.Files.createDirectories(java.nio.file.Paths.get("build/reports/jmh"));
        } catch (Exception ignored) {
        }

        Options opt = new OptionsBuilder()
                .include(JmhBenchmark.class.getSimpleName())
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
}
