package jsonschemavalidatorbenchmarks

import jsonschemavalidatorbenchmarks.jobs.{ParseJsonFromStringJob, ParseJsonFromFileJob, InetAddressValidatorJob, 
    RegexPatternMatchingJob, SchemaValidationJob}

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
    // println("====================")
    // BenchmarkRunner.printResult("Parse JSON from file", BenchmarkRunner.run(ParseJsonFromFileJob(), 1500, 3000))
    println("====================")
    BenchmarkRunner.printResult("Parse JSON from string", BenchmarkRunner.run(ParseJsonFromStringJob(), 1500, 3000))
    // println("====================")
    // BenchmarkRunner.printResult("Inet Address Validator", BenchmarkRunner.run(InetAddressValidatorJob(), 1500, 3000))
    // println("====================")
    // BenchmarkRunner.printResult("Regex pattern matching", BenchmarkRunner.run(RegexPatternMatchingJob(), 1500, 3000))
    // println("====================")
    // BenchmarkRunner.printResult("Schema validation", BenchmarkRunner.run(SchemaValidationJob(), 1500, 3000))
    // println("====================")
}
