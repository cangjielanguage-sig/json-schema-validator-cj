package jsonschemavalidator.utils


import std.unittest.*
import std.unittest.testmacro.*

import std.collection.Set
import std.collection.HashSet
import std.collection.ReadOnlySet

@Test
 public class SetViewTest {

    @TestCase
    public func testUnion(): Unit {
      let a = HashSet<String>(["1", "2"])
      let b = HashSet<String>()
      let c = HashSet<String>(["3"])
      let setView = SetView<String>()
      setView.union(a).union(b).union(c)

      let iterator = setView.iterator()
      @Assert(Option<String>.Some("1"), iterator.next())
      @Assert(Option<String>.Some("2"), iterator.next())
      @Assert(Option<String>.Some("3"), iterator.next())
      @Assert(Option<String>.None, iterator.next())
      @Assert(Option<String>.None, iterator.next())
    }

    @TestCase
    public func testIsEmpty(): Unit {
      let setView = SetView<String>()
      @Assert(true, setView.isEmpty())
      @Assert(0, setView.size)

      let a = HashSet<String>()
      setView.union(a)
      @Assert(true, setView.isEmpty())
      @Assert(0, setView.size)

      let b = HashSet<String>(["1", "2"])
      setView.union(b)
      @Assert(false, setView.isEmpty())
      @Assert(2, setView.size)
    }

    @TestCase
    public func testContains(): Unit {
      let setView = SetView<String>()
      @Assert(false, setView.contains("1"))
      @Assert(false, setView.contains("2"))
      @Assert(false, setView.contains("3"))
      @Assert(false, setView.contains("4"))

      let a = HashSet<String>()
      setView.union(a)
      @Assert(false, setView.contains("1"))
      @Assert(false, setView.contains("2"))
      @Assert(false, setView.contains("3"))
      @Assert(false, setView.contains("4"))

      let b = HashSet<String>(["1", "2"])
      setView.union(b)
      @Assert(true, setView.contains("1"))
      @Assert(true, setView.contains("2"))
      @Assert(false, setView.contains("3"))
      @Assert(false, setView.contains("4"))

      let c = HashSet<String>(["3"])
      setView.union(c)
      @Assert(true, setView.contains("1"))
      @Assert(true, setView.contains("2"))
      @Assert(true, setView.contains("3"))
      @Assert(false, setView.contains("4"))
    }

    @TestCase
    public func testContainsAll(): Unit {
      let setView = SetView<String>()
      let emptySet = HashSet<String>()
      @Assert(true, setView.contains(all: emptySet))
      
      setView.union(emptySet)
      @Assert(true, setView.contains(all: emptySet))

      let b = HashSet<String>(["1", "2"])
      let b1 = HashSet<String>(["1"])
      let b2 = HashSet<String>(["1", "2"])
      let b3 = HashSet<String>(["1", "2", "3"])
      setView.union(b)

      @Assert(true, setView.contains(all: b))
      @Assert(true, setView.contains(all: b1))
      @Assert(true, setView.contains(all: b2))
      @Assert(false, setView.contains(all: b3))
    }

    @TestCase
    public func testToArray(): Unit {
      let a = HashSet<String>(["1", "2"])
      let b = HashSet<String>()
      let c = HashSet<String>(["3"])
      let setView = SetView<String>()
      setView.union(a).union(b).union(c)

      let resultArray = setView.toArray()
      @Assert(3, resultArray.size)
      @Assert("1", resultArray[0])
      @Assert("2", resultArray[1])
      @Assert("3", resultArray[2])
    }

 }