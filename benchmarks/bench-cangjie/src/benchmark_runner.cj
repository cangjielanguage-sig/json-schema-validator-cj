package jsonschemavalidatorbenchmarks

import std.time.{MonoTime}
import jsonschemavalidatorbenchmarks.jobs.{BenchmarkJob}

class BenchmarkRunner {
    func run(benchmarkJob: BenchmarkJob, numberOfIterations: Int64): BenchmarkResult {
        return benchmark({ i: Int64 => benchmarkJob.runIteration(i)}, numberOfIterations)
    }

    func benchmark(action: (i: Int64) -> Unit, numberOfIterations: Int64): BenchmarkResult {
        let begin = MonoTime.now()
        action(0)

        var firstIterationDuration = MonoTime.now() - begin;
        for (i in 1 .. numberOfIterations) {
            action(i)
        }
        let totalDuration = MonoTime.now() - begin

        return BenchmarkResult(numberOfIterations, firstIterationDuration, totalDuration)
    }

    func printResult(benchmarkName: String, benchmarkResult: BenchmarkResult): Unit {
        let avgIterationDurationMili = Float64(benchmarkResult.totalDuration.toMilliseconds())/(Float64(benchmarkResult.numberOfIterations))
        let avgIterationDurationMicro = Float64(benchmarkResult.totalDuration.toMicroseconds())/(Float64(benchmarkResult.numberOfIterations))

        println("\n" + benchmarkName)
        println("         Iterations: ${benchmarkResult.numberOfIterations}")
        println("    First iteration: ${benchmarkResult.firstIterationDuration.toMilliseconds()} ms")
        println("                   : ${benchmarkResult.firstIterationDuration.toMicroseconds()} us")
        println("  Average iteration: ${avgIterationDurationMili} ms")
        println("                   : ${avgIterationDurationMicro} us")
        println("         Total time: ${benchmarkResult.totalDuration.toMilliseconds()} ms")
        println("                   : ${benchmarkResult.totalDuration.toMicroseconds()} us")
    }
}
