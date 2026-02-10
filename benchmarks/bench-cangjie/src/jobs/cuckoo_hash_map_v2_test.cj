package jsonschemavalidatorbenchmarks.jobs

import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*

// Factories for CuckooHashMapV2
class CuckooHashMapV2StringIntFactory <: MapFactory<String, Int64> {
    public func create(): Map<String, Int64> {
        CuckooHashMapV2<String, Int64>()
    }
    public func createWithCapacity(capacity: Int64): Map<String, Int64> {
        CuckooHashMapV2<String, Int64>(capacity)
    }
}

class CuckooHashMapV2IntStringFactory <: MapFactory<Int64, String> {
    public func create(): Map<Int64, String> {
        CuckooHashMapV2<Int64, String>()
    }
    public func createWithCapacity(capacity: Int64): Map<Int64, String> {
        CuckooHashMapV2<Int64, String>(capacity)
    }
}

class CuckooHashMapV2IntIntFactory <: MapFactory<Int64, Int64> {
    public func create(): Map<Int64, Int64> {
        CuckooHashMapV2<Int64, Int64>()
    }
    public func createWithCapacity(capacity: Int64): Map<Int64, Int64> {
        CuckooHashMapV2<Int64, Int64>(capacity)
    }
}

@Test
class CuckooHashMapV2Tests {
    let h = HashMapTestHelper(
        CuckooHashMapV2StringIntFactory(),
        CuckooHashMapV2IntStringFactory(),
        CuckooHashMapV2IntIntFactory()
    )

    @TestCase
    func testEmptyMap() {
        h.runTestEmptyMap()
    }
    @TestCase
    func testAddAndGet() {
        h.runTestAddAndGet()
    }
    @TestCase
    func testGetNonExistent() {
        h.runTestGetNonExistent()
    }
    @TestCase
    func testContains() {
        h.runTestContains()
    }
    @TestCase
    func testSubscriptGet() {
        h.runTestSubscriptGet()
    }
    @TestCase
    func testSubscriptSet() {
        h.runTestSubscriptSet()
    }
    @TestCase
    func testAddReturnsOldValue() {
        h.runTestAddReturnsOldValue()
    }
    @TestCase
    func testRemoveNonExistent() {
        h.runTestRemoveNonExistent()
    }
    @TestCase
    func testClear() {
        h.runTestClear()
    }
    @TestCase
    func testRemoveIntKey() {
        h.runTestRemoveIntKey()
    }
    @TestCase
    func testRemoveStringKey() {
        h.runTestRemoveStringKey()
    }
    @TestCase
    func testRemoveFromMultiple() {
        h.runTestRemoveFromMultiple()
    }
    @TestCase
    func testRemoveAndReinsert() {
        h.runTestRemoveAndReinsert()
    }
    @TestCase
    func testKeys() {
        h.runTestKeys()
    }
    @TestCase
    func testValues() {
        h.runTestValues()
    }
    @TestCase
    func testToArray() {
        h.runTestToArray()
    }
    @TestCase
    func testIteration() {
        h.runTestIteration()
    }
    @TestCase
    func testAddAll() {
        h.runTestAddAll()
    }
    @TestCase
    func testRemoveAll() {
        h.runTestRemoveAll()
    }
    @TestCase
    func testRemoveIf() {
        h.runTestRemoveIf()
    }
    @TestCase
    func testContainsAllKeys() {
        h.runTestContainsAllKeys()
    }
    @TestCase
    func testResizeOnManyInserts() {
        h.runTestResizeOnManyInserts()
    }
    @TestCase
    func testResizePreservesData() {
        h.runTestResizePreservesData()
    }
    @TestCase
    func testLargeMap() {
        h.runTestLargeMap()
    }
    @TestCase
    func testOverwriteValue() {
        h.runTestOverwriteValue()
    }
    @TestCase
    func testManyRemovesAndInserts() {
        h.runTestManyRemovesAndInserts()
    }
    @TestCase
    func testIntKeys() {
        h.runTestIntKeys()
    }
    @TestCase
    func testSequentialIntKeys() {
        h.runTestSequentialIntKeys()
    }
    @TestCase
    func testNegativeKeys() {
        h.runTestNegativeKeys()
    }
    @TestCase
    func testVeryLargeMap() {
        h.runTestVeryLargeMap()
    }
    @TestCase
    func testMixedOperations() {
        h.runTestMixedOperations()
    }
}
