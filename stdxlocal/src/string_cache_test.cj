package stdxlocal

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase

@Test
public class StringCacheTest {
    @TestCase
    public func testEmptyCache(): Unit {
        let cache = StringCache()

        @Assert(true, cache.isEmpty())
        @Assert(0, cache.size())
        @Assert(false, cache.contains("test"))
    }

    @TestCase
    public func testInternReturnsSameInstance(): Unit {
        let cache = StringCache()
        let str1 = cache.intern("hello")
        let str2 = cache.intern("hello")

        // Test that same string returns same instance (reference equality)
        @Assert(true, refEq(str1, str2))
        @Assert(true, str1.value == str2.value)
        @Assert(true, str1.value == "hello")
        @Assert(1, cache.size())
    }

    @TestCase
    public func testInternDifferentStrings(): Unit {
        let cache = StringCache()
        let str1 = cache.intern("hello")
        let str2 = cache.intern("world")

        @Assert(true, str1.value == "hello")
        @Assert(true, str2.value == "world")
        // Different strings should have different instances
        @Assert(true, !refEq(str1, str2))
        @Assert(2, cache.size())
    }

    @TestCase
    public func testContains(): Unit {
        let cache = StringCache()
        cache.intern("test")

        @Assert(true, cache.contains("test"))
        @Assert(false, cache.contains("nonexistent"))
    }

    @TestCase
    public func testSizeTracking(): Unit {
        let cache = StringCache()

        @Assert(0, cache.size())
        cache.intern("first")
        @Assert(1, cache.size())
        cache.intern("second")
        @Assert(2, cache.size())
        cache.intern("first") // Duplicate, should not increase size
        @Assert(2, cache.size())
    }

    @TestCase
    public func testClear(): Unit {
        let cache = StringCache()
        cache.intern("test1")
        cache.intern("test2")

        @Assert(2, cache.size())
        @Assert(false, cache.isEmpty())

        cache.clear()

        @Assert(0, cache.size())
        @Assert(true, cache.isEmpty())
        @Assert(false, cache.contains("test1"))
        @Assert(false, cache.contains("test2"))
    }

    @TestCase
    public func testMultipleInternCalls(): Unit {
        let cache = StringCache()
        let str1 = cache.intern("hello")
        let str2 = cache.intern("hello")
        let str3 = cache.intern("hello")

        // All should return the same instance
        @Assert(true, refEq(str1, str2))
        @Assert(true, refEq(str2, str3))
        @Assert(true, refEq(str1, str3))
        @Assert(1, cache.size())
    }

    @TestCase
    public func testMixedStrings(): Unit {
        let cache = StringCache()
        let strings = ["a", "b", "c", "a", "b", "d"]

        for (str in strings) {
            cache.intern(str)
        }

        @Assert(4, cache.size()) // a, b, c, d
        @Assert(true, cache.contains("a"))
        @Assert(true, cache.contains("b"))
        @Assert(true, cache.contains("c"))
        @Assert(true, cache.contains("d"))
    }

    @TestCase
    public func testEmptyString(): Unit {
        let cache = StringCache()
        let str1 = cache.intern("")
        let str2 = cache.intern("")

        // Empty strings should return same instance
        @Assert(true, refEq(str1, str2))
        @Assert(1, cache.size())
        @Assert(true, cache.contains(""))
    }

    @TestCase
    public func testInitialCapacity(): Unit {
        let cache = StringCache(100)
        cache.intern("test")

        @Assert(1, cache.size())
        @Assert(true, cache.contains("test"))
    }

    @TestCase
    public func testReferenceEqualityAfterClear(): Unit {
        let cache = StringCache()
        let str1 = cache.intern("hello")
        cache.clear()
        let str2 = cache.intern("hello")

        // After clear, new instance should be created
        @Assert(true, !refEq(str1, str2))
        @Assert(true, str1.value == str2.value) // Value equality still holds
    }

    @TestCase
    public func testRefEqMemoryReference(): Unit {
        let cache = StringCache()
        let str1 = cache.intern("test")
        let str2 = cache.intern("test")
        let str3 = cache.intern("different")

        // Same interned strings should have same memory reference
        @Assert(true, refEq(str1, str2))
        
        // Different strings should have different memory references
        @Assert(false, refEq(str1, str3))
        
        // Test with multiple intern calls
        let str4 = cache.intern("test")
        @Assert(true, refEq(str1, str4))
        @Assert(true, refEq(str2, str4))
    }
    @TestCase
    public func testEmptyConcurrentCache(): Unit {
        let cache = ConcurrentStringCache()

        @Assert(true, cache.isEmpty())
        @Assert(0, cache.size())
        @Assert(false, cache.contains("test"))
    }

    @TestCase
    public func testConcurrentInternReturnsSameInstance(): Unit {
        let cache = ConcurrentStringCache()
        let str1 = cache.intern("hello")
        let str2 = cache.intern("hello")

        // Test that same string returns same instance
        @Assert(true, refEq(str1, str2))
        @Assert(true, str1.value == str2.value)
        @Assert(true, str1.value == "hello")
        @Assert(1, cache.size())
    }

    @TestCase
    public func testConcurrentInternDifferentStrings(): Unit {
        let cache = ConcurrentStringCache()
        let str1 = cache.intern("hello")
        let str2 = cache.intern("world")

        @Assert(true, str1.value == "hello")
        @Assert(true, str2.value == "world")
        // Different strings should have different instances
        @Assert(true, !refEq(str1, str2))
        @Assert(2, cache.size())
    }

    @TestCase
    public func testConcurrentContains(): Unit {
        let cache = ConcurrentStringCache()
        cache.intern("test")

        @Assert(true, cache.contains("test"))
        @Assert(false, cache.contains("nonexistent"))
    }

    @TestCase
    public func testConcurrentSizeTracking(): Unit {
        let cache = ConcurrentStringCache()

        @Assert(0, cache.size())
        cache.intern("first")
        @Assert(1, cache.size())
        cache.intern("second")
        @Assert(2, cache.size())
        cache.intern("first") // Duplicate, should not increase size
        @Assert(2, cache.size())
    }

    @TestCase
    public func testConcurrentClear(): Unit {
        let cache = ConcurrentStringCache()
        cache.intern("test1")
        cache.intern("test2")

        @Assert(2, cache.size())
        @Assert(false, cache.isEmpty())

        cache.clear()

        @Assert(0, cache.size())
        @Assert(true, cache.isEmpty())
        @Assert(false, cache.contains("test1"))
        @Assert(false, cache.contains("test2"))
    }

    @TestCase
    public func testConcurrentMultipleInternCalls(): Unit {
        let cache = ConcurrentStringCache()
        let str1 = cache.intern("hello")
        let str2 = cache.intern("hello")
        let str3 = cache.intern("hello")

        // All should return the same instance
        @Assert(true, refEq(str1, str2))
        @Assert(true, refEq(str2, str3))
        @Assert(true, refEq(str1, str3))
        @Assert(1, cache.size())
    }

    @TestCase
    public func testConcurrentMixedStrings(): Unit {
        let cache = ConcurrentStringCache()
        let strings = ["a", "b", "c", "a", "b", "d"]

        for (str in strings) {
            cache.intern(str)
        }

        @Assert(4, cache.size()) // a, b, c, d
        @Assert(true, cache.contains("a"))
        @Assert(true, cache.contains("b"))
        @Assert(true, cache.contains("c"))
        @Assert(true, cache.contains("d"))
    }

    @TestCase
    public func testConcurrentEmptyString(): Unit {
        let cache = ConcurrentStringCache()
        let str1 = cache.intern("")
        let str2 = cache.intern("")

        @Assert(true, refEq(str1, str2))
        @Assert(1, cache.size())
        @Assert(true, cache.contains(""))
    }

    @TestCase
    public func testConcurrentInitialCapacity(): Unit {
        let cache = ConcurrentStringCache(100)
        cache.intern("test")

        @Assert(1, cache.size())
        @Assert(true, cache.contains("test"))
    }

    @TestCase
    public func testConcurrentRefEqMemoryReference(): Unit {
        let cache = ConcurrentStringCache()
        let str1 = cache.intern("test")
        let str2 = cache.intern("test")
        let str3 = cache.intern("different")

        // Same interned strings should have same memory reference
        @Assert(true, refEq(str1, str2))
        
        // Different strings should have different memory references
        @Assert(false, refEq(str1, str3))
        
        // Test with multiple intern calls
        let str4 = cache.intern("test")
        @Assert(true, refEq(str1, str4))
        @Assert(true, refEq(str2, str4))
    }

    @TestCase
    public func testInternWithFCMPString(): Unit {
        let cache = StringCache()
        let fcmp1 = FCMPString("test")
        let fcmp2 = FCMPString("test")
        let result1 = cache.intern(fcmp1)
        let result2 = cache.intern(fcmp2)

        // Should return same cached instance
        @Assert(true, refEq(result1, result2))
        @Assert(true, result1.value == "test")
        @Assert(1, cache.size())
    }

    @TestCase
    public func testConcurrentInternWithFCMPString(): Unit {
        let cache = ConcurrentStringCache()
        let fcmp1 = FCMPString("test")
        let fcmp2 = FCMPString("test")
        let result1 = cache.intern(fcmp1)
        let result2 = cache.intern(fcmp2)

        // Should return same cached instance
        @Assert(true, refEq(result1, result2))
        @Assert(true, result1.value == "test")
        @Assert(1, cache.size())
    }

    @TestCase
    public func testFCMPStringHashCode(): Unit {
        let fcmp1 = FCMPString("hello")
        let fcmp2 = FCMPString("hello")
        let fcmp3 = FCMPString("world")

        // Same strings should have same hashcode
        @Assert(true, fcmp1.hashCode() == fcmp2.hashCode())
        // Different strings should have different hashcodes (likely)
        @Assert(true, fcmp1.hashCode() != fcmp3.hashCode())
        @Assert(true, fcmp1.value == "hello")
    }

    @TestCase
    public func testStringCacheManagerInternString(): Unit {
        let result1 = StringCacheManager.intern("test")
        let result2 = StringCacheManager.intern("test")

        // Should return same cached instance
        @Assert(true, refEq(result1, result2))
        @Assert(true, result1.value == "test")
    }

    @TestCase
    public func testStringCacheManagerInternFCMPString(): Unit {
        let fcmp1 = FCMPString("manager_test")
        let fcmp2 = FCMPString("manager_test")
        let result1 = StringCacheManager.intern(fcmp1)
        let result2 = StringCacheManager.intern(fcmp2)

        // Should return same cached instance
        @Assert(true, refEq(result1, result2))
        @Assert(true, result1.value == "manager_test")
    }

    @TestCase
    public func testStringCacheManagerSharedCache(): Unit {
        let result1 = StringCacheManager.intern("shared")
        let result2 = StringCacheManager.intern("shared")

        // Should use the same static cache
        @Assert(true, refEq(result1, result2))
        @Assert(true, StringCacheManager.stringCache.contains("shared"))
    }
    
    @TestCase
    public func testFCMPStringInequality(): Unit {
        let fcmp1 = FCMPString("hello")
        let fcmp2 = FCMPString("hello")
        let fcmp3 = FCMPString("world")

        // Different FCMPString objects should not be equal by reference
        @Assert(true, fcmp1 != fcmp2)
        @Assert(true, fcmp1 != fcmp3)
        @Assert(true, fcmp2 != fcmp3)
    }
    
    @TestCase
    public func testFCMPStringEqualitySameReference(): Unit {
        let fcmp1 = FCMPString("test")
        let sameRef = fcmp1

        // Same reference should be equal
        @Assert(true, fcmp1 == sameRef)
        @Assert(false, fcmp1 != sameRef)
    }
    
    @TestCase
    public func testHashCollisionIntern(): Unit {
        let cache = StringCache()
        
        // "Aa" and "BB" have the same hashcode in Java's String.hashCode()
        // s[0]*31 + s[1]
        // 'A' = 65, 'a' = 97 => 65*31 + 97 = 2015 + 97 = 2112
        // 'B' = 66, 'B' = 66 => 66*31 + 66 = 2046 + 66 = 2112
        let str1 = cache.intern("Aa")
        let str2 = cache.intern("BB")
        
        // Both should be cached but different instances
        @Assert(true, str1.value == "Aa")
        @Assert(true, str2.value == "BB")
        @Assert(true, !refEq(str1, str2))
        @Assert(2, cache.size())
        
        // Test that re-interning returns correct cached versions
        let str1Again = cache.intern("Aa")
        let str2Again = cache.intern("BB")
        @Assert(true, refEq(str1, str1Again))
        @Assert(true, refEq(str2, str2Again))
    }
    
    @TestCase
    public func testHashCollisionContains(): Unit {
        let cache = StringCache()
        
        // Create hash collision
        cache.intern("Aa")
        cache.intern("BB")
        
        // Both should be found via contains
        @Assert(true, cache.contains("Aa"))
        @Assert(true, cache.contains("BB"))
        @Assert(false, cache.contains("AaBB"))
    }
    
    @TestCase
    public func testHashCollisionMultipleStrings(): Unit {
        let cache = StringCache()
        
        // Multiple hash collisions
        // AaAa, AaBB, BBAa, BBBB all have hashcode 2031744
        cache.intern("AaAa")
        cache.intern("AaBB")
        cache.intern("BBAa")
        cache.intern("BBBB")
        
        @Assert(4, cache.size())
        @Assert(true, cache.contains("AaAa"))
        @Assert(true, cache.contains("AaBB"))
        @Assert(true, cache.contains("BBAa"))
        @Assert(true, cache.contains("BBBB"))
        
        // Re-intern should return same instances
        let aaaa1 = cache.intern("AaAa")
        let aaaa2 = cache.intern("AaAa")
        @Assert(true, refEq(aaaa1, aaaa2))
    }
    
    @TestCase
    public func testConcurrentHashCollisionIntern(): Unit {
        let cache = ConcurrentStringCache()
        
        // Test hash collision in concurrent cache
        let str1 = cache.intern("Aa")
        let str2 = cache.intern("BB")
        
        @Assert(true, str1.value == "Aa")
        @Assert(true, str2.value == "BB")
        @Assert(true, !refEq(str1, str2))
        @Assert(2, cache.size())
        
        // Re-intern should return cached versions
        let str1Again = cache.intern("Aa")
        let str2Again = cache.intern("BB")
        @Assert(true, refEq(str1, str1Again))
        @Assert(true, refEq(str2, str2Again))
    }
    
    @TestCase
    public func testConcurrentHashCollisionContains(): Unit {
        let cache = ConcurrentStringCache()
        
        cache.intern("Aa")
        cache.intern("BB")
        
        @Assert(true, cache.contains("Aa"))
        @Assert(true, cache.contains("BB"))
        @Assert(false, cache.contains("AaBB"))
    }
    
    @TestCase
    public func testConcurrentHashCollisionMultiple(): Unit {
        let cache = ConcurrentStringCache()
        
        cache.intern("AaAa")
        cache.intern("AaBB")
        cache.intern("BBAa")
        cache.intern("BBBB")
        
        @Assert(4, cache.size())
        @Assert(true, cache.contains("AaAa"))
        @Assert(true, cache.contains("AaBB"))
        @Assert(true, cache.contains("BBAa"))
        @Assert(true, cache.contains("BBBB"))
    }
    
    @TestCase
    public func testFCMPStringValueProperty(): Unit {
        let fcmp = FCMPString("testvalue")
        @Assert("testvalue", fcmp.value)
        
        // Verify value can be read
        let val = fcmp.value
        @Assert("testvalue", val)
    }
}
