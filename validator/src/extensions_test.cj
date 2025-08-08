package jsonschemavalidator

import std.collection.ArrayList
import std.collection.HashMap
import std.collection.HashSet
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import std.fs.File

@Test
public class ExtensionsTest {
    @TestCase
    public func fileReadAllTextSuccess(): Unit {
        let path = "../test/suite/remotes/unknownKeyword/my_identifier.json"
        let content = File.readAllText(path)
        @Assert(true, content.isSome())
        @Assert(true, content.getOrThrow().size > 0)
    }

    @TestCase
    public func fileReadAllTextMissingReturnsNone(): Unit {
        let path = "../test/suite/remotes/unknownKeyword/__missing__.json"
        let content = File.readAllText(path)
        @Assert(true, content.isNone())
    }

    @TestCase
    public func arrayHashCodeDeterministicAndChangesOnMutation(): Unit {
        let a = ["a", "b", "c"]
        let h1 = a.hashCode()
        let h2 = a.hashCode()
        @Assert(h1, h2)
        let b = ["a", "b", "d"]
        let h3 = b.hashCode()
        @Assert(true, h1 != h3)
    }

    @TestCase
    public func arrayListHashCodeDeterministicAndChangesOnMutation(): Unit {
        let list = ArrayList<String>()
        list.add("a");
        list.add("b")
        let h1 = list.hashCode()
        let h2 = list.hashCode()
        @Assert(h1, h2)
        list.add("c")
        let h3 = list.hashCode()
        @Assert(true, h1 != h3)
    }

    @TestCase
    public func hashSetHashCodeDeterministicAndChangesOnMutation(): Unit {
        let set = HashSet<String>()
        set.add("x");
        set.add("y")
        let h1 = set.hashCode()
        let h2 = set.hashCode()
        @Assert(h1, h2)
        set.add("z")
        let h3 = set.hashCode()
        @Assert(true, h1 != h3)
    }

    @TestCase
    public func hashMapHashCodeDeterministicAndChangesOnMutation(): Unit {
        let map = HashMap<String, Int64>([("a", 1), ("b", 2)])
        let h1 = map.hashCode()
        let h2 = map.hashCode()
        @Assert(h1, h2)
        map.remove("b")
        map.addIfAbsent("b", 3)
        let h3 = map.hashCode()
        @Assert(true, h1 != h3)
    }
}
