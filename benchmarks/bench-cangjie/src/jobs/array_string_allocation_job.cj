package jsonschemavalidatorbenchmarks.jobs

import std.core.StringBuilder

public class ArrayStringAllocationJob <: BenchmarkJob {
    private let itemCount: Int64
    private var sink: String = ""

    public init(itemCount!: Int64 = 2048) {
        this.itemCount = itemCount
    }

    public override func runIteration(): Unit {
        runIteration(itemCount)
    }

    public func runIteration(count: Int64): Unit {
        let n = if (count > 0) {
            count
        } else {
            itemCount
        }
        let values = Array<String>(n, repeat: "x")
        sink = values[n - 1]
    }
}
