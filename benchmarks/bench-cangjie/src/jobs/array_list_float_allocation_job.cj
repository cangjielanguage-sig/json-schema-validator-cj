package jsonschemavalidatorbenchmarks.jobs

import std.collection.ArrayList

public class ArrayListFloatAllocationJob <: BenchmarkJob {
    private let itemCount: Int64
    private var checksum: Float64 = 0.0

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
        let values = ArrayList<Float64>(n)

        var i: Int64 = 0
        while (i < n) {
            values.add(8.8)
            i++
        }

        checksum = values[n - 1]
    }
}
