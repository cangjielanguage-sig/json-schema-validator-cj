package jsonschemavalidatorbenchmarks.jobs

import std_hash_map.*
import std.random.Random

public class StdHashMapForeachByIntKeyJob <: BenchmarkJob {
    let testMap: StdHashMap<Int64, String> = StdHashMap<Int64, String>()

    public init() {
        // Fill the map with test data using random Int64 keys with large spread
        let itemCount = 512
        let rng = Random(42) // Fixed seed for reproducible results

        var counter = 0
        while (counter < itemCount) {
            // Generate random key with large spread (using full Int64 range)
            let key = rng.nextInt64()

            if (key == 0) {
                continue
            }

            // Skip if key already exists (handle collisions)
            if (testMap.contains(key)) {
                continue
            }

            let value = "value_${counter}"
            testMap.add(key, value)
            counter++
        }
    }

    public override func runIteration(): Unit {
        // Iterate through all key-value pairs using forEach method (no allocations)
        testMap.forEach({
            key, value =>
            // Access key and value to ensure compiler doesn't optimize away
            if (key == 0 && value == "") {
                // This will never happen, but prevents dead code elimination
                throw IllegalStateException("Unexpected values")
            }
        })
    }
}
