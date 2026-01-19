package stdx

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
}
