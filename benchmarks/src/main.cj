package jsonschemavalidatorbenchmarks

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
    // TODO: Uncomment "measureValidateDocuments" when all JsonSchema methods are implemented.

    // benchmarkValidator(500)

    // TODO: Remove this when all JsonSchema methods are implemented.
    // This code fragment is just a PoC of the benchmark test.
    // For now just benchmark native Cangjie JSON parser.
    benchmarkNativeJsonParser(5000)
}
