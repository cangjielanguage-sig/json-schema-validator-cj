package jsonschemavalidator

import std.collection.Map
import std.collection.ArrayList
import std.collection.EquatableCollection
import std.collection.MapEntryView
import std.collection.Set
import std.collection.HashSet
import std.core.Iterator
import std.binary.*
/**
 * Swiss Map - A high-performance hash map implementation ported from Java.
 * 
 * @param K the type of keys, must be Hashable and Equatable
 * @param V the type of values
 */
public class SwissMap<K, V> <: Map<K, V> where K <: Hashable & Equatable<K> {
    // Control byte constants (matching Java implementation)
    private static let EMPTY: Int8 = -128i8
    private static let TOMB_STONE: Int8 = -2i8
    
    // Hash masks (matching Java implementation)
    private static let H1_MASK: Int64 = 0xFFFFFF80
    private static let H2_MASK: Int64 = 0x0000007F
    
    // Default initial capacity
    private static let DEFAULT_INITIAL_CAPACITY: Int = 16
    
    // Default expansion factor (matching Java: 0.5f)
    private static let DEFAULT_EXPANSION: Float64 = 0.5
    
    // Group structure
    private var group: Group<K, V>
    private var expansion: Float64 = DEFAULT_EXPANSION
    private var platform: Platform = Platform64Ex()
    private var dead: Int = 0
    private var limit: Int
    private var resident: Int = 0
    
    /**
     * Creates a new SwissMap with default initial capacity.
     */
    public init() {
        this(DEFAULT_INITIAL_CAPACITY, DEFAULT_EXPANSION, Platform64Ex())
    }
    
    /**
     * Creates a new SwissMap with the specified initial capacity.
     */
    public init(initialCapacity: Int) {
        this(initialCapacity, DEFAULT_EXPANSION, Platform64Ex())
    }
    
    /**
     * Creates a new SwissMap with the specified initial capacity and expansion factor.
     */
    public init(initialCapacity: Int, expansion: Float64) {
        this(initialCapacity, expansion, Platform64Ex())
    }
    
    /**
     * Internal initialization method matching Java constructor.
     */
    private init(n: Int, x: Float64, p: Platform) {
        let a = p.maxAvgGroupLoad()
        let s = p.shift()
        let m = p.maxGroups()
        this.expansion = x
        this.platform = p
        let z = max(min(m, (n + a - 1) / a), 1)
        limit = z * a
        group = Group(z, s)
    }
    
    /**
     * Creates a new SwissMap from another SwissMap.
     */
    public init(m: SwissMap<K, V>) {
        this(m.size, m.expansion, m.platform)
        for ((k, v) in m) {
            add(k, v)
        }
    }
    
    /**
     * Hash function matching Java implementation.
     */
    private func hash(key: K): Int64 {
        let h = key.hashCode()
        // Java: (h) ^ (h >>> 7) ^ (h >>> 25)
        // For Int64, we use >> (arithmetic shift)
        let h1 = h >> 7
        let h2 = h >> 25
        return h ^ h1 ^ h2
    }
    
    /**
     * Counts trailing zeros in a long value.
     */
    private static func numberOfTrailingZeros(n: Int64): Int {
        if (n == 0) {
            return 64
        }
        var count = 0
        var x = n
        while ((x & 1) == 0) {
            count += 1
            x = x >> 1
        }
        return count
    }
    
    /**
     * Helper function for max.
     */
    private static func max(a: Int, b: Int): Int {
        return if (a > b) { a } else { b }
    }
    
    /**
     * Helper function for min.
     */
    private static func min(a: Int, b: Int): Int {
        return if (a < b) { a } else { b }
    }
    
    /**
     * Helper function for equals.
     */
    private func equals(a: K, b: K): Bool {
        return a == b
    }
    
    /**
     * Resize if necessary.
     */
    private func resize(): Bool {
        if (resident < limit) {
            return false
        }
        
        var x: Int
        let g = group
        let p = platform
        let y = g.length()
        let z = Int64(Float64(y) * expansion)
        let s = p.shift()
        let a = p.maxAvgGroupLoad()
        x = min(p.maxGroups(), y + max(1, z))
        if (dead >= (resident >> 1)) {
            x = y
        }
        
        dead = 0
        resident = 0
        limit = x * a
        let oldGroup = group
        group = Group(x, s)
        oldGroup.forEach { k: K, v: V => 
            addInternal(k, v)
        }
        return true
    }
    
    /**
     * Internal add method.
     */
    private func addInternal(k: K, v: V): Unit {
        let h = hash(k)
        let hi = (h & H1_MASK) >> 7
        add(k, v, hi, Int8(h & H2_MASK))
    }
    
    /**
     * Internal add method with precomputed hash parts.
     */
    private func add(k: K, v: V, hi: Int, lo: Int8): Unit {
        let g = group
        var i = g.mod(hi)
        let p = platform
        let s = p.shift()
        let m = g.meta
        let d = m.data
        
        while (true) {
            let x = i << s
            let simd = p.simd(x, d)
            var t = p.eq(simd, lo)
            while (t != 0) {
                let n = numberOfTrailingZeros(t)
                let y = p.next(n)
                let j = x + y
                let key = g.getKey(j)
                if (key != k) {
                    t = t & !(1 << n)
                } else {
                    g.set(j, Option.Some(k), Option.Some(v))
                    return
                }
            }
            
            t = p.empty(simd)
            if (t != 0) {
                if (resize()) {
                    add(k, v, hi, lo)
                    return
                }
                
                let n = numberOfTrailingZeros(t)
                let y = p.next(n)
                let j = x + y
                g.add(j, k, v)
                m.add(j, lo)
                resident += 1
                return
            }
            
            let n = g.length()
            i += 1
            if (i >= n) {
                i = 0
            }
        }
    }
    
    /**
     * Gets the value associated with a key.
     */
    public func get(key: K): ?V {
        let h = hash(key)
        let hi = (h & H1_MASK) >> 7
        let lo = Int8(h & H2_MASK)
        let g = group
        var i = g.mod(hi)
        let p = platform
        let s = p.shift()
        let m = g.meta
        let d = m.data
        
        while (true) {
            let x = i << s
            let simd = p.simd(x, d)
            var t = p.eq(simd, lo)
            while (t != 0) {
                let n = numberOfTrailingZeros(t)
                let y = p.next(n)
                let j = x + y
                let k = g.getKey(j)
                if (k != key) {
                    t = t & !(1 << n)
                } else {
                    let r = g.getValue(j)
                    return Option.Some(r.getOrThrow())
                }
            }
            
            t = p.empty(simd)
            if (t != 0) {
                return Option.None
            }
            let n = g.length()
            i += 1
            if (i >= n) {
                i = 0
            }
        }
        throw IllegalArgumentException("Key not found")
    }
    
    /**
     * Checks if the map contains a key.
     */
    public func contains(key: K): Bool {
        let h = hash(key)
        let hi = (h & H1_MASK) >> 7
        let lo = Int8(h & H2_MASK)
        let g = group
        var i = g.mod(hi)
        let p = platform
        let s = p.shift()
        let m = g.meta
        let d = m.data
        
        while (true) {
            let x = i << s
            let simd = p.simd(x, d)
            var t = p.eq(simd, lo)
            while (t != 0) {
                let n = numberOfTrailingZeros(t)
                let y = p.next(n)
                let j = x + y
                let k = g.getKey(j)
                if (k != key) {
                    t = t & !(Int64(1) << n)
                } else {
                    return true
                }
            }
            
            t = p.empty(simd)
            if (t != 0) {
                return false
            }
            let n = g.length()
            i += 1
            if (i >= n) {
                i = 0
            }
        }
        return false
    }
    
    /**
     * Gets a node (entry) for a key.
     */
    private func node(key: K): ?(K, V) {
        let h = hash(key)
        let hi = (h & H1_MASK) >> 7
        let lo = Int8(h & H2_MASK)
        let g = group
        var i = g.mod(hi)
        let p = platform
        let s = p.shift()
        let m = g.meta
        let d = m.data
        
        while (true) {
            let x = i << s
            let simd = p.simd(x, d)
            var t = p.eq(simd, lo)
            while (t != 0) {
                let n = numberOfTrailingZeros(t)
                let y = p.next(n)
                let j = x + y
                let k = g.getKey(j)
                if (k.isNone() || key != k.getOrThrow()) {
                    t = t & !(1 << n)
                } else {
                    return Option.Some((k.getOrThrow(), g.getValue(j).getOrThrow()))
                }
            }
            
            t = p.empty(simd)
            if (t != 0) {
                return Option.None
            }
            let n = g.length()
            i += 1
            if (i >= n) {
                i = 0
            }
        }
        return Option.None
    }
    
    /**
     * Deletes a key from the map.
     */
    private func delete(key: K): Bool {
        let h = hash(key)
        let hi = (h & H1_MASK) >> 7
        let lo = Int8(h & H2_MASK)
        let g = group
        var i = g.mod(hi)
        let p = platform
        let s = p.shift()
        let m = g.meta
        let d = m.data
        
        while (true) {
            let x = i << s
            let simd = p.simd(x, d)
            var t = p.eq(simd, lo)
            while (t != 0) {
                let n = numberOfTrailingZeros(t)
                let y = p.next(n)
                let j = x + y
                let k = g.getKey(j)
                if (k != key) {
                    t = t & !(1 << n)
                } else {
                    if (p.empty(simd) != 0) {
                        m.add(j, EMPTY)
                        resident -= 1
                    } else {
                        m.add(j, TOMB_STONE)
                        dead += 1
                    }
                    g.set(j, Option.None, Option.None)
                    return true
                }
            }
            
            t = p.empty(simd)
            if (t != 0) {
                return false
            }
            let n = g.length()
            i += 1
            if (i >= n) {
                i = 0
            }
        }
        return false
    }
    
    /**
     * Puts a key-value pair into the map.
     */
    public func put(key: K, value: V): ?V {
        let h = hash(key)
        let hi = (h & H1_MASK) >> 7
        let lo = Int8(h & H2_MASK)
        let g = group
        var i = g.mod(hi)
        let p = platform
        let s = p.shift()
        let m = g.meta
        let d = m.data
        
        while (true) {
            let x = i << s
            let simd = p.simd(x, d)
            var t = p.eq(simd, lo)
            while (t != 0) {
                let n = numberOfTrailingZeros(t)
                let y = p.next(n)
                let j = x + y
                let k = g.getKey(j)
                if (k != key) {
                    t = t & !(1 << n)
                } else {
                    return g.set(j, Option.Some(key), Option.Some(value))
                }
            }
            
            t = p.empty(simd)
            if (t != 0) {
                if (resize()) {
                    add(key, value, hi, lo)
                    return Option.None
                }
                
                let n = numberOfTrailingZeros(t)
                let y = p.next(n)
                let j = x + y
                g.add(j, key, value)
                m.add(j, lo)
                resident += 1
                return Option.None
            }
            let n = g.length()
            i += 1
            if (i >= n) {
                i = 0
            }
        }
        return Option.None
    }
    
    /**
     * Removes a key-value pair from the map.
     */
    public func remove(key: K): ?V {
        let h = hash(key)
        let hi = (h & H1_MASK) >> 7
        let lo = Int8(h & H2_MASK)
        let g = group
        var i = g.mod(hi)
        let p = platform
        let s = p.shift()
        let m = g.meta
        let d = m.data
        
        while (true) {
            let x = i << s
            let simd = p.simd(x, d)
            var t = p.eq(simd, lo)
            while (t != 0) {
                let n = numberOfTrailingZeros(t)
                let y = p.next(n)
                let j = x + y
                let k = g.getKey(j)
                if (k.isNone() || key != k.getOrThrow()) {
                    t = t & !(1 << n)
                } else {
                    if (p.empty(simd) != 0) {
                        m.add(j, EMPTY)
                        resident -= 1
                    } else {
                        m.add(j, TOMB_STONE)
                        dead += 1
                    }
                    let r = g.set(j, Option.None, Option.None)
                    return r
                }
            }
            
            t = p.empty(simd)
            if (t != 0) {
                return Option.None
            }
            let n = g.length()
            i += 1
            if (i >= n) {
                i = 0
            }
        }
        return Option.None
    }
    
    /**
     * Removes all key-value pairs for the keys in the collection from the map.
     */
    public func remove(all!: Collection<K>): Unit {
        if (all.isEmpty()) {
            return
        }
        for (key in all) {
            delete(key)
        }
    }
    
    /**
     * Checks if the map contains all keys from the collection.
     */
    public func contains(all!: Collection<K>): Bool {
        if (all.isEmpty()) {
            return true
        }
        for (key in all) {
            if (!contains(key)) {
                return false
            }
        }
        return true
    }
    
    /**
     * Checks if the map is empty.
     */
    public func isEmpty(): Bool {
        return size == 0
    }
    
    /**
     * Gets the number of key-value pairs in the map.
     */
    public prop size: Int {
        get() {
            return resident - dead
        }
    }
    
    /**
     * Clears all entries from the map.
     */
    public func clear(): Unit {
        group.clear()
        dead = 0
        resident = 0
    }
    
    /**
     * Sets the expansion factor.
     */
    public func setExpansion(v: Float64): Unit {
        expansion = v
    }
    
    // /**
    //  * Checks if the map contains a value.
    //  */
    // public func containsValue(v: V): Bool {
    //     return group.containsValues(v)
    // }
    
    /**
     * Iterates over all entries.
     */
    public func forEach(f: (K, V) -> Unit): Unit {
        group.forEach(f)
    }
    
    /**
     * Gets an iterator over the key-value pairs in the map.
     */
    public func iterator(): Iterator<(K, V)> {
        return SwissMapIterator<K, V>(this)
    }
    
    /**
     * Index operator for setting values.
     */
    public operator func [](key: K, value!: V): Unit {
        put(key, value)
    }
    
    /**
     * Index operator for getting values.
     */
    public operator func [](key: K): V {
        if (let Some(value) <- get(key)) {
            return value
        }
        throw IllegalArgumentException("Key not found")
    }
    
    /**
     * Adds a key-value pair to the map.
     */
    public func add(key: K, value: V): ?V {
        return put(key, value)
    }
    
    /**
     * Adds all key-value pairs from the collection to the map.
     */
    public func add(all!: Collection<(K, V)>): Unit {
        if (all.isEmpty()) {
            return
        }
        for ((key, value) in all) {
            put(key, value)
        }
    }
    
    /**
     * Removes entries that match the predicate.
     */
    public func removeIf(predicate: (K, V) -> Bool): Unit {
        var toRemove = ArrayList<K>()
        for ((k, v) in this) {
            if (predicate(k, v)) {
                toRemove.add(k)
            }
        }
        for (key in toRemove) {
            delete(key)
        }
    }
    
    /**
     * Gets a view of all keys.
     */
    public func keys(): EquatableCollection<K> {
        var keyList = ArrayList<K>()
        for ((key, _) in this) {
            keyList.add(key)
        }
        return (keyList as EquatableCollection<K>).getOrThrow()
    }
    
    /**
     * Gets a view of all values.
     */
    public func values(): Collection<V> {
        var valueList = ArrayList<V>()
        for ((_, value) in this) {
            valueList.add(value)
        }
        return valueList
    }
    
    /**
     * Gets a view of all entries.
     */
    public func entryView(): Collection<(K, V)> {
        var entryList = ArrayList<(K, V)>()
        for (entry in this) {
            entryList.add(entry)
        }
        return entryList
    }
    
    /**
     * Gets a view of a specific entry for the given key.
     */
    public func entryView(k: K): MapEntryView<K, V> {
        return SwissMapEntryView<K, V>(this, k)
    }
    
    // Package-private accessors
    func getGroup(): Group<K, V> {
        return group
    }
}

/**
 * Meta class for managing control bytes.
 */
class Meta {
    private static let EMPTY: Int8 = -128i8
    private static let TOMB_STONE: Int8 = -2i8
    
    public var data: Array<Int8>
    
    public init(n: Int, s: Int) {
        let size = n << s
        data = Array<Int8>(size) {_ => EMPTY}
    }
    
    public func clear(): Unit {
        for (i in 0..data.size) {
            data[i] = EMPTY
        }
    }
    
    public func add(i: Int, v: Int8): Unit {
        data[i] = v
    }
    
    public static func exists(d: Array<Int8>, i: Int): Bool {
        let x = d[i]
        return x != EMPTY && x != TOMB_STONE
    }
}

/**
 * Group class for managing groups of slots.
 */
class Group<K, V> where K <: Hashable & Equatable<K> {
    private let len: Int64
    let meta: Meta
    private var keysGroup: Array<?K>
    private var vals: Array<?V>
    
    public init(n: Int, s: Int) {
        len = n
        let m = n << s
        keysGroup = Array<?K>(m) {_ => Option.None}
        vals = Array<?V>(m) {_ => Option.None}
        meta = Meta(n, s)
    }
    
    public func length(): Int {
        return len
    }
    
    public func clear(): Unit {
        for (i in 0..keysGroup.size) {
            keysGroup[i] = Option.None
            vals[i] = Option.None
        }
        meta.clear()
    }
    
    public func getKey(i: Int): ?K {
        return keysGroup[i]
    }
    
    public func getValue(i: Int): ?V {
        return vals[i]
    }
    
    public func mod(hi: Int64): Int64 {
        let n = len
        return if (hi < n) { hi } else { hi % n }
    }
    
    public func add(i: Int, k: K, v: V): Unit {
        keysGroup[i] = Option.Some(k)
        vals[i] = Option.Some(v)
    }
    
    public func set(i: Int, k: ?K, v: ?V): ?V {
        let w = vals
        let r = w[i]
        keysGroup[i] = k
        w[i] = v
        return r
    }
    
    // public func containsValues(o: V): Bool {
    //     let d = meta.data
    //     for (i in 0..d.size) {
    //         if (Meta.exists(d, i)) {
    //             if (let Some(v) <- vals[i]) {
    //                 if ((v as Equatable<V>).getOrThrow() == (o as Equatable<V>).getOrThrow()) {
    //                     return true
    //                 }
    //             }
    //         }
    //     }
    //     return false
    // }
    
    public func forEach(f: (K, V) -> Unit): Unit {
        let k = keysGroup
        let v = vals
        let d = meta.data
        for (i in 0..d.size) {
            if (Meta.exists(d, i)) {
                if (let Some(key) <- k[i]) {
                    if (let Some(value) <- v[i]) {
                        f(key, value)
                    }
                }
            }
        }
    }
}

/**
 * Platform interface for SIMD operations (simplified for Cangjie).
 */
private interface Platform {
    func simd(index: Int, array: Array<Int8>): Int64
    func empty(v: Int64): Int64
    func eq(v: Int64, w: Int8): Int64
    func next(n: Int): Int
    func shift(): Int
    func maxGroups(): Int
    func maxAvgGroupLoad(): Int
}

/**
 * Platform64Ex implementation (simplified, no SIMD).
 */
private class Platform64Ex <: Platform {
    private static let LO: Int64 = 0x0101010101010101
    // private static let HI: Int64 = -9187201950435737472
    private let bytes: Array<UInt8> = Array<UInt8>(8) {_ => 0x00}
    private let bytes2: Array<UInt8> = Array<UInt8>(8) {_ => 0x80}
    // private static let HI: Int64 = 0b1000000010000000100000001000000010000000100000001000000010000000
    // private static let HI: Int64 = 0b0111111101111111011111110111111101111111011111110111111101111111
    
    public func shift(): Int {
        return 3
    }
    
    public func next(n: Int): Int {
        return n >> 3
    }
    
    public func maxGroups(): Int {
        return 1 << 28
    }
    
    public func maxAvgGroupLoad(): Int {
        return 7
    }
    
    public func simd(i: Int, a: Array<Int8>): Int64 {
        // Simplified: read 8 bytes as Int64
        if (i + 8 > a.size) {
            return 0
        }
        var result: Int64 = 0
        for (j in 0..8) {
            if (i + j < a.size) {
                let byte = Int64(a[i + j])
                result = result | (byte << (j * 8))
            }
        }
        return result
    }
    
    public func empty(v: Int64): Int64 {
        var r2 = Int64.readBigEndian(bytes2)
        v.writeBigEndian(bytes)
        bytes[0] = bytes[0] ^ 0x80
        bytes[1] = bytes[1] ^ 0x80
        bytes[2] = bytes[2] ^ 0x80
        bytes[3] = bytes[3] ^ 0x80
        bytes[4] = bytes[4] ^ 0x80
        bytes[5] = bytes[5] ^ 0x80
        bytes[6] = bytes[6] ^ 0x80
        bytes[7] = bytes[7] ^ 0x80
        var r = Int64.readBigEndian(bytes)
        r = (r - LO) & !r
        r.writeBigEndian(bytes)
        bytes[0] = bytes[0] & 0x80
        bytes[1] = bytes[1] & 0x80
        bytes[2] = bytes[2] & 0x80
        bytes[3] = bytes[3] & 0x80
        bytes[4] = bytes[4] & 0x80
        bytes[5] = bytes[5] & 0x80
        bytes[6] = bytes[6] & 0x80
        bytes[7] = bytes[7] & 0x80
        return Int64.readBigEndian(bytes)
    }
    
    public func eq(v: Int64, w: Int8): Int64 {
        let w64 = Int64(w)
        var r = v ^ (LO * w64)
        r = (r - LO) & !r
        r.writeBigEndian(bytes)
        bytes[0] = bytes[0] & 0x80
        bytes[1] = bytes[1] & 0x80
        bytes[2] = bytes[2] & 0x80
        bytes[3] = bytes[3] & 0x80
        bytes[4] = bytes[4] & 0x80
        bytes[5] = bytes[5] & 0x80
        bytes[6] = bytes[6] & 0x80
        bytes[7] = bytes[7] & 0x80
        return Int64.readBigEndian(bytes)
    }
}

/**
 * Iterator implementation for SwissMap.
 */
private class SwissMapIterator<K, V> <: Iterator<(K, V)> where K <: Hashable & Equatable<K> {
    private let swissMap: SwissMap<K, V>
    private var index: Int = 0
    private var group: Group<K, V>
    
    public init(map: SwissMap<K, V>) {
        swissMap = map
        group = map.getGroup()
        advanceToNext()
    }
    
    private func advanceToNext(): Unit {
        let d = group.meta.data
        let n = d.size
        var i = index
        while (i < n) {
            if (Meta.exists(d, i)) {
                index = i
                return
            }
            i += 1
        }
        index = n
    }
    
    public func next(): ?(K, V) {
        if (index >= group.meta.data.size) {
            return Option.None
        }
        
        if (let Some(key) <- group.getKey(index)) {
            if (let Some(value) <- group.getValue(index)) {
                let result = (key, value)
                index += 1
                advanceToNext()
                return Option.Some(result)
            }
        }
        
        return Option.None
    }
}

/**
 * MapEntryView implementation for SwissMap.
 */
private class SwissMapEntryView<K, V> <: MapEntryView<K, V> where K <: Hashable & Equatable<K> {
    private let map: SwissMap<K, V>
    private let mapKey: K
    
    public init(map: SwissMap<K, V>, key: K) {
        this.map = map
        this.mapKey = key
    }
    
    public prop key: K {
        get() {
            return mapKey
        }
    }
    
    public mut prop value: ?V {
        get() {
            return map.get(mapKey)
        }
        set(newValue) {
            if (let Some(v) <- newValue) {
                map[mapKey] = v
            } else {
                map.remove(mapKey)
            }
        }
    }
}
