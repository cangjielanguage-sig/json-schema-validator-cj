package jsonschemavalidatorbenchmarks.jobs

import std.collection.ArrayList

public class ArrayListFloatAllocationJob <: BenchmarkJob {
    private let itemCount: Int64
    private var checksum: Float64 = 0.0

    public init(itemCount!: Int64 = 8192) {
        this.itemCount = itemCount
    }

    public override func runIteration(): Unit {
        let values = ArrayList<Float64>(itemCount)

        var i: Int64 = 0
        while (i < itemCount) {
            values.add(8.8)
            i++
        }

        checksum = values[itemCount - 1]
    }
}
