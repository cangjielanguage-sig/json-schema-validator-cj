package jsonschemavalidatorbenchmarks

import std.time.{MonoTime}
import jsonschemavalidatorbenchmarks.jobs.{BenchmarkJob}

class BenchmarkRunner {
    public static func run(benchmarkJob: BenchmarkJob, numberOfWarmupIterations: Int64, numberOfIterations: Int64): BenchmarkResult {
        let firstIterationDuration = measure(benchmarkJob.runIteration)

        // Warmup iterations are used to avoid cold start effects.
        let warmupDuration = measure({
            => for (i in 1..numberOfWarmupIterations) {
                benchmarkJob.runIteration()
            }
        })

        let benchmarkDuration = measure({
            => for (i in 1..numberOfIterations) {
                benchmarkJob.runIteration()
            }
        })

        return BenchmarkResult(numberOfIterations, firstIterationDuration, warmupDuration, benchmarkDuration)
    }

    public static func printResult(benchmarkName: String, benchmarkResult: BenchmarkResult): Unit {
        let avgIterationDurationMili = Float64(benchmarkResult.benchmarkDuration.toMilliseconds()) / (Float64(benchmarkResult
            .numberOfIterations))
        let avgIterationDurationMicro = Float64(benchmarkResult.benchmarkDuration.toMicroseconds()) / (Float64(benchmarkResult
            .numberOfIterations))

        println(benchmarkName)
        println("    # of Iterations: ${benchmarkResult.numberOfIterations}")
        println("         Total time: ${benchmarkResult.benchmarkDuration.toMilliseconds()} ms")
        println("                   : ${benchmarkResult.benchmarkDuration.toMicroseconds()} us")
        println("    First iteration: ${benchmarkResult.firstIterationDuration.toMilliseconds()} ms")
        println("                   : ${benchmarkResult.firstIterationDuration.toMicroseconds()} us")
        println("  Average iteration: ${avgIterationDurationMili} ms")
        println("                   : ${avgIterationDurationMicro} us")
    }

    private static func measure(action: () -> Unit): Duration {
        let begin = MonoTime.now()
        action()
        return MonoTime.now() - begin
    }
}
