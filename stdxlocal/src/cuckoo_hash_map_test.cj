package stdxlocal

import std.unittest.testmacro.Assert
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import std.collection.ArrayList

@Test
public class CuckooHashMapTest {
    @TestCase
    public func testEmptyMap(): Unit {
        let m = CuckooHashMap<String, Int64>()
        @Assert(m.size, 0)
        @Assert(m.isEmpty(), true)
        @Assert(m.get("x").isNone(), true)
        @Assert(m.contains("x"), false)
    }

    @TestCase
    public func testAddAndGet(): Unit {
        let m = CuckooHashMap<String, Int64>()
        let old = m.add("a", 1)
        @Assert(old.isNone(), true)
        @Assert(m.size, 1)
        @Assert(m.isEmpty(), false)

        match (m.get("a")) {
            case Some(v) => @Assert(v, 1)
            case None => @Assert(true, false)
        }
    }

    @TestCase
    public func testUpdateExistingKey(): Unit {
        let m = CuckooHashMap<String, Int64>()
        m.add("a", 1)
        let old = m.add("a", 2)

        match (old) {
            case Some(v) => @Assert(v, 1)
            case None => @Assert(true, false)
        }
        @Assert(m.size, 1)

        match (m.get("a")) {
            case Some(v) => @Assert(v, 2)
            case None => @Assert(true, false)
        }
    }

    @TestCase
    public func testContains(): Unit {
        let m = CuckooHashMap<String, Int64>()
        m.add("a", 1)
        m.add("b", 2)

        @Assert(m.contains("a"), true)
        @Assert(m.contains("b"), true)
        @Assert(m.contains("c"), false)
    }

    @TestCase
    public func testContainsAll(): Unit {
        let m = CuckooHashMap<String, Int64>()
        m.add("a", 1)
        m.add("b", 2)
        m.add("c", 3)

        let present = ArrayList<String>()
        present.add("a")
        present.add("b")
        @Assert(m.contains(all: present), true)

        let withMissing = ArrayList<String>()
        withMissing.add("a")
        withMissing.add("z")
        @Assert(m.contains(all: withMissing), false)
    }

    @TestCase
    public func testRemove(): Unit {
        let m = CuckooHashMap<String, Int64>()
        m.add("a", 1)
        m.add("b", 2)

        let removed = m.remove("a")
        match (removed) {
            case Some(v) => @Assert(v, 1)
            case None => @Assert(true, false)
        }
        @Assert(m.size, 1)
        @Assert(m.contains("a"), false)
        @Assert(m.contains("b"), true)
    }

    @TestCase
    public func testRemoveNonExistent(): Unit {
        let m = CuckooHashMap<String, Int64>()
        m.add("a", 1)
        let removed = m.remove("z")
        @Assert(removed.isNone(), true)
        @Assert(m.size, 1)
    }

    @TestCase
    public func testRemoveAll(): Unit {
        let m = CuckooHashMap<String, Int64>()
        m.add("a", 1)
        m.add("b", 2)
        m.add("c", 3)

        let toRemove = ArrayList<String>()
        toRemove.add("a")
        toRemove.add("c")
        m.remove(all: toRemove)

        @Assert(m.size, 1)
        @Assert(m.contains("b"), true)
        @Assert(m.contains("a"), false)
        @Assert(m.contains("c"), false)
    }

    @TestCase
    public func testClear(): Unit {
        let m = CuckooHashMap<String, Int64>()
        m.add("a", 1)
        m.add("b", 2)

        m.clear()
        @Assert(m.size, 0)
        @Assert(m.isEmpty(), true)
        @Assert(m.contains("a"), false)
    }

    @TestCase
    public func testOperatorGetSet(): Unit {
        let m = CuckooHashMap<String, Int64>()
        m["x"] = 42
        @Assert(m["x"], 42)
        @Assert(m.size, 1)

        m["x"] = 99
        @Assert(m["x"], 99)
        @Assert(m.size, 1)
    }

    @TestCase
    public func testOperatorGetMissingKeyThrows(): Unit {
        let m = CuckooHashMap<String, Int64>()
        var threw = false
        try {
            let _ = m["missing"]
        } catch (_: NoneValueException) {
            threw = true
        }
        @Assert(threw, true)
    }

    @TestCase
    public func testRemoveIf(): Unit {
        let m = CuckooHashMap<String, Int64>()
        m.add("a", 1)
        m.add("b", 2)
        m.add("c", 3)
        m.add("d", 4)

        m.removeIf { _, v => v % 2 == 0 }

        @Assert(m.size, 2)
        @Assert(m.contains("a"), true)
        @Assert(m.contains("c"), true)
        @Assert(m.contains("b"), false)
        @Assert(m.contains("d"), false)
    }

    @TestCase
    public func testAddAll(): Unit {
        let m = CuckooHashMap<String, Int64>()
        let items = ArrayList<(String, Int64)>()
        items.add(("a", 1))
        items.add(("b", 2))
        items.add(("c", 3))

        m.add(all: items)

        @Assert(m.size, 3)
        match (m.get("a")) {
            case Some(v) => @Assert(v, 1)
            case None => @Assert(true, false)
        }
        match (m.get("b")) {
            case Some(v) => @Assert(v, 2)
            case None => @Assert(true, false)
        }
        match (m.get("c")) {
            case Some(v) => @Assert(v, 3)
            case None => @Assert(true, false)
        }
    }

    @TestCase
    public func testIterator(): Unit {
        let m = CuckooHashMap<String, Int64>()
        m.add("a", 1)
        m.add("b", 2)
        m.add("c", 3)

        let collected = ArrayList<(String, Int64)>()
        let iter = m.iterator()
        while (let Some(entry) <- iter.next()) {
            collected.add(entry)
        }

        @Assert(collected.size, 3)
    }

    @TestCase
    public func testEmptyIterator(): Unit {
        let m = CuckooHashMap<String, Int64>()
        let iter = m.iterator()
        @Assert(iter.next().isNone(), true)
    }

    @TestCase
    public func testKeys(): Unit {
        let m = CuckooHashMap<String, Int64>()
        m.add("x", 10)
        m.add("y", 20)

        let ks = m.keys()
        @Assert(ks.size, 2)
        @Assert(ks.contains("x"), true)
        @Assert(ks.contains("y"), true)
        @Assert(ks.contains("z"), false)
    }

    @TestCase
    public func testKeysToArray(): Unit {
        let m = CuckooHashMap<String, Int64>()
        m.add("x", 10)
        m.add("y", 20)

        let arr = m.keys().toArray()
        @Assert(arr.size, 2)
    }

    @TestCase
    public func testValues(): Unit {
        let m = CuckooHashMap<String, Int64>()
        m.add("x", 10)
        m.add("y", 20)

        let vs = m.values()
        @Assert(vs.size, 2)

        let arr = vs.toArray()
        @Assert(arr.size, 2)
    }

    @TestCase
    public func testToArray(): Unit {
        let m = CuckooHashMap<String, Int64>()
        m.add("a", 1)
        m.add("b", 2)

        let arr = m.toArray()
        @Assert(arr.size, 2)
    }

    @TestCase
    public func testEntryView(): Unit {
        let m = CuckooHashMap<String, Int64>()
        m.add("key", 100)

        let ev = m.entryView("key")
        @Assert(ev.key, "key")

        match (ev.value) {
            case Some(v) => @Assert(v, 100)
            case None => @Assert(true, false)
        }
    }

    @TestCase
    public func testEntryViewMissingKey(): Unit {
        let m = CuckooHashMap<String, Int64>()
        let ev = m.entryView("missing")
        @Assert(ev.value.isNone(), true)
    }

    @TestCase
    public func testInitWithCapacity(): Unit {
        let m = CuckooHashMap<String, Int64>(128)
        @Assert(m.isEmpty(), true)
        m.add("a", 1)
        @Assert(m.size, 1)
    }

    @TestCase
    public func testInitWithSmallCapacity(): Unit {
        let m = CuckooHashMap<String, Int64>(2)
        m.add("a", 1)
        @Assert(m.size, 1)
    }

    @TestCase
    public func testManyInsertionsTriggerGrow(): Unit {
        let m = CuckooHashMap<String, Int64>()
        let count: Int64 = 1000

        for (i in 0..count) {
            m.add("key_${i}", i * 10)
        }

        @Assert(m.size, count)

        for (i in 0..count) {
            match (m.get("key_${i}")) {
                case Some(v) => @Assert(v, i * 10)
                case None => @Assert(true, false)
            }
        }
    }

    @TestCase
    public func testIntKeysZeroAndOneDistinct(): Unit {
        let m = CuckooHashMap<Int64, String>()
        m.add(0, "zero")
        m.add(1, "one")

        @Assert(m.size, 2)
        match (m.get(0)) {
            case Some(v) => @Assert(v, "zero")
            case None => @Assert(true, false)
        }
        match (m.get(1)) {
            case Some(v) => @Assert(v, "one")
            case None => @Assert(true, false)
        }
    }

    @TestCase
    public func testIntKeys(): Unit {
        let m = CuckooHashMap<Int64, String>()
        m.add(1, "one")
        m.add(2, "two")
        m.add(3, "three")

        @Assert(m.size, 3)
        match (m.get(2)) {
            case Some(v) => @Assert(v, "two")
            case None => @Assert(true, false)
        }
    }

    @TestCase
    public func testForIn(): Unit {
        let m = CuckooHashMap<String, Int64>()
        m.add("a", 1)
        m.add("b", 2)

        var sum: Int64 = 0
        for ((_, v) in m) {
            sum += v
        }
        @Assert(sum, 3)
    }

    @TestCase
    public func testKeysIterator(): Unit {
        let m = CuckooHashMap<String, Int64>()
        m.add("a", 1)
        m.add("b", 2)

        let ks = m.keys()
        let iter = ks.iterator()
        let collected = ArrayList<String>()
        while (let Some(k) <- iter.next()) {
            collected.add(k)
        }
        @Assert(collected.size, 2)
        @Assert(collected.contains("a"), true)
        @Assert(collected.contains("b"), true)
    }

    @TestCase
    public func testValuesIterator(): Unit {
        let m = CuckooHashMap<String, Int64>()
        m.add("a", 10)
        m.add("b", 20)

        let vs = m.values()
        let iter = vs.iterator()
        var sum: Int64 = 0
        while (let Some(v) <- iter.next()) {
            sum += v
        }
        @Assert(sum, 30)
    }

    @TestCase
    public func testEmptyKeysAndValues(): Unit {
        let m = CuckooHashMap<String, Int64>()

        @Assert(m.keys().size, 0)
        @Assert(m.keys().isEmpty(), true)
        @Assert(m.values().size, 0)
        @Assert(m.values().isEmpty(), true)

        let keyArr = m.keys().toArray()
        @Assert(keyArr.size, 0)
        let valArr = m.values().toArray()
        @Assert(valArr.size, 0)
    }

    @TestCase
    public func testClearAndReuse(): Unit {
        let m = CuckooHashMap<String, Int64>()
        m.add("a", 1)
        m.add("b", 2)
        m.clear()

        m.add("c", 3)
        @Assert(m.size, 1)
        @Assert(m.contains("a"), false)
        @Assert(m.contains("c"), true)
    }

    @TestCase
    public func testRemoveIfAll(): Unit {
        let m = CuckooHashMap<String, Int64>()
        m.add("a", 1)
        m.add("b", 2)

        m.removeIf { _, _ => true }
        @Assert(m.size, 0)
        @Assert(m.isEmpty(), true)
    }

    @TestCase
    public func testRemoveIfNone(): Unit {
        let m = CuckooHashMap<String, Int64>()
        m.add("a", 1)
        m.add("b", 2)

        m.removeIf { _, _ => false }
        @Assert(m.size, 2)
    }

    @TestCase
    public func testAddIfAbsentNewKey(): Unit {
        let m = CuckooHashMap<String, Int64>()
        let result = m.addIfAbsent("a", 1)
        @Assert(result.isNone(), true)
        @Assert(m.size, 1)
        match (m.get("a")) {
            case Some(v) => @Assert(v, 1)
            case None => @Assert(true, false)
        }
    }

    @TestCase
    public func testAddIfAbsentExistingKey(): Unit {
        let m = CuckooHashMap<String, Int64>()
        m.add("a", 1)
        let result = m.addIfAbsent("a", 2)
        match (result) {
            case Some(v) => @Assert(v, 1)
            case None => @Assert(true, false)
        }
        @Assert(m.size, 1)
        match (m.get("a")) {
            case Some(v) => @Assert(v, 1)
            case None => @Assert(true, false)
        }
    }

    @TestCase
    public func testAddIfAbsentMultipleKeys(): Unit {
        let m = CuckooHashMap<String, Int64>()
        m.addIfAbsent("a", 1)
        m.addIfAbsent("b", 2)
        m.addIfAbsent("a", 3)
        m.addIfAbsent("b", 4)

        @Assert(m.size, 2)
        match (m.get("a")) {
            case Some(v) => @Assert(v, 1)
            case None => @Assert(true, false)
        }
        match (m.get("b")) {
            case Some(v) => @Assert(v, 2)
            case None => @Assert(true, false)
        }
    }

    @TestCase
    public func testReplaceExistingKey(): Unit {
        let m = CuckooHashMap<String, Int64>()
        m.add("a", 1)
        let old = m.replace("a", 2)
        match (old) {
            case Some(v) => @Assert(v, 1)
            case None => @Assert(true, false)
        }
        @Assert(m.size, 1)
        match (m.get("a")) {
            case Some(v) => @Assert(v, 2)
            case None => @Assert(true, false)
        }
    }

    @TestCase
    public func testReplaceNonExistingKey(): Unit {
        let m = CuckooHashMap<String, Int64>()
        let old = m.replace("a", 1)
        @Assert(old.isNone(), true)
        @Assert(m.size, 0)
        @Assert(m.contains("a"), false)
    }

    @TestCase
    public func testReplaceMultipleTimes(): Unit {
        let m = CuckooHashMap<String, Int64>()
        m.add("a", 1)
        m.replace("a", 2)
        m.replace("a", 3)
        match (m.get("a")) {
            case Some(v) => @Assert(v, 3)
            case None => @Assert(true, false)
        }
    }

    @TestCase
    public func testReplaceAfterRemove(): Unit {
        let m = CuckooHashMap<String, Int64>()
        m.add("a", 1)
        m.remove("a")
        let old = m.replace("a", 2)
        @Assert(old.isNone(), true)
        @Assert(m.contains("a"), false)
    }

    @TestCase
    public func testAddIfAbsentWithIntKeys(): Unit {
        let m = CuckooHashMap<Int64, String>()
        m.addIfAbsent(1, "one")
        let result = m.addIfAbsent(1, "uno")
        match (result) {
            case Some(v) => @Assert(v, "one")
            case None => @Assert(true, false)
        }
        @Assert(m.size, 1)
    }

    @TestCase
    public func testReplaceWithIntKeys(): Unit {
        let m = CuckooHashMap<Int64, String>()
        m.add(1, "one")
        let old = m.replace(1, "uno")
        match (old) {
            case Some(v) => @Assert(v, "one")
            case None => @Assert(true, false)
        }
        match (m.get(1)) {
            case Some(v) => @Assert(v, "uno")
            case None => @Assert(true, false)
        }
    }

    @TestCase
    public func testManyKeysWithAddIfAbsent(): Unit {
        let m = CuckooHashMap<String, Int64>()
        for (i in 0..100) {
            m.addIfAbsent("key_${i}", i)
        }
        @Assert(m.size, 100)
        for (i in 0..100) {
            let result = m.addIfAbsent("key_${i}", i * 10)
            match (result) {
                case Some(v) => @Assert(v, i)
                case None => @Assert(true, false)
            }
        }
    }

    @TestCase
    public func testManyKeysWithReplace(): Unit {
        let m = CuckooHashMap<String, Int64>()
        for (i in 0..100) {
            m.add("key_${i}", i)
        }
        for (i in 0..100) {
            let old = m.replace("key_${i}", i * 10)
            match (old) {
                case Some(v) => @Assert(v, i)
                case None => @Assert(true, false)
            }
        }
        for (i in 0..100) {
            match (m.get("key_${i}")) {
                case Some(v) => @Assert(v, i * 10)
                case None => @Assert(true, false)
            }
        }
    }
}
