package jsonschemavalidator

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.fail
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import std.collection.ArrayList

@Test
public class LazyHashSetTest {
    @TestCase
    public func testEmptyLazyHashSet(): Unit {
        let lazySet = LazyHashSet<String>()

        @Assert(lazySet.isEmpty(), true)
        @Assert(lazySet.size, 0)
        @Assert(lazySet.contains("test"), false)
    }

    @TestCase
    public func testAddElement(): Unit {
        let lazySet = LazyHashSet<String>()

        lazySet.add("test")
        @Assert(lazySet.isEmpty(), false)
        @Assert(lazySet.size, 1)
        @Assert(lazySet.contains("test"), true)
    }

    @TestCase
    public func testAddDuplicateElement(): Unit {
        let lazySet = LazyHashSet<String>()

        lazySet.add("test")
        lazySet.add("test")
        @Assert(lazySet.size, 1)
    }

    @TestCase
    public func testAddAll(): Unit {
        let lazySet = LazyHashSet<String>()
        let collection = ArrayList<String>()
        collection.add("item1")
        collection.add("item2")

        lazySet.add(all: collection)
        @Assert(lazySet.size, 2)
        @Assert(lazySet.contains("item1"), true)
        @Assert(lazySet.contains("item2"), true)
    }

    @TestCase
    public func testRemoveElement(): Unit {
        let lazySet = LazyHashSet<String>()
        lazySet.add("test")

        let removed = lazySet.remove("test")
        @Assert(removed, true)
        @Assert(lazySet.isEmpty(), true)
        @Assert(lazySet.size, 0)
    }

    @TestCase
    public func testRemoveNonExistentElement(): Unit {
        let lazySet = LazyHashSet<String>()

        let removed = lazySet.remove("nonexistent")
        @Assert(removed, false)
        @Assert(lazySet.isEmpty(), true)
    }

    @TestCase
    public func testClear(): Unit {
        let lazySet = LazyHashSet<String>()
        lazySet.add("test1")
        lazySet.add("test2")

        lazySet.clear()
        @Assert(lazySet.isEmpty(), true)
        @Assert(lazySet.size, 0)
    }

    @TestCase
    public func testConstructorWithCollection(): Unit {
        let collection = ArrayList<String>()
        collection.add("item1")
        collection.add("item2")

        let lazySet = LazyHashSet<String>(collection)
        @Assert(lazySet.isEmpty(), false)
        @Assert(lazySet.size, 2)
        @Assert(lazySet.contains("item1"), true)
        @Assert(lazySet.contains("item2"), true)
    }

    @TestCase
    public func testConstructorWithEmptyCollection(): Unit {
        let collection = ArrayList<String>()
        let lazySet = LazyHashSet<String>(collection)

        @Assert(lazySet.isEmpty(), true)
        @Assert(lazySet.size, 0)
    }

    @TestCase
    public func testIterator(): Unit {
        let lazySet = LazyHashSet<String>()
        lazySet.add("item1")
        lazySet.add("item2")

        let iterator = lazySet.iterator()
        let items = ArrayList<String>()
        while (let Some(item) <- iterator.next()) {
            items.add(item)
        }

        @Assert(items.size, 2)
        @Assert(items.contains("item1"), true)
        @Assert(items.contains("item2"), true)
    }

    @TestCase
    public func testEmptyIterator(): Unit {
        let lazySet = LazyHashSet<String>()
        let iterator = lazySet.iterator()

        @Assert(iterator.next().isNone(), true)
    }
}
