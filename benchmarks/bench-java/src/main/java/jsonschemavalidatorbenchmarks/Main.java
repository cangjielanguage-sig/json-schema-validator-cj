package jsonschemavalidatorbenchmarks;

import jsonschemavalidatorbenchmarks.jobs.AccessMapByIntKeyJob;
import jsonschemavalidatorbenchmarks.jobs.AccessMapByStringKeyJob;
import jsonschemavalidatorbenchmarks.jobs.ArrayListRandomAccessJob;
import jsonschemavalidatorbenchmarks.jobs.ArrayRandomAccessJob;
import jsonschemavalidatorbenchmarks.jobs.BenchmarkJob;
import jsonschemavalidatorbenchmarks.jobs.EnumValidatorJob;
import jsonschemavalidatorbenchmarks.jobs.DomainValidatorJob;
import jsonschemavalidatorbenchmarks.jobs.InetAddressValidatorJob;
import jsonschemavalidatorbenchmarks.jobs.ArrayFloatAllocationJob;
import jsonschemavalidatorbenchmarks.jobs.ArrayIntAllocationJob;
import jsonschemavalidatorbenchmarks.jobs.ArrayListFloatAllocationJob;
import jsonschemavalidatorbenchmarks.jobs.ArrayListIntAllocationJob;
import jsonschemavalidatorbenchmarks.jobs.ArrayListStringAllocationJob;
import jsonschemavalidatorbenchmarks.jobs.ArrayStringAllocationJob;
import jsonschemavalidatorbenchmarks.jobs.IterateMapEntriesJob;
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
import jsonschemavalidatorbenchmarks.jobs.StringConcatenationJob;
import jsonschemavalidatorbenchmarks.jobs.StringOperationsJob;
import jsonschemavalidatorbenchmarks.jobs.StringReplaceJob;
import jsonschemavalidatorbenchmarks.jobs.StringEqualsJob;
import jsonschemavalidatorbenchmarks.jobs.StringEqualsManyDuplicatesJob;
import jsonschemavalidatorbenchmarks.jobs.StringEqualsLongJob;
import jsonschemavalidatorbenchmarks.jobs.StringEqualsManyDuplicatesLongJob;

import java.io.IOException;

public class Main {
    private static final int WARMUP_ITERATIONS = 1500;
    private static final int BENCHMARK_ITERATIONS = 3000;

    public static void main(String[] args) throws IOException {
        BenchmarkRunner runner = new BenchmarkRunner();

        runJob(runner, "Allocate Array<String>", new ArrayStringAllocationJob());
        runJob(runner, "Allocate Array<Long>", new ArrayIntAllocationJob());
        runJob(runner, "Allocate Array<Double>", new ArrayFloatAllocationJob());
        runJob(runner, "Allocate ArrayList<String>", new ArrayListStringAllocationJob());
        runJob(runner, "Allocate ArrayList<Long>", new ArrayListIntAllocationJob());
        runJob(runner, "Allocate ArrayList<Double>", new ArrayListFloatAllocationJob());
        runJob(runner, "Access Map by Int Key", new AccessMapByIntKeyJob(), 60000, 120000);
        runJob(runner, "Access Map by String Key", new AccessMapByStringKeyJob(), 60000, 120000);
        runJob(runner, "String operations", new StringOperationsJob(), 60000, 120000);
        runJob(runner, "String concatenation", new StringConcatenationJob(), 60000, 120000);
        runJob(runner, "String replace", new StringReplaceJob(), 60000, 120000);
        runJob(runner, "String equals", new StringEqualsJob(), 60000, 120000);
        runJob(runner, "String equals many duplicates", new StringEqualsManyDuplicatesJob(), 60000, 120000);
        runJob(runner, "String equals long", new StringEqualsLongJob(), 60000, 120000);
        runJob(runner, "String equals many duplicates long", new StringEqualsManyDuplicatesLongJob(), 60000, 120000);
        runJob(runner, "Iterate map entries", new IterateMapEntriesJob(), 60000, 120000);
        runJob(runner, "Array random access", new ArrayRandomAccessJob(), 60000, 120000);
        runJob(runner, "ArrayList random access", new ArrayListRandomAccessJob(), 60000, 120000);
        runJob(runner, "Parse JSON from file", new ParseJsonFromFileJob());
        runJob(runner, "Parse JSON from string", new ParseJsonFromStringJob());
        runJob(runner, "Inet Address Validator", new InetAddressValidatorJob());
        runJob(runner, "Regex pattern matching", new RegexPatternMatchingJob());
        runJob(runner, "Enum validation", new EnumValidatorJob());
        runJob(runner, "Domain validation", new DomainValidatorJob());
        runJob(runner, "Schema validation Draft 4", new SchemaValidationDraft4Job());
        runJob(runner, "Schema validation Draft 6", new SchemaValidationDraft6Job());
        runJob(runner, "Schema validation Draft 7", new SchemaValidationDraft7Job());
        runJob(runner, "Schema validation Draft 2019-09", new SchemaValidationDraft201909Job());
        runJob(runner, "Schema validation Draft 2020-12", new SchemaValidationDraft202012Job());
        runJob(runner, "Schema validation invalid Draft 4", new SchemaValidationInvalidDraft4Job());
        runJob(runner, "Schema validation invalid Draft 6", new SchemaValidationInvalidDraft6Job());
        runJob(runner, "Schema validation invalid Draft 7", new SchemaValidationInvalidDraft7Job());
        runJob(runner, "Schema validation invalid Draft 2019-09", new SchemaValidationInvalidDraft201909Job());
        runJob(runner, "Schema validation invalid Draft 2020-12", new SchemaValidationInvalidDraft202012Job());
        System.out.println("====================");
    }

    private static void runJob(BenchmarkRunner runner, String name, BenchmarkJob job, int numberOfWarmupIterations, int numberOfIterations) {
        System.out.println("====================");
        runner.printResult(name, runner.run(job, numberOfWarmupIterations, numberOfIterations));
    }

    private static void runJob(BenchmarkRunner runner, String name, BenchmarkJob job) {
        System.out.println("====================");
        runner.printResult(name, runner.run(job, WARMUP_ITERATIONS, BENCHMARK_ITERATIONS));
    }
}
