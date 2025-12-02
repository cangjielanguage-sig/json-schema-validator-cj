package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Fail

@Test
public class SwissMapTest {
    @TestCase
    public func testBasicPutAndGet(): Unit {
        let map = SwissMap<String, Int64>()
        map.put("key1", 100)
        map.put("key2", 200)
        
        if (let Some(value1) <- map.get("key1")) {
            @Assert(value1, 100)
        } else {
            @Fail("Expected value1")
        }
        
        if (let Some(value2) <- map.get("key2")) {
            @Assert(value2, 200)
        } else {
            @Fail("Expected value2")
        }
    }
    
    @TestCase
    public func testContains(): Unit {
        let map = SwissMap<String, Int64>()
        map.put("key1", 100)
        
        @Assert(map.contains("key1"), true)
        @Assert(map.contains("key2"), false)
    }
    
    @TestCase
    public func testRemove(): Unit {
        let map = SwissMap<String, Int64>()
        map.put("key1", 100)
        map.put("key2", 200)
        
        if (let Some(removed) <- map.remove("key1")) {
            @Assert(removed, 100)
        } else {
            @Fail("Expected removed value")
        }
        
        @Assert(map.contains("key1"), false)
        @Assert(map.contains("key2"), true)
    }
    
    @TestCase
    public func testSize(): Unit {
        let map = SwissMap<String, Int64>()
        @Assert(map.size, 0)
        @Assert(map.isEmpty(), true)
        
        map.put("key1", 100)
        @Assert(map.size, 1)
        @Assert(map.isEmpty(), false)
        
        map.put("key2", 200)
        @Assert(map.size, 2)
        
        map.remove("key1")
        @Assert(map.size, 1)
    }
    
    @TestCase
    public func testClear(): Unit {
        let map = SwissMap<String, Int64>()
        map.put("key1", 100)
        map.put("key2", 200)
        
        map.clear()
        @Assert(map.size, 0)
        @Assert(map.isEmpty(), true)
        @Assert(map.contains("key1"), false)
    }
    
    @TestCase
    public func testIterator(): Unit {
        let map = SwissMap<String, Int64>()
        map.put("key1", 100)
        map.put("key2", 200)
        map.put("key3", 300)
        
        var count = 0
        var foundKey1 = false
        var foundKey2 = false
        var foundKey3 = false
        
        for ((key, value) in map) {
            count += 1
            if (key == "key1" && value == 100) {
                foundKey1 = true
            }
            if (key == "key2" && value == 200) {
                foundKey2 = true
            }
            if (key == "key3" && value == 300) {
                foundKey3 = true
            }
        }
        
        @Assert(count, 3)
        @Assert(foundKey1, true)
        @Assert(foundKey2, true)
        @Assert(foundKey3, true)
    }
    
    @TestCase
    public func testIndexOperator(): Unit {
        let map = SwissMap<String, Int64>()
        map["key1"] = 100
        map["key2"] = 200
        
        if (let Some(value1) <- map.get("key1")) {
            @Assert(value1, 100)
        } else {
            @Fail("Expected value1")
        }
        
        if (let Some(value2) <- map.get("key2")) {
            @Assert(value2, 200)
        } else {
            @Fail("Expected value2")
        }
    }
    
    @TestCase
    public func testInitialCapacity(): Unit {
        let map = SwissMap<String, Int64>(32)
        map.put("key1", 100)
        @Assert(map.contains("key1"), true)
    }
    
    @TestCase
    public func testUpdateExistingKey(): Unit {
        let map = SwissMap<String, Int64>()
        map.put("key1", 100)
        
        if (let Some(oldValue) <- map.put("key1", 200)) {
            @Assert(oldValue, 100)
        } else {
            @Fail("Expected old value")
        }
        
        if (let Some(newValue) <- map.get("key1")) {
            @Assert(newValue, 200)
        } else {
            @Fail("Expected new value")
        }
    }
    
    // Tests with Int64 keys
    @TestCase
    public func testInt64KeyBasicPutAndGet(): Unit {
        let map = SwissMap<Int64, String>()
        map.put(1, "value1")
        map.put(2, "value2")
        map.put(3, "value3")
        
        if (let Some(value1) <- map.get(1)) {
            @Assert(value1, "value1")
        } else {
            @Fail("Expected value1")
        }
        
        if (let Some(value2) <- map.get(2)) {
            @Assert(value2, "value2")
        } else {
            @Fail("Expected value2")
        }
        
        if (let Some(value3) <- map.get(3)) {
            @Assert(value3, "value3")
        } else {
            @Fail("Expected value3")
        }
    }
    
    @TestCase
    public func testInt64KeyContains(): Unit {
        let map = SwissMap<Int64, String>()
        map.put(100, "test")
        map.put(200, "test2")
        
        @Assert(map.contains(100), true)
        @Assert(map.contains(200), true)
        @Assert(map.contains(300), false)
    }
    
    @TestCase
    public func testInt64KeyRemove(): Unit {
        let map = SwissMap<Int64, String>()
        map.put(1, "value1")
        map.put(2, "value2")
        map.put(3, "value3")
        @Assert(map.size, 3)
        
        if (let Some(removed) <- map.remove(2)) {
            @Assert(removed, "value2")
        } else {
            @Fail("Expected removed value")
        }
        
        @Assert(map.contains(1), true)
        @Assert(map.contains(2), false)
        @Assert(map.contains(3), true)
    }
    
    @TestCase
    public func testInt64KeySize(): Unit {
        let map = SwissMap<Int64, Int64>()
        @Assert(map.size, 0)
        @Assert(map.isEmpty(), true)
        
        map.put(1, 100)
        @Assert(map.size, 1)
        @Assert(map.isEmpty(), false)
        
        map.put(2, 200)
        map.put(3, 300)
        @Assert(map.size, 3)
        
        map.remove(2)
        @Assert(map.size, 2)
    }
    
    @TestCase
    public func testInt64KeyIterator(): Unit {
        let map = SwissMap<Int64, String>()
        map.put(10, "ten")
        map.put(20, "twenty")
        map.put(30, "thirty")
        
        var count = 0
        var found10 = false
        var found20 = false
        var found30 = false
        
        for ((key, value) in map) {
            count += 1
            if (key == 10 && value == "ten") {
                found10 = true
            }
            if (key == 20 && value == "twenty") {
                found20 = true
            }
            if (key == 30 && value == "thirty") {
                found30 = true
            }
        }
        
        @Assert(count, 3)
        @Assert(found10, true)
        @Assert(found20, true)
        @Assert(found30, true)
    }
    
    @TestCase
    public func testInt64KeyIndexOperator(): Unit {
        let map = SwissMap<Int64, String>()
        map[1] = "one"
        map[2] = "two"
        map[3] = "three"
        
        if (let Some(value1) <- map.get(1)) {
            @Assert(value1, "one")
        } else {
            @Fail("Expected value1")
        }
        
        if (let Some(value2) <- map.get(2)) {
            @Assert(value2, "two")
        } else {
            @Fail("Expected value2")
        }
        
        // Test getter operator that throws
        @Assert(map[1], "one")
        @Assert(map[2], "two")
        @Assert(map[3], "three")
    }
    
    @TestCase
    public func testInt64KeyUpdateExistingKey(): Unit {
        let map = SwissMap<Int64, String>()
        map.put(100, "old")
        
        if (let Some(oldValue) <- map.put(100, "new")) {
            @Assert(oldValue, "old")
        } else {
            @Fail("Expected old value")
        }
        
        if (let Some(newValue) <- map.get(100)) {
            @Assert(newValue, "new")
        } else {
            @Fail("Expected new value")
        }
    }
    
    @TestCase
    public func testInt64KeyLargeValues(): Unit {
        let map = SwissMap<Int64, String>()
        map.put(9223372036854775807, "max")
        map.put(-9223372036854775808, "min")
        map.put(0, "zero")
        
        if (let Some(maxValue) <- map.get(9223372036854775807)) {
            @Assert(maxValue, "max")
        } else {
            @Fail("Expected max value")
        }
        
        if (let Some(minValue) <- map.get(-9223372036854775808)) {
            @Assert(minValue, "min")
        } else {
            @Fail("Expected min value")
        }
        
        if (let Some(zeroValue) <- map.get(0)) {
            @Assert(zeroValue, "zero")
        } else {
            @Fail("Expected zero value")
        }
    }
    
    @TestCase
    public func testInt64KeyNegativeValues(): Unit {
        let map = SwissMap<Int64, Int64>()
        map.put(-1, 100)
        map.put(-100, 200)
        map.put(-1000, 300)
        
        if (let Some(value1) <- map.get(-1)) {
            @Assert(value1, 100)
        } else {
            @Fail("Expected value1")
        }
        
        if (let Some(value2) <- map.get(-100)) {
            @Assert(value2, 200)
        } else {
            @Fail("Expected value2")
        }
        
        @Assert(map.contains(-1), true)
        @Assert(map.contains(-100), true)
        @Assert(map.contains(1), false)
    }
    
    @TestCase
    public func testInt64KeyManyEntries(): Unit {
        let map = SwissMap<Int64, Int64>()
        // Add many entries to test resizing
        for (i in 0..100) {
            map.put(i, i * 10)
        }
        
        @Assert(map.size, 99) // 0 to 100 inclusive
        
        // Verify some entries
        if (let Some(value0) <- map.get(0)) {
            @Assert(value0, 0)
        } else {
            @Fail("Expected value0")
        }
        
        if (let Some(value50) <- map.get(50)) {
            @Assert(value50, 500)
        } else {
            @Fail("Expected value50")
        }
        
        if (let Some(value100) <- map.get(100)) {
            @Assert(value100, 1000)
        } else {
            @Fail("Expected value100")
        }
    }
    
    @TestCase
    public func testInt64KeyAddMethod(): Unit {
        let map = SwissMap<Int64, String>()
        
        // Test add returns None for new key
        if (let None <- map.add(1, "one")) {
            // Expected
        } else {
            @Fail("Expected None for new key")
        }
        
        // Test add returns old value for existing key
        if (let Some(oldValue) <- map.add(1, "ONE")) {
            @Assert(oldValue, "one")
        } else {
            @Fail("Expected old value")
        }
        
        if (let Some(newValue) <- map.get(1)) {
            @Assert(newValue, "ONE")
        } else {
            @Fail("Expected new value")
        }
    }
    
    @TestCase
    public func testInt64KeyEntryView(): Unit {
        let map = SwissMap<Int64, String>()
        map.put(42, "answer")
        
        let entryView = map.entryView(42)
        @Assert(entryView.key, 42)
        
        if (let Some(value) <- entryView.value) {
            @Assert(value, "answer")
        } else {
            @Fail("Expected value")
        }
        
        // Test updating through entry view
        entryView.value = Some("updated")
        if (let Some(updatedValue) <- map.get(42)) {
            @Assert(updatedValue, "updated")
        } else {
            @Fail("Expected updated value")
        }
    }
    
    // Tests for keys method
    @TestCase
    public func testKeysEmptyMap(): Unit {
        let map = SwissMap<String, Int64>()
        let keys = map.keys()
        
        @Assert(keys.isEmpty(), true)
        @Assert(keys.size, 0)
    }
    
    @TestCase
    public func testKeysWithStringKeys(): Unit {
        let map = SwissMap<String, Int64>()
        map.put("key1", 100)
        map.put("key2", 200)
        map.put("key3", 300)
        
        let keys = map.keys()
        @Assert(keys.size, 3)
        @Assert(keys.contains("key1"), true)
        @Assert(keys.contains("key2"), true)
        @Assert(keys.contains("key3"), true)
        @Assert(keys.contains("key4"), false)
    }
    
    @TestCase
    public func testKeysAfterRemove(): Unit {
        let map = SwissMap<String, Int64>()
        map.put("key1", 100)
        map.put("key2", 200)
        map.put("key3", 300)
        
        let keysBefore = map.keys()
        @Assert(keysBefore.size, 3)
        @Assert(keysBefore.contains("key1"), true)
        @Assert(keysBefore.contains("key2"), true)
        
        map.remove("key2")
        
        let keysAfter = map.keys()
        @Assert(keysAfter.size, 2)
        @Assert(keysAfter.contains("key1"), true)
        @Assert(keysAfter.contains("key2"), false)
        @Assert(keysAfter.contains("key3"), true)
    }
    
    @TestCase
    public func testKeysAfterClear(): Unit {
        let map = SwissMap<String, Int64>()
        map.put("key1", 100)
        map.put("key2", 200)
        
        let keysBefore = map.keys()
        @Assert(keysBefore.size, 2)
        
        map.clear()
        
        let keysAfter = map.keys()
        @Assert(keysAfter.isEmpty(), true)
        @Assert(keysAfter.size, 0)
    }
    
    @TestCase
    public func testKeysIteration(): Unit {
        let map = SwissMap<String, Int64>()
        map.put("key1", 100)
        map.put("key2", 200)
        map.put("key3", 300)
        
        let keys = map.keys()
        var count = 0
        var foundKey1 = false
        var foundKey2 = false
        var foundKey3 = false
        
        for (key in keys) {
            count += 1
            if (key == "key1") {
                foundKey1 = true
            }
            if (key == "key2") {
                foundKey2 = true
            }
            if (key == "key3") {
                foundKey3 = true
            }
        }
        
        @Assert(count, 3)
        @Assert(foundKey1, true)
        @Assert(foundKey2, true)
        @Assert(foundKey3, true)
    }
    
    @TestCase
    public func testKeysWithInt64Keys(): Unit {
        let map = SwissMap<Int64, String>()
        map.put(1, "one")
        map.put(2, "two")
        map.put(3, "three")
        map.put(100, "hundred")
        
        let keys = map.keys()
        @Assert(keys.size, 4)
        @Assert(keys.contains(1), true)
        @Assert(keys.contains(2), true)
        @Assert(keys.contains(3), true)
        @Assert(keys.contains(100), true)
        @Assert(keys.contains(4), false)
    }
    
    @TestCase
    public func testKeysWithInt64KeysAfterUpdate(): Unit {
        let map = SwissMap<Int64, String>()
        map.put(1, "one")
        map.put(2, "two")
        
        let keysBefore = map.keys()
        @Assert(keysBefore.size, 2)
        @Assert(keysBefore.contains(1), true)
        @Assert(keysBefore.contains(2), true)
        
        // Update existing key - should not change keys collection size
        map.put(1, "ONE")
        
        let keysAfter = map.keys()
        @Assert(keysAfter.size, 2)
        @Assert(keysAfter.contains(1), true)
        @Assert(keysAfter.contains(2), true)
    }
    
    @TestCase
    public func testKeysWithManyEntries(): Unit {
        let map = SwissMap<Int64, Int64>()
        // Add many entries to test resizing
        for (i in 0..50) {
            map.put(i, i * 10)
        }
        
        let keys = map.keys()
        @Assert(keys.size, 51) // 0 to 50 inclusive
        
        // Verify some keys exist
        @Assert(keys.contains(0), true)
        @Assert(keys.contains(25), true)
        @Assert(keys.contains(50), true)
        @Assert(keys.contains(51), false)
    }
    
    @TestCase
    public func testKeysWithNegativeInt64Keys(): Unit {
        let map = SwissMap<Int64, String>()
        map.put(-1, "minus_one")
        map.put(-100, "minus_hundred")
        map.put(0, "zero")
        map.put(1, "one")
        
        let keys = map.keys()
        @Assert(keys.size, 4)
        @Assert(keys.contains(-1), true)
        @Assert(keys.contains(-100), true)
        @Assert(keys.contains(0), true)
        @Assert(keys.contains(1), true)
        @Assert(keys.contains(-2), false)
    }
}

