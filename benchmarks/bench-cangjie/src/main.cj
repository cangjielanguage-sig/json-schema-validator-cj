package jsonschemavalidatorbenchmarks

import jsonschemavalidatorbenchmarks.jobs.AccessMapByIntKeyJob
import jsonschemavalidatorbenchmarks.jobs.AccessMapByStringKeyJob
import jsonschemavalidatorbenchmarks.jobs.EnumValidatorJob
import jsonschemavalidatorbenchmarks.jobs.BenchmarkJob
import jsonschemavalidatorbenchmarks.jobs.InetAddressValidatorJob
import jsonschemavalidatorbenchmarks.jobs.ParseJsonFromFileJob
import jsonschemavalidatorbenchmarks.jobs.ParseJsonFromStringJob
import jsonschemavalidatorbenchmarks.jobs.RegexPatternMatchingJob
import jsonschemavalidatorbenchmarks.jobs.SchemaValidationDraft201909Job
import jsonschemavalidatorbenchmarks.jobs.SchemaValidationDraft202012Job
import jsonschemavalidatorbenchmarks.jobs.SchemaValidationDraft4Job
import jsonschemavalidatorbenchmarks.jobs.SchemaValidationDraft6Job
import jsonschemavalidatorbenchmarks.jobs.SchemaValidationDraft7Job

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
    runJob("Access Map By Int Key", AccessMapByIntKeyJob())
    runJob("Access Map By String Key", AccessMapByStringKeyJob())
    runJob("Parse JSON from file", ParseJsonFromFileJob())
    runJob("Parse JSON from string", ParseJsonFromStringJob())
    runJob("Inet Address Validator", InetAddressValidatorJob())
    runJob("Regex pattern matching", RegexPatternMatchingJob())
    runJob("Enum validation", EnumValidatorJob())
    runJob("Schema validation Draft 4", SchemaValidationDraft4Job())
    runJob("Schema validation Draft 6", SchemaValidationDraft6Job())
    runJob("Schema validation Draft 7", SchemaValidationDraft7Job())
    runJob("Schema validation Draft 2019-09", SchemaValidationDraft201909Job())
    runJob("Schema validation Draft 2020-12", SchemaValidationDraft202012Job())
    println("====================")
}

private func runJob(name: String, job: BenchmarkJob): Unit {
    println("====================")
    BenchmarkRunner.printResult(name, BenchmarkRunner.run(job, 1500, 3000))
}
