package hash_smith

import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase

@Test
public class SwissMapTest {

    @TestCase
    public func testEmptyMap(): Unit {
        let map = SwissMap<String, Int>()
        @Assert(map.isEmpty(), true)
        @Assert(map.size, Int64(0))
        @Assert(map.get("key").isNone(), true)
        @Assert(map.contains("key"), false)
    }

    @TestCase
    public func testAddAndGet(): Unit {
        let map = SwissMap<String, String>()
        let old1 = map.add("key1", "value1")
        let old2 = map.add("key2", "value2")
        @Assert(old1.isNone(), true)
        @Assert(old2.isNone(), true)
        @Assert(map.size, Int64(2))
        @Assert(map.isEmpty(), false)
        if (let Some(v) <- map.get("key1")) {
            @Assert(v, "value1")
        } else {
            @Fail("Expected value1")
        }
        if (let Some(v) <- map.get("key2")) {
            @Assert(v, "value2")
        } else {
            @Fail("Expected value2")
        }
    }

    @TestCase
    public func testAddOverwrite(): Unit {
        let map = SwissMap<String, String>()
        map.add("key", "value1")
        let old = map.add("key", "value2")
        @Assert(map.size, Int64(1))
        if (let Some(prev) <- old) {
            @Assert(prev, "value1")
        } else {
            @Fail("Expected old value")
        }
        if (let Some(v) <- map.get("key")) {
            @Assert(v, "value2")
        } else {
            @Fail("Expected value2")
        }
    }

    @TestCase
    public func testContains(): Unit {
        let map = SwissMap<String, Int>()
        map.add("a", 1)
        map.add("b", 2)
        @Assert(map.contains("a"), true)
        @Assert(map.contains("b"), true)
        @Assert(map.contains("c"), false)
    }

    @TestCase
    public func testRemove(): Unit {
        let map = SwissMap<String, String>()
        map.add("key1", "value1")
        map.add("key2", "value2")
        let removed = map.remove("key1")
        if (let Some(v) <- removed) {
            @Assert(v, "value1")
        } else {
            @Fail("Expected removed value")
        }
        @Assert(map.size, Int64(1))
        @Assert(map.get("key1").isNone(), true)
        @Assert(map.get("key2").isSome(), true)
        let notFound = map.remove("missing")
        @Assert(notFound.isNone(), true)
    }

    @TestCase
    public func testClear(): Unit {
        let map = SwissMap<String, Int>()
        map.add("a", 1)
        map.add("b", 2)
        map.clear()
        @Assert(map.size, Int64(0))
        @Assert(map.isEmpty(), true)
        @Assert(map.get("a").isNone(), true)
        @Assert(map.get("b").isNone(), true)
    }

    @TestCase
    public func testSubscriptGetAndSet(): Unit {
        let map = SwissMap<String, Int>()
        map["one"] = 1
        map["two"] = 2
        @Assert(map["one"], 1)
        @Assert(map["two"], 2)
        map["one"] = 10
        @Assert(map["one"], 10)
    }

    @TestCase
    public func testIteration(): Unit {
        let map = SwissMap<String, Int>()
        map.add("a", 1)
        map.add("b", 2)
        map.add("c", 3)
        var count = 0
        var sum = 0
        for ((k, v) in map) {
            count++
            sum += v
        }
        @Assert(count, 3)
        @Assert(sum, 6)
    }

    @TestCase
    public func testKeys(): Unit {
        let map = SwissMap<String, Int>()
        map.add("x", 1)
        map.add("y", 2)
        let keys = map.keys()
        @Assert(keys.size, Int64(2))
        @Assert(keys.contains("x"), true)
        @Assert(keys.contains("y"), true)
        @Assert(keys.contains("z"), false)
    }

    @TestCase
    public func testValues(): Unit {
        let map = SwissMap<String, Int>()
        map.add("a", 10)
        map.add("b", 20)
        let values = map.values()
        @Assert(values.size, Int64(2))
        var sum = 0
        for (v in values) {
            sum += v
        }
        @Assert(sum, 30)
    }

    @TestCase
    public func testInitialCapacity(): Unit {
        let map = SwissMap<String, Int>(32)
        @Assert(map.isEmpty(), true)
        map.add("k", 1)
        @Assert(map.get("k").isSome(), true)
    }

    @TestCase
    public func testRemoveNonexistent(): Unit {
        let map = SwissMap<String, Int>()
        let result = map.remove("nonexistent")
        @Assert(result.isNone(), true)
        @Assert(map.size, Int64(0))
    }
}
