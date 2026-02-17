package jsonschemavalidatorbenchmarks.jobs

import std_hash_map.*
import std.collection.ArrayList
import std.random.Random

public class StdHashMapAccessByIntKeyJob <: BenchmarkJob {
    let testMap: StdHashMap<Int64, String> = StdHashMap<Int64, String>()
    let keys: ArrayList<Int64> = ArrayList<Int64>()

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
            keys.add(key)
            counter++
        }
    }

    public override func runIteration(): Unit {
        // Access all keys in the map to measure performance
        var i = 0
        while (i < keys.size) {
            let key = keys[i]
            let value = testMap.get(key)
            if (value.isNone()) {
                throw IllegalStateException("Key ${key} not found in map!")
            }
            i++
        }
    }
}
