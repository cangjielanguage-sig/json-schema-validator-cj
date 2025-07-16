package jsonschemavalidatorbenchmarks

import std.time.{MonoTime}

func benchmark(action: (i: Int64) -> Unit, numberOfIterations: Int64): Unit {
    let begin = MonoTime.now()
    action(0)

    var firstIterationSpan = MonoTime.now() - begin;

    for (i in 1 .. numberOfIterations) {
        action(i)
    }

    let totalSpan = MonoTime.now() - begin

    println("Number of iterations: ${numberOfIterations}")

    println("Total time:")
    println("  - ${totalSpan.toMicroseconds()} ms")
    println("  - ${totalSpan.toNanoseconds()} ns")

    println("First iteration time:");
    println("  - ${firstIterationSpan.toMicroseconds()} ms")
    println("  - ${firstIterationSpan.toNanoseconds()} ns")

    println("Average iteration time:")
    println("  - ${totalSpan.toMicroseconds()/numberOfIterations} ms")
    println("  - ${totalSpan.toNanoseconds()/numberOfIterations} ns")
}
