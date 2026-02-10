package jsonschemavalidatorbenchmarks.jobs

import std.collection.ArrayList
import std.random.Random

public class AccessCuckooHashMapV2ByIntKeyJob <: BenchmarkJob {
    let testMap: CuckooHashMapV2<Int64, String> = CuckooHashMapV2<Int64, String>()
    let keys: ArrayList<Int64> = ArrayList<Int64>()

    public init() {
        let itemCount = 512
        let rng = Random(42)

        var counter = 0
        while (counter < itemCount) {
            let key = rng.nextInt64()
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
