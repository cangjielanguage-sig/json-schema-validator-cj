package stdxlocal.encoding.json

import std.unittest.testmacro.Assert
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase

@Test
public class WriteBufferTest {
    
    @TestCase
    public func testConstructor(): Unit {
        let buff = WriteBuffer(16)
        @Assert(0, buff.size)
    }
    
    @TestCase
    public func testConstructorWithSmallCapacity(): Unit {
        let buff = WriteBuffer(5)
        @Assert(0, buff.size)
    }
    
    @TestCase
    public func testConstructorWithLargeCapacity(): Unit {
        let buff = WriteBuffer(1000)
        @Assert(0, buff.size)
    }
    
    @TestCase
    public func testAppendByte(): Unit {
        let buff = WriteBuffer(16)
        buff.append(b'a')
        @Assert(1, buff.size)
        
        buff.append(b'b')
        @Assert(2, buff.size)
    }
    
    @TestCase
    public func testAppendString(): Unit {
        let buff = WriteBuffer(16)
        buff.append("hello")
        @Assert(5, buff.size)
    }
    
    @TestCase
    public func testAppendEmptyString(): Unit {
        let buff = WriteBuffer(16)
        buff.append("")
        @Assert(0, buff.size)
    }
    
    @TestCase
    public func testAppendInt(): Unit {
        let buff = WriteBuffer(16)
        buff.append(42)
        @Assert(true, buff.size > 0)
    }
    
    @TestCase
    public func testAppendNegativeInt(): Unit {
        let buff = WriteBuffer(16)
        buff.append(-123)
        @Assert(true, buff.size > 0)
    }
    
    @TestCase
    public func testAppendZero(): Unit {
        let buff = WriteBuffer(16)
        buff.append(0)
        @Assert(true, buff.size > 0)
    }
    
    @TestCase
    public func testAppendLargeInt(): Unit {
        let buff = WriteBuffer(32)
        buff.append(9223372036854775807)
        @Assert(true, buff.size > 0)
    }
    
    @TestCase
    public func testAppendFloat(): Unit {
        let buff = WriteBuffer(16)
        buff.append(3.14)
        @Assert(true, buff.size > 0)
    }
    
    @TestCase
    public func testAppendNegativeFloat(): Unit {
        let buff = WriteBuffer(16)
        buff.append(-2.718)
        @Assert(true, buff.size > 0)
    }
    
    @TestCase
    public func testAppendFloatZero(): Unit {
        let buff = WriteBuffer(16)
        buff.append(0.0)
        @Assert(true, buff.size > 0)
    }
    
    @TestCase
    public func testAppendBoolTrue(): Unit {
        let buff = WriteBuffer(16)
        buff.append(true)
        @Assert(4, buff.size)
    }
    
    @TestCase
    public func testAppendBoolFalse(): Unit {
        let buff = WriteBuffer(16)
        buff.append(false)
        @Assert(5, buff.size)
    }
    
    @TestCase
    public func testAppendBlank(): Unit {
        let buff = WriteBuffer(16)
        buff.appendBlank(4)
        @Assert(4, buff.size)
        
        buff.appendBlank(2)
        @Assert(6, buff.size)
    }
    
    @TestCase
    public func testRemoveTail(): Unit {
        let buff = WriteBuffer(16)
        buff.append("hello")
        @Assert(5, buff.size)
        
        buff.removetail()
        @Assert(4, buff.size)
        
        buff.removetail()
        @Assert(3, buff.size)
    }
    
    @TestCase
    public func testRemoveTailFromEmpty(): Unit {
        let buff = WriteBuffer(16)
        buff.removetail()
        @Assert(0, buff.size)
    }
    
    @TestCase
    public func testGetAndClear(): Unit {
        let buff = WriteBuffer(16)
        buff.append("test")
        
        let data = buff.getAndClear()
        @Assert(4, data.size)
        @Assert(0, buff.size)
    }
    
    @TestCase
    public func testGetAndClearEmpty(): Unit {
        let buff = WriteBuffer(16)
        
        let data = buff.getAndClear()
        @Assert(0, data.size)
        @Assert(0, buff.size)
    }
    
    @TestCase
    public func testMultipleAppends(): Unit {
        let buff = WriteBuffer(32)
        buff.append(b'{')
        buff.append("\"key\"")
        buff.append(b':')
        buff.append(42)
        buff.append(b'}')
        
        @Assert(true, buff.size > 0)
    }
    
    @TestCase
    public func testCapacityExpansion(): Unit {
        let buff = WriteBuffer(16)
        buff.append("This is a long string that exceeds the initial capacity")
        @Assert(true, buff.size > 16)
    }
    
    @TestCase
    public func testAppendArray(): Unit {
        let buff = WriteBuffer(16)
        let arr = "hello".toArray()
        buff.append(arr)
        @Assert(5, buff.size)
    }
    
    @TestCase
    public func testReuseAfterClear(): Unit {
        let buff = WriteBuffer(16)
        buff.append("first")
        buff.getAndClear()
        
        buff.append("second")
        @Assert(6, buff.size)
    }
    
    @TestCase
    public func testAppendEscape(): Unit {
        let buff = WriteBuffer(16)
        buff.appendEscape("normal")
        @Assert(6, buff.size)
    }
    
    @TestCase
    public func testChainedAppends(): Unit {
        let buff = WriteBuffer(32)
        buff.append(b'a').append(b'b').append(b'c')
        @Assert(3, buff.size)
    }
}
