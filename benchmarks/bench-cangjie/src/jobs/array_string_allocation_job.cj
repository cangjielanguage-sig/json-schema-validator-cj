package jsonschemavalidatorbenchmarks.jobs

import std.core.StringBuilder

public class ArrayStringAllocationJob <: BenchmarkJob {
    private let itemCount: Int64
    private var sink: String = ""

    public init(itemCount!: Int64 = 8192) {
        this.itemCount = itemCount
    }

    public override func runIteration(): Unit {
        let values = Array<String>(itemCount, repeat: "x")
        sink = values[itemCount - 1]
    }
}
