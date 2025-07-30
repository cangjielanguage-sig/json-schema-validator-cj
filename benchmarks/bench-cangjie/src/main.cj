package jsonschemavalidatorbenchmarks

import jsonschemavalidatorbenchmarks.jobs.{
    ParseJsonFromStringJob,
    ParseJsonFromFileJob,
    InetAddressValidatorJob,
    RegexPatternMatchingJob,
    SchemaValidationJob
}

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
    let runner = BenchmarkRunner()

    println("====================")
    runner.printResult("Parse JSON from file", runner.run(ParseJsonFromFileJob(), 10000))
    println("====================")
    runner.printResult("Parse JSON from string", runner.run(ParseJsonFromStringJob(), 10000))
    println("====================")
    runner.printResult("Inet Address Validator", runner.run(InetAddressValidatorJob(), 10000))
    println("====================")
    runner.printResult("Regex pattern matching", runner.run(RegexPatternMatchingJob(), 10000))
    println("====================")
    runner.printResult("Schema validation", runner.run(SchemaValidationJob(), 10000))
    println("====================")
}
