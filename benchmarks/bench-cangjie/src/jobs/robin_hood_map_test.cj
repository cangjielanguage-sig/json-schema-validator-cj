package jsonschemavalidatorbenchmarks.jobs

import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*

@Test
class RobinHoodMapBasicTests {
    @TestCase
    func testEmptyMap() {
        let map = RobinHoodMap<String, Int64>()
        @Expect(map.size, 0)
        @Expect(map.isEmpty(), true)
    }

    @TestCase
    func testAddAndGet() {
        let map = RobinHoodMap<String, Int64>()
        map.add("one", 1)
        map.add("two", 2)
        map.add("three", 3)

        @Expect(map.size, 3)
        @Expect(map.get("one").getOrThrow(), 1)
        @Expect(map.get("two").getOrThrow(), 2)
        @Expect(map.get("three").getOrThrow(), 3)
    }

    @TestCase
    func testGetNonExistent() {
        let map = RobinHoodMap<String, Int64>()
        map.add("one", 1)

        @Expect(map.get("two").isNone(), true)
    }

    @TestCase
    func testContains() {
        let map = RobinHoodMap<String, Int64>()
        map.add("one", 1)
        map.add("two", 2)

        @Expect(map.contains("one"), true)
        @Expect(map.contains("two"), true)
        @Expect(map.contains("three"), false)
    }

    @TestCase
    func testSubscriptGet() {
        let map = RobinHoodMap<String, Int64>()
        map.add("key", 42)

        @Expect(map["key"], 42)
    }

    @TestCase
    func testSubscriptSet() {
        let map = RobinHoodMap<String, Int64>()
        map["key"] = 42

        @Expect(map.size, 1)
        @Expect(map["key"], 42)
    }

    @TestCase
    func testAddReturnsOldValue() {
        let map = RobinHoodMap<String, Int64>()

        let first = map.add("key", 1)
        @Expect(first.isNone(), true)

        let second = map.add("key", 2)
        @Expect(second.getOrThrow(), 1)
        @Expect(map["key"], 2)
    }

    @TestCase
    func testReplace() {
        let map = RobinHoodMap<String, Int64>()
        map.add("key", 1)

        let old = map.replace("key", 100)
        @Expect(old.getOrThrow(), 1)
        @Expect(map["key"], 100)

        let notFound = map.replace("nonexistent", 999)
        @Expect(notFound.isNone(), true)
    }

    @TestCase
    func testRemoveNonExistent() {
        let map = RobinHoodMap<String, Int64>()
        map.add("one", 1)

        let removed = map.remove("two")
        @Expect(removed.isNone(), true)
        @Expect(map.size, 1)
    }

    @TestCase
    func testClear() {
        let map = RobinHoodMap<String, Int64>()
        map.add("one", 1)
        map.add("two", 2)

        map.clear()
        @Expect(map.size, 0)
        @Expect(map.isEmpty(), true)
        @Expect(map.contains("one"), false)
    }

    @TestCase
    func testRemoveIntKey() {
        let map = RobinHoodMap<Int64, String>()
        map.add(1, "one")

        @Expect(map.size, 1)
        @Expect(map.contains(1), true)

        let removed = map.remove(1)
        @Expect(removed.isSome(), true)
        @Expect(removed.getOrThrow(), "one")
        @Expect(map.size, 0)
    }

    @TestCase
    func testRemoveStringKey() {
        let m = RobinHoodMap<String, Int64>()
        m.add("test", 123)

        @Expect(m.size, 1)
        @Expect(m.contains("test"), true)
        @Expect(m.get("test").isSome(), true)

        let r = m.remove("test")
        @Expect(r.isSome(), true)
        @Expect(r.getOrThrow(), 123)
        @Expect(m.size, 0)
    }

    @TestCase
    func testRemoveFromMultiple() {
        let map = RobinHoodMap<String, Int64>()
        map.add("a", 1)
        map.add("b", 2)
        map.add("c", 3)

        @Expect(map.size, 3)

        // Remove middle
        let rb = map.remove("b")
        @Expect(rb.isSome(), true)
        @Expect(rb.getOrThrow(), 2)
        @Expect(map.size, 2)
        @Expect(map.contains("a"), true)
        @Expect(map.contains("b"), false)
        @Expect(map.contains("c"), true)

        // Remove first
        let ra = map.remove("a")
        @Expect(ra.isSome(), true)
        @Expect(ra.getOrThrow(), 1)
        @Expect(map.size, 1)

        // Remove last
        let rc = map.remove("c")
        @Expect(rc.isSome(), true)
        @Expect(rc.getOrThrow(), 3)
        @Expect(map.size, 0)
    }

    @TestCase
    func testRemoveAndReinsert() {
        let map = RobinHoodMap<String, Int64>()
        map.add("key", 1)

        let removed = map.remove("key")
        @Expect(removed.getOrThrow(), 1)
        @Expect(map.size, 0)

        // Reinsert same key
        map.add("key", 2)
        @Expect(map.size, 1)
        @Expect(map["key"], 2)
    }
}

@Test
class RobinHoodMapCollectionTests {
    @TestCase
    func testKeys() {
        let map = RobinHoodMap<String, Int64>()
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

    @TestCase
    func testValues() {
        let map = RobinHoodMap<String, Int64>()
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

    @TestCase
    func testToArray() {
        let map = RobinHoodMap<String, Int64>()
        map.add("x", 10)
        map.add("y", 20)

        let arr = map.toArray()
        @Expect(arr.size, 2)
    }

    @TestCase
    func testIteration() {
        let map = RobinHoodMap<String, Int64>()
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

    @TestCase
    func testAddAll() {
        let map = RobinHoodMap<String, Int64>()
        let items: Array<(String, Int64)> = [("a", 1), ("b", 2), ("c", 3)]
        map.add(all: items)

        @Expect(map.size, 3)
        @Expect(map["a"], 1)
        @Expect(map["b"], 2)
        @Expect(map["c"], 3)
    }

    @TestCase
    func testRemoveAll() {
        let map = RobinHoodMap<String, Int64>()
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

    @TestCase
    func testRemoveIf() {
        let map = RobinHoodMap<String, Int64>()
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

    @TestCase
    func testContainsAllKeys() {
        let map = RobinHoodMap<String, Int64>()
        map.add("a", 1)
        map.add("b", 2)
        map.add("c", 3)

        let subset: Array<String> = ["a", "b"]
        @Expect(map.contains(all: subset), true)

        let notSubset: Array<String> = ["a", "d"]
        @Expect(map.contains(all: notSubset), false)
    }
}

@Test
class RobinHoodMapResizeTests {
    @TestCase
    func testResizeOnManyInserts() {
        let map = RobinHoodMap<Int64, Int64>()

        for (i in 0..100) {
            map.add(i, i * 10)
        }

        @Expect(map.size, 100)

        for (i in 0..100) {
            @Expect(map.contains(i), true)
            @Expect(map[i], i * 10)
        }
    }

    @TestCase
    func testResizePreservesData() {
        let map = RobinHoodMap<String, Int64>(4) // small initial capacity

        map.add("a", 1)
        map.add("b", 2)
        map.add("c", 3)
        map.add("d", 4)
        map.add("e", 5) // should trigger resize
        map.add("f", 6)
        map.add("g", 7)
        map.add("h", 8)

        @Expect(map.size, 8)
        @Expect(map["a"], 1)
        @Expect(map["h"], 8)
    }

    @TestCase
    func testLargeMap() {
        let map = RobinHoodMap<Int64, String>()
        let n: Int64 = 1000

        for (i in 0..n) {
            map.add(i, "value${i}")
        }

        @Expect(map.size, n)

        // Verify random access
        @Expect(map[0], "value0")
        @Expect(map[500], "value500")
        @Expect(map[999], "value999")

        // Remove half
        for (i in 0..n) {
            if (i % 2 == 0) {
                map.remove(i)
            }
        }

        @Expect(map.size, n / 2)
        @Expect(map.contains(0), false)
        @Expect(map.contains(1), true)
        @Expect(map.contains(500), false)
        @Expect(map.contains(501), true)
    }
}

@Test
class RobinHoodMapEdgeCaseTests {
    @TestCase
    func testAddIfAbsent() {
        let map = RobinHoodMap<String, Int64>()

        let first = map.addIfAbsent("key", 1)
        @Expect(first.isNone(), true)
        @Expect(map["key"], 1)

        let second = map.addIfAbsent("key", 2)
        @Expect(second.getOrThrow(), 1)
        @Expect(map["key"], 1) // value unchanged
    }

    @TestCase
    func testEntryView() {
        let map = RobinHoodMap<String, Int64>()
        map.add("key", 42)

        let view = map.entryView("key")
        @Expect(view.key, "key")
        @Expect(view.value.getOrThrow(), 42)

        // Modify through view
        view.value = Some(100)
        @Expect(map["key"], 100)

        // Delete through view
        view.value = None
        @Expect(map.contains("key"), false)
    }

    @TestCase
    func testEmptyEntryView() {
        let map = RobinHoodMap<String, Int64>()

        let view = map.entryView("nonexistent")
        @Expect(view.key, "nonexistent")
        @Expect(view.value.isNone(), true)

        // Add through view
        view.value = Some(42)
        @Expect(map["nonexistent"], 42)
    }

    @TestCase
    func testOverwriteValue() {
        let map = RobinHoodMap<String, Int64>()
        map.add("key", 1)
        map.add("key", 2)
        map.add("key", 3)

        @Expect(map.size, 1)
        @Expect(map["key"], 3)
    }

    @TestCase
    func testManyRemovesAndInserts() {
        let map = RobinHoodMap<Int64, Int64>()

        // Insert
        for (i in 0..50) {
            map.add(i, i)
        }
        @Expect(map.size, 50)

        // Remove all
        for (i in 0..50) {
            map.remove(i)
        }
        @Expect(map.size, 0)

        // Insert again
        for (i in 100..150) {
            map.add(i, i * 2)
        }
        @Expect(map.size, 50)
        @Expect(map[100], 200)
        @Expect(map[149], 298)
    }
}

@Test
class RobinHoodMapIntKeyTests {
    @TestCase
    func testIntKeys() {
        let map = RobinHoodMap<Int64, String>()
        map.add(1, "one")
        map.add(2, "two")
        map.add(-1, "minus one")
        map.add(0, "zero")

        @Expect(map.size, 4)
        @Expect(map[1], "one")
        @Expect(map[-1], "minus one")
        @Expect(map[0], "zero")
    }

    @TestCase
    func testSequentialIntKeys() {
        let map = RobinHoodMap<Int64, Int64>()

        for (i in 0..100) {
            map.add(i, i * i)
        }

        for (i in 0..100) {
            @Expect(map[i], i * i)
        }
    }

    @TestCase
    func testNegativeKeys() {
        let map = RobinHoodMap<Int64, String>()

        for (i in -50..50) {
            map.add(i, "val${i}")
        }

        @Expect(map.size, 100)
        @Expect(map[-50], "val-50")
        @Expect(map[0], "val0")
        @Expect(map[49], "val49")
    }
}
