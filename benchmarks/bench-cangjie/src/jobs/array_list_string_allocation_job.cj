package jsonschemavalidatorbenchmarks.jobs

import std.collection.ArrayList
import std.core.StringBuilder

public class ArrayListStringAllocationJob <: BenchmarkJob {
    private let itemCount: Int64
    private var sink: String = ""

    public init(itemCount!: Int64 = 8192) {
        this.itemCount = itemCount
    }

    public override func runIteration(): Unit {
        let values = ArrayList<String>(itemCount)

        var i: Int64 = 0
        while (i < itemCount) {
            values.add("x")
            i++
        }

        sink = values[itemCount - 1]
    }
}
