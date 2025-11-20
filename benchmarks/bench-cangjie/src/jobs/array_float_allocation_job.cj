package jsonschemavalidatorbenchmarks.jobs

public class ArrayFloatAllocationJob <: BenchmarkJob {
    private let itemCount: Int64
    private var checksum: Float64 = 0.0

    public init(itemCount!: Int64 = 8192) {
        this.itemCount = itemCount
    }

    public override func runIteration(): Unit {
        let values = Array<Float64>(itemCount, repeat: 8.8)
        checksum = values[itemCount - 1]
    }
}
