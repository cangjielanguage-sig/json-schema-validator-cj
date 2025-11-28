package jsonschemavalidatorbenchmarks.jobs

public class ArrayIntAllocationJob <: BenchmarkJob {
    private let itemCount: Int64
    private var checksum: Int64 = 0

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
        let values = Array<Int64>(n, repeat: 8)
        checksum = values[n - 1]
    }
}
