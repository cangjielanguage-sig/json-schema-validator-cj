package jsonschemavalidatorbenchmarks.jobs

public class ArrayFloatAllocationJob <: BenchmarkJob {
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
        let values = Array<Float64>(n, repeat: 8.8)
        checksum = values[n - 1]
    }
}
