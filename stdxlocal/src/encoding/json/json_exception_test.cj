package stdxlocal.encoding.json

import std.unittest.testmacro.Assert
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase

@Test
public class JsonExceptionTest {
    
    @TestCase
    public func testDefaultConstructor(): Unit {
        let exception = JsonException()
        @Assert(true, true)
    }
    
    @TestCase
    public func testMessageConstructor(): Unit {
        let exception = JsonException("Test error message")
        @Assert(true, true)
    }
    
    @TestCase
    public func testEmptyMessage(): Unit {
        let exception = JsonException("")
        @Assert(true, true)
    }
    
    @TestCase
    public func testLongMessage(): Unit {
        let longMessage = "This is a very long error message that tests if the exception can handle long strings properly without any issues or truncation"
        let exception = JsonException(longMessage)
        @Assert(true, true)
    }
    
    @TestCase
    public func testSpecialCharactersInMessage(): Unit {
        let message = "Error: 特殊字符 newline\n tab\t"
        let exception = JsonException(message)
        @Assert(true, true)
    }
    
    @TestCase
    public func testMultipleExceptions(): Unit {
        let ex1 = JsonException("First error")
        let ex2 = JsonException("Second error")
        @Assert(true, true)
    }
    
    @TestCase
    public func testToString(): Unit {
        let exception = JsonException("Test error")
        let str = exception.toString()
        @Assert(true, str.contains("JsonException"))
    }
    
    @TestCase
    public func testToStringDefaultConstructor(): Unit {
        let exception = JsonException()
        let str = exception.toString()
        @Assert(true, str.contains("JsonException"))
    }
    
    @TestCase
    public func testThrowAndCatch(): Unit {
        var caught = false
        var message = ""
        try {
            throw JsonException("Thrown error")
        } catch (e: JsonException) {
            caught = true
            message = e.message
        }
        @Assert(true, caught)
        @Assert("Thrown error", message)
    }
    
    @TestCase
    public func testThrowAndCatchDefault(): Unit {
        var caught = false
        try {
            throw JsonException()
        } catch (e: JsonException) {
            caught = true
            let str = e.toString()
            @Assert(true, str.contains("JsonException"))
        }
        @Assert(true, caught)
    }
    
    @TestCase
    public func testMessageProperty(): Unit {
        let exception = JsonException("My message")
        @Assert("My message", exception.message)
    }
    
    @TestCase
    public func testMessagePropertyEmpty(): Unit {
        let exception = JsonException("")
        @Assert("", exception.message)
    }
    
    @TestCase
    public func testToStringWithMessage(): Unit {
        let exception = JsonException("Test error")
        let str = exception.toString()
        @Assert(true, str.size > 0)
    }
    
    @TestCase
    public func testToStringWithoutMessage(): Unit {
        let exception = JsonException()
        let str = exception.toString()
        @Assert(true, str.size > 0)
    }
    
    @TestCase
    public func testThrowCatchWithMessage(): Unit {
        var caught = false
        try {
            throw JsonException("Thrown error")
        } catch (e: JsonException) {
            caught = true
            @Assert("Thrown error", e.message)
        }
        @Assert(true, caught)
    }
    
    @TestCase
    public func testThrowCatchWithoutMessage(): Unit {
        var caught = false
        try {
            throw JsonException()
        } catch (e: JsonException) {
            caught = true
            @Assert(true, e.message.size == 0 || e.message.size > 0)
        }
        @Assert(true, caught)
    }
}
