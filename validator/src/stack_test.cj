package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail

@Test
public class StackTest {
    @TestCase
    public func testNewStackIsEmpty(): Unit {
        let stack = Stack<String>()
        @Assert(stack.empty(), true)
        @Assert(stack.size(), 0)
    }

    @TestCase
    public func testPushSingleItem(): Unit {
        let stack = Stack<String>()
        stack.push("test")
        @Assert(stack.empty(), false)
        @Assert(stack.size(), 1)
    }

    @TestCase
    public func testPushMultipleItems(): Unit {
        let stack = Stack<Int64>()
        stack.push(1)
        stack.push(2)
        stack.push(3)
        @Assert(stack.size(), 3)
        @Assert(stack.empty(), false)
    }

    @TestCase
    public func testPeekEmptyStack(): Unit {
        let stack = Stack<String>()
        let result = stack.peek()
        @Assert(result.isSome(), false)
    }

    @TestCase
    public func testPeekSingleItem(): Unit {
        let stack = Stack<String>()
        stack.push("hello")
        let result = stack.peek()
        @Assert(result.isSome(), true)
        if (let Some(value) <- result) {
            @Assert(value, "hello")
        } else {
            @Fail("result is not a Some")
        }
        // Stack should still have the item
        @Assert(stack.size(), 1)
    }

    @TestCase
    public func testPeekMultipleItems(): Unit {
        let stack = Stack<Int64>()
        stack.push(10)
        stack.push(20)
        stack.push(30)

        let result = stack.peek()
        @Assert(result.isSome(), true)
        if (let Some(value) <- result) {
            @Assert(value, 30) // Should return the last pushed item
        } else {
            @Fail("result is not a Some")
        }
        @Assert(stack.size(), 3) // Size should remain unchanged
    }

    @TestCase
    public func testPopEmptyStack(): Unit {
        let stack = Stack<String>()
        let result = stack.pop()
        @Assert(result.isSome(), false)
    }

    @TestCase
    public func testPopSingleItem(): Unit {
        let stack = Stack<String>()
        stack.push("test")

        let result = stack.pop()
        @Assert(result.isSome(), true)
        if (let Some(value) <- result) {
            @Assert(value, "test")
        } else {
            @Fail("result is not a Some")
        }
        @Assert(stack.empty(), true)
        @Assert(stack.size(), 0)
    }

    @TestCase
    public func testPopMultipleItems(): Unit {
        let stack = Stack<Int64>()
        stack.push(1)
        stack.push(2)
        stack.push(3)

        // Pop items in LIFO order
        let third = stack.pop()
        if (let Some(value) <- third) {
            @Assert(value, 3)
        } else {
            @Fail("third is not a Some")
        }
        @Assert(stack.size(), 2)

        let second = stack.pop()
        if (let Some(value) <- second) {
            @Assert(value, 2)
        } else {
            @Fail("second is not a Some")
        }
        @Assert(stack.size(), 1)

        let first = stack.pop()
        if (let Some(value) <- first) {
            @Assert(value, 1)
        } else {
            @Fail("first is not a Some")
        }
        @Assert(stack.empty(), true)
    }

    @TestCase
    public func testLifoOrder(): Unit {
        let stack = Stack<String>()
        stack.push("first")
        stack.push("second")
        stack.push("third")

        // Verify LIFO (Last In, First Out) behavior
        if (let Some(value) <- stack.pop()) {
            @Assert(value, "third")
        } else {
            @Fail("third is not a Some")
        }
        if (let Some(value) <- stack.pop()) {
            @Assert(value, "second")
        } else {
            @Fail("second is not a Some")
        }
        if (let Some(value) <- stack.pop()) {
            @Assert(value, "first")
        } else {
            @Fail("first is not a Some")
        }
    }

    @TestCase
    public func testMixedOperations(): Unit {
        let stack = Stack<Int64>()

        // Push some items
        stack.push(100)
        stack.push(200)
        @Assert(stack.size(), 2)

        // Peek without removing
        if (let Some(value) <- stack.peek()) {
            @Assert(value, 200)
        } else {
            @Fail("value is not a Some")
        }
        @Assert(stack.size(), 2) // Size unchanged

        // Pop one item
        if (let Some(value) <- stack.pop()) {
            @Assert(value, 200)
        } else {
            @Fail("value is not a Some")
        }
        @Assert(stack.size(), 1)

        // Push another item
        stack.push(300)
        @Assert(stack.size(), 2)

        // Peek the new top
        if (let Some(value) <- stack.peek()) {
            @Assert(value, 300)
        } else {
            @Fail("value is not a Some")
        }
    }

    @TestCase
    public func testPopAllItems(): Unit {
        let stack = Stack<String>()
        stack.push("a")
        stack.push("b")
        stack.push("c")

        // Pop all items
        stack.pop()
        stack.pop()
        stack.pop()

        @Assert(stack.empty(), true)
        @Assert(stack.size(), 0)

        // Try to pop from empty stack
        let result = stack.pop()
        @Assert(result.isSome(), false)
    }

    @TestCase
    public func testStringStack(): Unit {
        let stack = Stack<String>()
        stack.push("hello")
        stack.push("world")

        if (let Some(value) <- stack.peek()) {
            @Assert(value, "world")
        } else {
            @Fail("value is not a Some")
        }

        if (let Some(value) <- stack.pop()) {
            @Assert(value, "world")
        } else {
            @Fail("value is not a Some")
        }

        if (let Some(value) <- stack.pop()) {
            @Assert(value, "hello")
        } else {
            @Fail("value is not a Some")
        }

        @Assert(stack.empty(), true)
    }

    @TestCase
    public func testPushNullOrDefaultValues(): Unit {
        let stack = Stack<Int64>()

        // Test pushing default/zero values
        stack.push(0)
        @Assert(stack.size(), 1)

        if (let Some(value) <- stack.peek()) {
            @Assert(value, 0)
        } else {
            @Fail("value is not a Some")
        }

        if (let Some(value) <- stack.pop()) {
            @Assert(value, 0)
        } else {
            @Fail("value is not a Some")
        }

        @Assert(stack.empty(), true)
    }

    @TestCase
    public func testPeekMultipleTimes(): Unit {
        let stack = Stack<String>()
        stack.push("constant")

        // Multiple peeks should return the same value
        if (let Some(value1) <- stack.peek()) {
            @Assert(value1, "constant")
        } else {
            @Fail("value1 is not a Some")
        }
        if (let Some(value2) <- stack.peek()) {
            @Assert(value2, "constant")
        } else {
            @Fail("value2 is not a Some")
        }
        if (let Some(value3) <- stack.peek()) {
            @Assert(value3, "constant")
        } else {
            @Fail("value3 is not a Some")
        }

        // Size should remain unchanged
        @Assert(stack.size(), 1)
        @Assert(stack.empty(), false)
    }

    @TestCase
    public func testLargeStack(): Unit {
        let stack = Stack<Int64>()
        let itemCount = 1000

        // Push many items
        for (i in 0..itemCount) {
            stack.push(i)
        }

        @Assert(stack.size(), itemCount)
        @Assert(stack.empty(), false)

        // Peek should return the last item
        if (let Some(value) <- stack.peek()) {
            @Assert(value, itemCount - 1)
        } else {
            @Fail("value is not a Some")
        }

        // Pop all items and verify order
        for (i in (itemCount - 1)..=0 : -1) {
            if (let Some(value) <- stack.pop()) {
                @Assert(value, i)
            } else {
                @Fail("value is not a Some")
            }
        }

        @Assert(stack.empty(), true)
        @Assert(stack.size(), 0)
    }

    @TestCase
    public func testBooleanStack(): Unit {
        let stack = Stack<Bool>()

        stack.push(true)
        stack.push(false)
        stack.push(true)

        @Assert(stack.size(), 3)

        if (let Some(value) <- stack.pop()) {
            @Assert(value, true)
        } else {
            @Fail("value is not a Some")
        }
        if (let Some(value) <- stack.pop()) {
            @Assert(value, false)
        } else {
            @Fail("value is not a Some")
        }
        if (let Some(value) <- stack.pop()) {
            @Assert(value, true)
        } else {
            @Fail("value is not a Some")
        }

        @Assert(stack.empty(), true)
    }
}
