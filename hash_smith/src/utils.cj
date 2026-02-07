package hash_smith

/**
 * Shared utilities for open-addressed hash structures.
 */
public class Utils {
    private init() {}

    public static func calcMaxLoad(cap: Int, loadFactor: Float64): Int {
        let mlF = Float64(cap) * loadFactor
        let ml64 = Int64(mlF)
        let ml = (ml64 as Int).getOrThrow()
        if (ml < 1) {
            return 1
        }
        if (ml >= cap) {
            return cap - 1
        }
        return ml
    }

    /**
     * Smallest power of two >= x. Returns 1 for x <= 1.
     */
    public static func ceilPow2(x: Int): Int {
        if (x <= 1) {
            return 1
        }
        var n = x - 1
        n = n | (n >> 1)
        n = n | (n >> 2)
        n = n | (n >> 4)
        n = n | (n >> 8)
        n = n | (n >> 16)
        return n + 1
    }

    public static func validateLoadFactor(loadFactor: Float64): Unit {
        if (!(loadFactor > 0.0 && loadFactor < 1.0)) {
            throw IllegalArgumentException("loadFactor must be in (0,1)")
        }
    }

}

/**
 * (start, step) generator to visit every slot in a power-of-two table.
 * Uses linear scan (start=0, step=1) for deterministic iteration.
 */
public class RandomCycle {
    public let start: Int
    public let step: Int
    public let mask: Int

    public init(capacity: Int) {
        if (capacity <= 0 || (capacity & (capacity - 1)) != 0) {
            throw IllegalArgumentException("capacity must be a power of two")
        }
        mask = capacity - 1
        start = 0
        step = 1
    }

    public func indexAt(iteration: Int): Int {
        (start + (iteration * step)) & mask
    }
}
