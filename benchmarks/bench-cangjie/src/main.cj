package jsonschemavalidatorbenchmarks

import jsonschemavalidatorbenchmarks.jobs.AccessMapByIntKeyJob
import jsonschemavalidatorbenchmarks.jobs.AccessMapByStringKeyJob
import jsonschemavalidatorbenchmarks.jobs.ArrayFloatAllocationJob
import jsonschemavalidatorbenchmarks.jobs.ArrayIntAllocationJob
import jsonschemavalidatorbenchmarks.jobs.ArrayListFloatAllocationJob
import jsonschemavalidatorbenchmarks.jobs.ArrayListIntAllocationJob
import jsonschemavalidatorbenchmarks.jobs.ArrayListStringAllocationJob
import jsonschemavalidatorbenchmarks.jobs.ArrayStringAllocationJob
import jsonschemavalidatorbenchmarks.jobs.BenchmarkJob
import jsonschemavalidatorbenchmarks.jobs.DomainValidatorJob
import jsonschemavalidatorbenchmarks.jobs.EnumValidatorJob
import jsonschemavalidatorbenchmarks.jobs.InetAddressValidatorJob
import jsonschemavalidatorbenchmarks.jobs.ParseJsonFromFileJob
import jsonschemavalidatorbenchmarks.jobs.ParseJsonFromStringJob
import jsonschemavalidatorbenchmarks.jobs.RegexPatternMatchingJob
import jsonschemavalidatorbenchmarks.jobs.SchemaValidationDraft201909Job
import jsonschemavalidatorbenchmarks.jobs.SchemaValidationDraft202012Job
import jsonschemavalidatorbenchmarks.jobs.SchemaValidationDraft4Job
import jsonschemavalidatorbenchmarks.jobs.SchemaValidationDraft6Job
import jsonschemavalidatorbenchmarks.jobs.SchemaValidationDraft7Job
import jsonschemavalidatorbenchmarks.jobs.SchemaValidationInvalidDraft4Job
import jsonschemavalidatorbenchmarks.jobs.SchemaValidationInvalidDraft6Job
import jsonschemavalidatorbenchmarks.jobs.SchemaValidationInvalidDraft7Job
import jsonschemavalidatorbenchmarks.jobs.SchemaValidationInvalidDraft201909Job
import jsonschemavalidatorbenchmarks.jobs.SchemaValidationInvalidDraft202012Job
import jsonschemavalidatorbenchmarks.jobs.DomainValidatorJob
import jsonschemavalidatorbenchmarks.jobs.StringOperationsJob
import jsonschemavalidatorbenchmarks.jobs.IterateMapEntriesJob
import jsonschemavalidatorbenchmarks.jobs.ArrayRandomAccessJob
import jsonschemavalidatorbenchmarks.jobs.ArrayListRandomAccessJob
import jsonschemavalidatorbenchmarks.jobs.StringConcatenationJob
import jsonschemavalidatorbenchmarks.jobs.StringConcatenationPlusJob
import jsonschemavalidatorbenchmarks.jobs.StringReplaceJob
import jsonschemavalidatorbenchmarks.jobs.StringEqualsJob
import jsonschemavalidatorbenchmarks.jobs.StringEqualsManyDuplicatesJob
import jsonschemavalidatorbenchmarks.jobs.StringEqualsLongJob
import jsonschemavalidatorbenchmarks.jobs.StringEqualsManyDuplicatesLongJob

// Benchmarks can be obtained by two different ways.
//
// 1. cjpm run
//   - executes "main" function and prints total execution time and average iteration time.
//
// 2. cjpm bench
//   - executes test from this project and prints table with
//     - median latency,
//     - confidence interval
//     - coefficient of variation of the median
//     - mean latency
//
main(): Unit {
    runJob(
        "Access Map By Int Key",
        AccessMapByIntKeyJob(),
        numberOfWarmupIterations: 60000,
        numberOfIterations: 120000
    )
    runJob(
        "Access Map By String Key",
        AccessMapByStringKeyJob(),
        numberOfWarmupIterations: 60000,
        numberOfIterations: 120000
    )
    runJob("String operations", StringOperationsJob(), numberOfWarmupIterations: 60000, numberOfIterations: 120000)
    runJob("String concatenation", StringConcatenationJob(), numberOfWarmupIterations: 60000, numberOfIterations: 120000)
    runJob(
        "String concatenation plus",
        StringConcatenationPlusJob(),
        numberOfWarmupIterations: 60000,
        numberOfIterations: 120000
    )
    runJob("String replace", StringReplaceJob(), numberOfWarmupIterations: 60000, numberOfIterations: 120000)
    runJob("String equals", StringEqualsJob(), numberOfWarmupIterations: 60000, numberOfIterations: 120000)
    runJob("String equals many duplicates", StringEqualsManyDuplicatesJob(), numberOfWarmupIterations: 60000,
        numberOfIterations: 120000)
    runJob("String equals long", StringEqualsLongJob(), numberOfWarmupIterations: 60000, numberOfIterations: 120000)
    runJob("String equals many duplicates long", StringEqualsManyDuplicatesLongJob(), numberOfWarmupIterations: 60000,
        numberOfIterations: 120000)
    runJob("Iterate map entries", IterateMapEntriesJob(), numberOfWarmupIterations: 60000, numberOfIterations: 120000)
    runJob("Array random access", ArrayRandomAccessJob(), numberOfWarmupIterations: 60000, numberOfIterations: 120000)
    runJob("ArrayList random access", ArrayListRandomAccessJob())
    runJob("Allocate Array<String>", ArrayStringAllocationJob())
    runJob("Allocate Array<Int64>", ArrayIntAllocationJob())
    runJob("Allocate Array<Float64>", ArrayFloatAllocationJob())
    runJob("Allocate ArrayList<String>", ArrayListStringAllocationJob())
    runJob("Allocate ArrayList<Int64>", ArrayListIntAllocationJob())
    runJob("Allocate ArrayList<Float64>", ArrayListFloatAllocationJob())
    runJob("Parse JSON from file", ParseJsonFromFileJob())
    runJob("Parse JSON from string", ParseJsonFromStringJob())
    runJob("Inet Address Validator", InetAddressValidatorJob())
    runJob("Regex pattern matching", RegexPatternMatchingJob())
    runJob("Enum validation", EnumValidatorJob())
    runJob("Domain validation", DomainValidatorJob())
    runJob("Schema validation Draft 4", SchemaValidationDraft4Job())
    runJob("Schema validation Draft 6", SchemaValidationDraft6Job())
    runJob("Schema validation Draft 7", SchemaValidationDraft7Job())
    runJob("Schema validation Draft 2019-09", SchemaValidationDraft201909Job())
    runJob("Schema validation Draft 2020-12", SchemaValidationDraft202012Job())
    runJob("Schema validation invalid Draft 4", SchemaValidationInvalidDraft4Job())
    runJob("Schema validation invalid Draft 6", SchemaValidationInvalidDraft6Job())
    runJob("Schema validation invalid Draft 7", SchemaValidationInvalidDraft7Job())
    runJob("Schema validation invalid Draft 2019-09", SchemaValidationInvalidDraft201909Job())
    runJob("Schema validation invalid Draft 2020-12", SchemaValidationInvalidDraft202012Job())
    println("====================")
}

const DEFAULT_NUMBER_OF_WARMUP_ITERATIONS: Int64 = 1500 //cjlint-ignore !G.VAR.02 // Prefer variable to follow the principle of minimizing scope.
const DEFAULT_NUMBER_OF_ITERATIONS: Int64 = 3000 //cjlint-ignore !G.VAR.02 // Prefer variable to follow the principle of minimizing scope.

private func runJob(
    name: String,
    job: BenchmarkJob,
    numberOfWarmupIterations!: Int64 = DEFAULT_NUMBER_OF_WARMUP_ITERATIONS,
    numberOfIterations!: Int64 = DEFAULT_NUMBER_OF_ITERATIONS
): Unit {
    println("====================")
    BenchmarkRunner.printResult(name, BenchmarkRunner.run(job, numberOfWarmupIterations, numberOfIterations))
}
