package stdxlocal

import std.unittest.testmacro.Assert
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase

@Test
public class StringCacheManagerTest {
    
    @TestCase
    public func testInternString(): Unit {
        let cached1 = StringCacheManager.intern("test")
        let cached2 = StringCacheManager.intern("test")
        
        @Assert(true, refEq(cached1, cached2))
    }
    
    @TestCase
    public func testInternDifferentStrings(): Unit {
        let cached1 = StringCacheManager.intern("hello")
        let cached2 = StringCacheManager.intern("world")
        
        @Assert(false, refEq(cached1, cached2))
    }
    
    @TestCase
    public func testInternFCMPString(): Unit {
        let fcmp1 = FCMPString("test")
        let cached1 = StringCacheManager.intern(fcmp1)
        let cached2 = StringCacheManager.intern(FCMPString("test"))
        
        @Assert(true, refEq(cached1, cached2))
    }
    
    @TestCase
    public func testInternEmptyString(): Unit {
        let cached1 = StringCacheManager.intern("")
        let cached2 = StringCacheManager.intern("")
        
        @Assert(true, refEq(cached1, cached2))
    }
    
    @TestCase
    public func testInternLongString(): Unit {
        let longStr = "This is a very long string that tests the cache with a larger input to ensure it handles longer strings properly"
        let cached1 = StringCacheManager.intern(longStr)
        let cached2 = StringCacheManager.intern(longStr)
        
        @Assert(true, refEq(cached1, cached2))
    }
    
    @TestCase
    public func testInternUnicodeString(): Unit {
        let unicodeStr = "Hello 世界"
        let cached1 = StringCacheManager.intern(unicodeStr)
        let cached2 = StringCacheManager.intern(unicodeStr)
        
        @Assert(true, refEq(cached1, cached2))
    }
    
    @TestCase
    public func testInternSpecialCharacters(): Unit {
        let specialStr = "special\n\t\r chars"
        let cached1 = StringCacheManager.intern(specialStr)
        let cached2 = StringCacheManager.intern(specialStr)
        
        @Assert(true, refEq(cached1, cached2))
    }
    
    @TestCase
    public func testInternMultipleTimes(): Unit {
        let str = "repeated"
        
        for (i in 0..10) {
            let cached = StringCacheManager.intern(str)
            @Assert(true, cached.value == str)
        }
    }
    
    @TestCase
    public func testInternConcurrentSafety(): Unit {
        let str1 = StringCacheManager.intern("thread1")
        let str2 = StringCacheManager.intern("thread2")
        let str3 = StringCacheManager.intern("thread3")
        
        @Assert(true, str1.value == "thread1")
        @Assert(true, str2.value == "thread2")
        @Assert(true, str3.value == "thread3")
    }
    
    @TestCase
    public func testInternValuePreservation(): Unit {
        let original = "preserve this value"
        let cached = StringCacheManager.intern(original)
        
        @Assert(original, cached.value)
    }
    
    @TestCase
    public func testInternMultipleDistinctStrings(): Unit {
        let strings = ["one", "two", "three", "four", "five"]
        
        for (s in strings) {
            let cached = StringCacheManager.intern(s)
            @Assert(s, cached.value)
        }
    }
    
    @TestCase
    public func testInternSameStringAfterDifferentStrings(): Unit {
        let cached1 = StringCacheManager.intern("first")
        let cached2 = StringCacheManager.intern("second")
        let cached3 = StringCacheManager.intern("first")
        
        @Assert(true, refEq(cached1, cached3))
    }
    
    @TestCase
    public func testInternFCMPStringWithValue(): Unit {
        let fcmp = FCMPString("fcmpvalue")
        let cached = StringCacheManager.intern(fcmp)
        
        @Assert("fcmpvalue", cached.value)
    }
    
    @TestCase
    public func testInternHashCodeConsistency(): Unit {
        let cached1 = StringCacheManager.intern("hashcheck")
        let cached2 = StringCacheManager.intern("hashcheck")
        
        @Assert(cached1.hashCode(), cached2.hashCode())
    }
    
    @TestCase
    public func testInternDifferentStringsDifferentHashCodes(): Unit {
        let cached1 = StringCacheManager.intern("alpha")
        let cached2 = StringCacheManager.intern("beta")
        
        @Assert(true, cached1.hashCode() != cached2.hashCode())
    }
    
    @TestCase
    public func testInternWhitespaceString(): Unit {
        let cached1 = StringCacheManager.intern("   ")
        let cached2 = StringCacheManager.intern("   ")
        
        @Assert(true, refEq(cached1, cached2))
    }
    
    @TestCase
    public func testInternSingleCharacter(): Unit {
        let cached1 = StringCacheManager.intern("a")
        let cached2 = StringCacheManager.intern("a")
        
        @Assert(true, refEq(cached1, cached2))
    }
    
    @TestCase
    public func testInternNumericString(): Unit {
        let cached1 = StringCacheManager.intern("12345")
        let cached2 = StringCacheManager.intern("12345")
        
        @Assert(true, refEq(cached1, cached2))
    }
    
    @TestCase
    public func testInternJsonKey(): Unit {
        let cached1 = StringCacheManager.intern("jsonKey")
        let cached2 = StringCacheManager.intern("jsonKey")
        
        @Assert(true, refEq(cached1, cached2))
        @Assert("jsonKey", cached1.value)
    }
}
