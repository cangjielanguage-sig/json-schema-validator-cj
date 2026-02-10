package jsonschemavalidatorbenchmarks.jobs

import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*

// Factory interface for creating maps
public interface MapFactory<K, V> where K <: Hashable & Equatable<K> {
    func create(): Map<K, V>
    func createWithCapacity(capacity: Int64): Map<K, V>
}

// Helper class with all test logic - use composition instead of inheritance
public class HashMapTestHelper {
    private let stringIntFactory: MapFactory<String, Int64>
    private let intStringFactory: MapFactory<Int64, String>
    private let intIntFactory: MapFactory<Int64, Int64>

    public init(
        stringIntFactory: MapFactory<String, Int64>,
        intStringFactory: MapFactory<Int64, String>,
        intIntFactory: MapFactory<Int64, Int64>
    ) {
        this.stringIntFactory = stringIntFactory
        this.intStringFactory = intStringFactory
        this.intIntFactory = intIntFactory
    }

    // ==================== Basic Tests ====================

    public func runTestEmptyMap(): Unit {
        let map = stringIntFactory.create()
        @Expect(map.size, 0)
        @Expect(map.isEmpty(), true)
    }

    public func runTestAddAndGet(): Unit {
        let map = stringIntFactory.create()
        map.add("one", 1)
        map.add("two", 2)
        map.add("three", 3)

        @Expect(map.size, 3)
        @Expect(map.get("one").getOrThrow(), 1)
        @Expect(map.get("two").getOrThrow(), 2)
        @Expect(map.get("three").getOrThrow(), 3)
    }

    public func runTestGetNonExistent(): Unit {
        let map = stringIntFactory.create()
        map.add("one", 1)
        @Expect(map.get("two").isNone(), true)
    }

    public func runTestContains(): Unit {
        let map = stringIntFactory.create()
        map.add("one", 1)
        map.add("two", 2)

        @Expect(map.contains("one"), true)
        @Expect(map.contains("two"), true)
        @Expect(map.contains("three"), false)
    }

    public func runTestSubscriptGet(): Unit {
        let map = stringIntFactory.create()
        map.add("key", 42)
        @Expect(map["key"], 42)
    }

    public func runTestSubscriptSet(): Unit {
        let map = stringIntFactory.create()
        map["key"] = 42
        @Expect(map.size, 1)
        @Expect(map["key"], 42)
    }

    public func runTestAddReturnsOldValue(): Unit {
        let map = stringIntFactory.create()

        let first = map.add("key", 1)
        @Expect(first.isNone(), true)

        let second = map.add("key", 2)
        @Expect(second.getOrThrow(), 1)
        @Expect(map["key"], 2)
    }

    public func runTestRemoveNonExistent(): Unit {
        let map = stringIntFactory.create()
        map.add("one", 1)

        let removed = map.remove("two")
        @Expect(removed.isNone(), true)
        @Expect(map.size, 1)
    }

    public func runTestClear(): Unit {
        let map = stringIntFactory.create()
        map.add("one", 1)
        map.add("two", 2)

        map.clear()
        @Expect(map.size, 0)
        @Expect(map.isEmpty(), true)
        @Expect(map.contains("one"), false)
    }

    public func runTestRemoveIntKey(): Unit {
        let map = intStringFactory.create()
        map.add(1, "one")

        @Expect(map.size, 1)
        @Expect(map.contains(1), true)

        let removed = map.remove(1)
        @Expect(removed.isSome(), true)
        @Expect(removed.getOrThrow(), "one")
        @Expect(map.size, 0)
    }

    public func runTestRemoveStringKey(): Unit {
        let map = stringIntFactory.create()
        map.add("test", 123)

        @Expect(map.size, 1)
        @Expect(map.contains("test"), true)

        let r = map.remove("test")
        @Expect(r.isSome(), true)
        @Expect(r.getOrThrow(), 123)
        @Expect(map.size, 0)
    }

    public func runTestRemoveFromMultiple(): Unit {
        let map = stringIntFactory.create()
        map.add("a", 1)
        map.add("b", 2)
        map.add("c", 3)

        @Expect(map.size, 3)

        let rb = map.remove("b")
        @Expect(rb.isSome(), true)
        @Expect(rb.getOrThrow(), 2)
        @Expect(map.size, 2)
        @Expect(map.contains("a"), true)
        @Expect(map.contains("b"), false)
        @Expect(map.contains("c"), true)

        let ra = map.remove("a")
        @Expect(ra.isSome(), true)
        @Expect(map.size, 1)

        let rc = map.remove("c")
        @Expect(rc.isSome(), true)
        @Expect(map.size, 0)
    }

    public func runTestRemoveAndReinsert(): Unit {
        let map = stringIntFactory.create()
        map.add("key", 1)

        let removed = map.remove("key")
        @Expect(removed.getOrThrow(), 1)
        @Expect(map.size, 0)

        map.add("key", 2)
        @Expect(map.size, 1)
        @Expect(map["key"], 2)
    }

    // ==================== Collection Tests ====================

    public func runTestKeys(): Unit {
        let map = stringIntFactory.create()
        map.add("a", 1)
        map.add("b", 2)
        map.add("c", 3)

        let keys = map.keys()
        @Expect(keys.size, 3)
        @Expect(keys.contains("a"), true)
        @Expect(keys.contains("b"), true)
        @Expect(keys.contains("c"), true)
        @Expect(keys.contains("d"), false)
    }

    public func runTestValues(): Unit {
        let map = stringIntFactory.create()
        map.add("a", 1)
        map.add("b", 2)
        map.add("c", 3)

        let values = map.values()
        @Expect(values.size, 3)

        var sum: Int64 = 0
        for (v in values) {
            sum += v
        }
        @Expect(sum, 6)
    }

    public func runTestToArray(): Unit {
        let map = stringIntFactory.create()
        map.add("x", 10)
        map.add("y", 20)

        let arr = map.toArray()
        @Expect(arr.size, 2)
    }

    public func runTestIteration(): Unit {
        let map = stringIntFactory.create()
        map.add("a", 1)
        map.add("b", 2)
        map.add("c", 3)

        var count = 0
        var sum: Int64 = 0
        for ((k, v) in map) {
            count++
            sum += v
        }
        @Expect(count, 3)
        @Expect(sum, 6)
    }

    public func runTestAddAll(): Unit {
        let map = stringIntFactory.create()
        let items: Array<(String, Int64)> = [("a", 1), ("b", 2), ("c", 3)]
        map.add(all: items)

        @Expect(map.size, 3)
        @Expect(map["a"], 1)
        @Expect(map["b"], 2)
        @Expect(map["c"], 3)
    }

    public func runTestRemoveAll(): Unit {
        let map = stringIntFactory.create()
        map.add("a", 1)
        map.add("b", 2)
        map.add("c", 3)
        map.add("d", 4)

        let keysToRemove: Array<String> = ["a", "c"]
        map.remove(all: keysToRemove)

        @Expect(map.size, 2)
        @Expect(map.contains("a"), false)
        @Expect(map.contains("b"), true)
        @Expect(map.contains("c"), false)
        @Expect(map.contains("d"), true)
    }

    public func runTestRemoveIf(): Unit {
        let map = stringIntFactory.create()
        map.add("a", 1)
        map.add("b", 2)
        map.add("c", 3)
        map.add("d", 4)

        map.removeIf {k, v => v % 2 == 0}

        @Expect(map.size, 2)
        @Expect(map.contains("a"), true)
        @Expect(map.contains("b"), false)
        @Expect(map.contains("c"), true)
        @Expect(map.contains("d"), false)
    }

    public func runTestContainsAllKeys(): Unit {
        let map = stringIntFactory.create()
        map.add("a", 1)
        map.add("b", 2)
        map.add("c", 3)

        let subset: Array<String> = ["a", "b"]
        @Expect(map.contains(all: subset), true)

        let notSubset: Array<String> = ["a", "d"]
        @Expect(map.contains(all: notSubset), false)
    }

    // ==================== Resize Tests ====================

    public func runTestResizeOnManyInserts(): Unit {
        let map = intIntFactory.create()

        for (i in 0..100) {
            map.add(i, i * 10)
        }

        @Expect(map.size, 100)

        for (i in 0..100) {
            @Expect(map.contains(i), true)
            @Expect(map[i], i * 10)
        }
    }

    public func runTestResizePreservesData(): Unit {
        let map = stringIntFactory.createWithCapacity(4)

        map.add("a", 1)
        map.add("b", 2)
        map.add("c", 3)
        map.add("d", 4)
        map.add("e", 5)
        map.add("f", 6)
        map.add("g", 7)
        map.add("h", 8)

        @Expect(map.size, 8)
        @Expect(map["a"], 1)
        @Expect(map["h"], 8)
    }

    public func runTestLargeMap(): Unit {
        let map = intStringFactory.create()
        let n: Int64 = 1000

        for (i in 0..n) {
            map.add(i, "value${i}")
        }

        @Expect(map.size, n)
        @Expect(map[0], "value0")
        @Expect(map[500], "value500")
        @Expect(map[999], "value999")

        for (i in 0..n) {
            if (i % 2 == 0) {
                map.remove(i)
            }
        }

        @Expect(map.size, n / 2)
        @Expect(map.contains(0), false)
        @Expect(map.contains(1), true)
    }

    // ==================== Edge Cases ====================

    public func runTestOverwriteValue(): Unit {
        let map = stringIntFactory.create()
        map.add("key", 1)
        map.add("key", 2)
        map.add("key", 3)

        @Expect(map.size, 1)
        @Expect(map["key"], 3)
    }

    public func runTestManyRemovesAndInserts(): Unit {
        let map = intIntFactory.create()

        for (i in 0..50) {
            map.add(i, i)
        }
        @Expect(map.size, 50)

        for (i in 0..50) {
            map.remove(i)
        }
        @Expect(map.size, 0)

        for (i in 100..150) {
            map.add(i, i * 2)
        }
        @Expect(map.size, 50)
        @Expect(map[100], 200)
        @Expect(map[149], 298)
    }

    // ==================== Int Key Tests ====================

    public func runTestIntKeys(): Unit {
        let map = intStringFactory.create()
        map.add(1, "one")
        map.add(2, "two")
        map.add(-1, "minus one")
        map.add(0, "zero")

        @Expect(map.size, 4)
        @Expect(map[1], "one")
        @Expect(map[-1], "minus one")
        @Expect(map[0], "zero")
    }

    public func runTestSequentialIntKeys(): Unit {
        let map = intIntFactory.create()

        for (i in 0..100) {
            map.add(i, i * i)
        }

        for (i in 0..100) {
            @Expect(map[i], i * i)
        }
    }

    public func runTestNegativeKeys(): Unit {
        let map = intStringFactory.create()

        for (i in -50..50) {
            map.add(i, "val${i}")
        }

        @Expect(map.size, 100)
        @Expect(map[-50], "val-50")
        @Expect(map[0], "val0")
        @Expect(map[49], "val49")
    }

    // ==================== Stress Tests ====================

    public func runTestVeryLargeMap(): Unit {
        let map = intIntFactory.create()
        let n: Int64 = 10000

        for (i in 0..n) {
            map.add(i, i)
        }

        @Expect(map.size, n)

        for (i in 0..n) {
            @Expect(map[i], i)
        }
    }

    public func runTestMixedOperations(): Unit {
        let map = intIntFactory.create()

        for (i in 0..1000) {
            map.add(i, i)
        }

        for (i in 0..1000) {
            if (i % 2 == 1) {
                map.remove(i)
            }
        }

        @Expect(map.size, 500)

        for (i in 1000..1500) {
            map.add(i, i)
        }

        @Expect(map.size, 1000)

        for (i in 0..1000) {
            if (i % 2 == 0) {
                @Expect(map[i], i)
            }
        }

        for (i in 1000..1500) {
            @Expect(map[i], i)
        }
    }
}
