package jsonschemavalidatorbenchmarks.jobs

import std.collection.ArrayList
import std.core.StringBuilder

public class ArrayListStringAllocationJob <: BenchmarkJob {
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
        let values = ArrayList<String>(n)

        var i: Int64 = 0
        while (i < n) {
            values.add("x")
            i++
        }

        sink = values[n - 1]
    }
}
