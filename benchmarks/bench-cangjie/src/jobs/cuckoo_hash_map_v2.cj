package jsonschemavalidatorbenchmarks.jobs

import std.collection.*
import std.random.*

// Entry struct for cache locality
struct CuckooEntry<K, V> {
    var hash: Int64 // -1 = empty slot
    var key: K
    var value: V

    @Frozen
    init() {
        hash = -1
        key = unsafe { zeroValue<K>() }
        value = unsafe { zeroValue<V>() }
    }

    @Frozen
    init(h: Int64, k: K, v: V) {
        hash = h
        key = k
        value = v
    }
}

// Optimized Cuckoo Hash Map - O(1) worst-case lookup
public class CuckooHashMapV2<K, V> <: Map<K, V> where K <: Hashable & Equatable<K> {
    private static let DEFAULT_CAPACITY: Int64 = 16
    private static let MAX_LOAD_FACTOR: Float64 = 0.45
    private static let MAX_KICKS: Int64 = 500
    private static let MAX_STASH_SIZE: Int64 = 4

    // Single array: first half = table0, second half = table1
    private var entries: Array<CuckooEntry<K, V>>
    private var tableSize: Int64 // size of each table (total capacity = tableSize * 2)
    private var _size: Int64 = 0
    private var maxLoad: Int64
    private var mask: Int64

    // Stash for overflow entries (handles edge cases in cuckoo hashing)
    private var stash: ArrayList<CuckooEntry<K, V>>

    // Hash coefficients (inline, no interface!)
    private var seed0: UInt64
    private var seed1: UInt64

    @Frozen
    public init() {
        tableSize = DEFAULT_CAPACITY
        mask = tableSize - 1
        maxLoad = Int64(Float64(tableSize * 2) * MAX_LOAD_FACTOR)
        entries = Array<CuckooEntry<K, V>>(tableSize * 2, repeat: CuckooEntry<K, V>())
        stash = ArrayList<CuckooEntry<K, V>>()
        let rng = Random()
        seed0 = rng.nextUInt64() | 1 // ensure odd
        seed1 = rng.nextUInt64() | 1
    }

    @Frozen
    public init(initialCapacity: Int64) {
        // Inline ceilPow2 to avoid calling member before init
        let cap = if (initialCapacity < DEFAULT_CAPACITY) {
            DEFAULT_CAPACITY
        } else {
            initialCapacity
        }
        var x = cap - 1
        x = x | (x >> 1)
        x = x | (x >> 2)
        x = x | (x >> 4)
        x = x | (x >> 8)
        x = x | (x >> 16)
        x = x | (x >> 32)
        tableSize = x + 1
        mask = tableSize - 1
        maxLoad = Int64(Float64(tableSize * 2) * MAX_LOAD_FACTOR)
        entries = Array<CuckooEntry<K, V>>(tableSize * 2, repeat: CuckooEntry<K, V>())
        stash = ArrayList<CuckooEntry<K, V>>()
        let rng = Random()
        seed0 = rng.nextUInt64() | 1
        seed1 = rng.nextUInt64() | 1
    }

    @Frozen
    public prop size: Int64 {
        get() {
            _size
        }
    }

    @Frozen
    public func isEmpty(): Bool {
        _size == 0
    }

    // O(1) lookup - 2 table checks + small stash scan
    @Frozen
    public func get(key: K): ?V {
        let h = computeHash(key.hashCode())

        // Check table 0
        let idx0 = hash0(h)
        let e0 = entries[idx0]
        if (e0.hash == h && e0.key == key) {
            return e0.value
        }

        // Check table 1
        let idx1 = hash1(h) + tableSize
        let e1 = entries[idx1]
        if (e1.hash == h && e1.key == key) {
            return e1.value
        }

        // Check stash (small, bounded by MAX_STASH_SIZE)
        for (e in stash) {
            if (e.hash == h && e.key == key) {
                return e.value
            }
        }

        return None
    }

    // O(1) contains - same as get but returns bool
    @Frozen
    public func contains(key: K): Bool {
        let h = computeHash(key.hashCode())

        let idx0 = hash0(h)
        let e0 = entries[idx0]
        if (e0.hash == h && e0.key == key) {
            return true
        }

        let idx1 = hash1(h) + tableSize
        let e1 = entries[idx1]
        if (e1.hash == h && e1.key == key) {
            return true
        }

        // Check stash
        for (e in stash) {
            if (e.hash == h && e.key == key) {
                return true
            }
        }

        return false
    }

    @Frozen
    public func contains(all!: Collection<K>): Bool {
        for (k in all) {
            if (!contains(k)) {
                return false
            }
        }
        true
    }

    @Frozen
    public func add(key: K, value: V): ?V {
        let h = computeHash(key.hashCode())

        // Check if key exists in table 0
        let idx0 = hash0(h)
        var e0 = entries[idx0]
        if (e0.hash == h && e0.key == key) {
            let oldVal = e0.value
            entries[idx0] = CuckooEntry<K, V>(h, key, value)
            return oldVal
        }

        // Check if key exists in table 1
        let idx1 = hash1(h) + tableSize
        var e1 = entries[idx1]
        if (e1.hash == h && e1.key == key) {
            let oldVal = e1.value
            entries[idx1] = CuckooEntry<K, V>(h, key, value)
            return oldVal
        }

        // Check if key exists in stash
        for (i in 0..stash.size) {
            let e = stash[i]
            if (e.hash == h && e.key == key) {
                let oldVal = e.value
                stash[i] = CuckooEntry<K, V>(h, key, value)
                return oldVal
            }
        }

        // Check load factor
        if (_size >= maxLoad) {
            grow()
            return add(key, value) // retry after grow
        }

        // Insert new entry with cuckoo displacement
        if (!insertWithKicks(h, key, value)) {
            // insertWithKicks returns false only when stash is full
            // Grow and retry
            grow()
            return add(key, value)
        }

        _size++
        return None
    }

    @Frozen
    public func add(all!: Collection<(K, V)>): Unit {
        for ((k, v) in all) {
            add(k, v)
        }
    }

    @Frozen
    public func remove(key: K): ?V {
        let h = computeHash(key.hashCode())

        // Check table 0
        let idx0 = hash0(h)
        let e0 = entries[idx0]
        if (e0.hash == h && e0.key == key) {
            let oldVal = e0.value
            entries[idx0] = CuckooEntry<K, V>()
            _size--
            return oldVal
        }

        // Check table 1
        let idx1 = hash1(h) + tableSize
        let e1 = entries[idx1]
        if (e1.hash == h && e1.key == key) {
            let oldVal = e1.value
            entries[idx1] = CuckooEntry<K, V>()
            _size--
            return oldVal
        }

        // Check stash
        for (i in 0..stash.size) {
            let e = stash[i]
            if (e.hash == h && e.key == key) {
                let oldVal = e.value
                stash.remove(at: i)
                _size--
                return oldVal
            }
        }

        return None
    }

    @Frozen
    public func remove(all!: Collection<K>): Unit {
        for (k in all) {
            remove(k)
        }
    }

    @Frozen
    public func removeIf(predicate: (K, V) -> Bool): Unit {
        for (i in 0..(tableSize * 2)) {
            let e = entries[i]
            if (e.hash >= 0 && predicate(e.key, e.value)) {
                entries[i] = CuckooEntry<K, V>()
                _size--
            }
        }
        // Also check stash (iterate backwards to safely remove)
        var i = stash.size - 1
        while (i >= 0) {
            let e = stash[i]
            if (predicate(e.key, e.value)) {
                stash.remove(at: i)
                _size--
            }
            i--
        }
    }

    @Frozen
    public func clear(): Unit {
        for (i in 0..(tableSize * 2)) {
            entries[i] = CuckooEntry<K, V>()
        }
        stash.clear()
        _size = 0
    }

    @Frozen
    public operator func [](key: K): V {
        match (get(key)) {
            case Some(v) => v
            case None => throw NoneValueException("Key not found")
        }
    }

    @Frozen
    public operator func [](key: K, value!: V): Unit {
        add(key, value)
    }

    @Frozen
    public func keys(): EquatableCollection<K> {
        CuckooMapKeysV2<K, V>(this)
    }

    @Frozen
    public func values(): Collection<V> {
        CuckooMapValuesV2<K, V>(this)
    }

    @Frozen
    public func iterator(): Iterator<(K, V)> {
        CuckooMapIteratorV2<K, V>(this)
    }

    @Frozen
    public func toArray(): Array<(K, V)> {
        let result = Array<(K, V)>(_size, repeat: unsafe { (zeroValue<K>(), zeroValue<V>()) })
        var idx = 0
        for (i in 0..(tableSize * 2)) {
            let e = entries[i]
            if (e.hash >= 0) {
                result[idx] = (e.key, e.value)
                idx++
            }
        }
        // Include stash
        for (e in stash) {
            result[idx] = (e.key, e.value)
            idx++
        }
        result
    }

    @Frozen
    public func entryView(key: K): MapEntryView<K, V> {
        CuckooMapEntryViewV2<K, V>(this, key)
    }

    // Internal access for iterators
    @Frozen
    func getEntry(idx: Int64): CuckooEntry<K, V> {
        entries[idx]
    }

    @Frozen
    func getTotalCapacity(): Int64 {
        tableSize * 2
    }

    @Frozen
    func getStash(): ArrayList<CuckooEntry<K, V>> {
        stash
    }

    // Hash functions - inline, no virtual dispatch!
    @Frozen
    @OverflowWrapping
    private func computeHash(h: Int64): Int64 {
        // Ensure positive hash (use -1 as sentinel for empty)
        let mixed = h ^ (h >> 32)
        if (mixed < 0) {
            -mixed
        } else {
            if (mixed == 0) {
                1
            } else {
                mixed
            }
        }
    }

    @Frozen
    @OverflowWrapping
    private func hash0(h: Int64): Int64 {
        // Fibonacci hash with seed0
        let mixed = UInt64(h) * seed0
        Int64(mixed >> 32) & mask
    }

    @Frozen
    @OverflowWrapping
    private func hash1(h: Int64): Int64 {
        // Different hash with seed1
        let mixed = UInt64(h) * seed1
        Int64(mixed >> 33) & mask // different shift for independence
    }

    // Insert with cuckoo kicks
    // Returns true if successful, false if failed (homeless entry added to stash)
    @Frozen
    private func insertWithKicks(hash: Int64, key: K, value: V): Bool {
        var curHash = hash
        var curKey = key
        var curVal = value
        var useTable0 = true

        for (_ in 0..MAX_KICKS) {
            if (useTable0) {
                let idx = hash0(curHash)
                let existing = entries[idx]
                if (existing.hash < 0) {
                    // Empty slot - insert here
                    entries[idx] = CuckooEntry<K, V>(curHash, curKey, curVal)
                    return true
                }
                // Displace existing entry
                entries[idx] = CuckooEntry<K, V>(curHash, curKey, curVal)
                curHash = existing.hash
                curKey = existing.key
                curVal = existing.value
            } else {
                let idx = hash1(curHash) + tableSize
                let existing = entries[idx]
                if (existing.hash < 0) {
                    entries[idx] = CuckooEntry<K, V>(curHash, curKey, curVal)
                    return true
                }
                entries[idx] = CuckooEntry<K, V>(curHash, curKey, curVal)
                curHash = existing.hash
                curKey = existing.key
                curVal = existing.value
            }
            useTable0 = !useTable0
        }

        // Failed after MAX_KICKS - the new entry IS in the table, 
        // but curHash/curKey/curVal is now homeless. Add it to stash.
        if (stash.size < MAX_STASH_SIZE) {
            stash.add(CuckooEntry<K, V>(curHash, curKey, curVal))
            return true // success - homeless entry went to stash
        }

        // Stash is full, truly failed
        return false
    }

    // Rehash with new seeds
    @Frozen
    private func rehash(): Unit {
        let oldEntries = entries
        let oldCapacity = tableSize * 2
        let oldStash = stash

        // New random seeds
        let rng = Random()
        seed0 = rng.nextUInt64() | 1
        seed1 = rng.nextUInt64() | 1

        // Clear entries and stash
        entries = Array<CuckooEntry<K, V>>(oldCapacity, repeat: CuckooEntry<K, V>())
        stash = ArrayList<CuckooEntry<K, V>>()
        _size = 0

        // Reinsert all from tables
        for (i in 0..oldCapacity) {
            let e = oldEntries[i]
            if (e.hash >= 0) {
                add(e.key, e.value)
            }
        }
        // Reinsert from old stash
        for (e in oldStash) {
            add(e.key, e.value)
        }
    }

    // Grow tables
    @Frozen
    private func grow(): Unit {
        let oldEntries = entries
        let oldCapacity = tableSize * 2
        let oldStash = stash

        tableSize = tableSize * 2
        mask = tableSize - 1
        maxLoad = Int64(Float64(tableSize * 2) * MAX_LOAD_FACTOR)
        entries = Array<CuckooEntry<K, V>>(tableSize * 2, repeat: CuckooEntry<K, V>())
        stash = ArrayList<CuckooEntry<K, V>>()

        // New seeds for new size
        let rng = Random()
        seed0 = rng.nextUInt64() | 1
        seed1 = rng.nextUInt64() | 1
        _size = 0

        // Reinsert all from tables
        for (i in 0..oldCapacity) {
            let e = oldEntries[i]
            if (e.hash >= 0) {
                add(e.key, e.value)
            }
        }
        // Reinsert from old stash
        for (e in oldStash) {
            add(e.key, e.value)
        }
    }

    @Frozen
    private func ceilPow2(n: Int64): Int64 {
        var x = n - 1
        x = x | (x >> 1)
        x = x | (x >> 2)
        x = x | (x >> 4)
        x = x | (x >> 8)
        x = x | (x >> 16)
        x = x | (x >> 32)
        x + 1
    }

    @Frozen
    private func max(a: Int64, b: Int64): Int64 {
        if (a > b) {
            a
        } else {
            b
        }
    }
}

// Keys collection
class CuckooMapKeysV2<K, V> <: EquatableCollection<K> where K <: Hashable & Equatable<K> {
    private let srcMap: CuckooHashMapV2<K, V>

    @Frozen
    init(m: CuckooHashMapV2<K, V>) {
        srcMap = m
    }

    @Frozen
    public prop size: Int64 {
        get() {
            srcMap.size
        }
    }

    @Frozen
    public func isEmpty(): Bool {
        srcMap.isEmpty()
    }

    @Frozen
    public func contains(element: K): Bool {
        srcMap.contains(element)
    }

    @Frozen
    public func contains(all!: Collection<K>): Bool {
        srcMap.contains(all: all)
    }

    @Frozen
    public func iterator(): Iterator<K> {
        CuckooMapKeysIteratorV2<K, V>(srcMap)
    }

    @Frozen
    public func toArray(): Array<K> {
        let result = Array<K>(size, repeat: unsafe { zeroValue<K>() })
        var idx = 0
        for (i in 0..srcMap.getTotalCapacity()) {
            let e = srcMap.getEntry(i)
            if (e.hash >= 0) {
                result[idx] = e.key
                idx++
            }
        }
        // Include stash
        for (e in srcMap.getStash()) {
            result[idx] = e.key
            idx++
        }
        result
    }
}

// Values collection
class CuckooMapValuesV2<K, V> <: Collection<V> where K <: Hashable & Equatable<K> {
    private let srcMap: CuckooHashMapV2<K, V>

    @Frozen
    init(m: CuckooHashMapV2<K, V>) {
        srcMap = m
    }

    @Frozen
    public prop size: Int64 {
        get() {
            srcMap.size
        }
    }

    @Frozen
    public func isEmpty(): Bool {
        srcMap.isEmpty()
    }

    @Frozen
    public func iterator(): Iterator<V> {
        CuckooMapValuesIteratorV2<K, V>(srcMap)
    }

    @Frozen
    public func toArray(): Array<V> {
        let result = Array<V>(size, repeat: unsafe { zeroValue<V>() })
        var idx = 0
        for (i in 0..srcMap.getTotalCapacity()) {
            let e = srcMap.getEntry(i)
            if (e.hash >= 0) {
                result[idx] = e.value
                idx++
            }
        }
        // Include stash
        for (e in srcMap.getStash()) {
            result[idx] = e.value
            idx++
        }
        result
    }
}

// Main iterator
class CuckooMapIteratorV2<K, V> <: Iterator<(K, V)> where K <: Hashable & Equatable<K> {
    private let srcMap: CuckooHashMapV2<K, V>
    private var idx: Int64 = 0
    private let cap: Int64
    private var stashIdx: Int64 = 0
    private var inStash: Bool = false

    @Frozen
    init(m: CuckooHashMapV2<K, V>) {
        srcMap = m
        cap = m.getTotalCapacity()
        while (idx < cap && srcMap.getEntry(idx).hash < 0) {
            idx++
        }
        if (idx >= cap) {
            inStash = true
        }
    }

    @Frozen
    public func next(): ?(K, V) {
        if (inStash) {
            let stash = srcMap.getStash()
            if (stashIdx >= stash.size) {
                return None
            }
            let e = stash[stashIdx]
            stashIdx++
            return Some((e.key, e.value))
        }

        if (idx >= cap) {
            inStash = true
            return next()
        }
        let e = srcMap.getEntry(idx)
        idx++
        while (idx < cap && srcMap.getEntry(idx).hash < 0) {
            idx++
        }
        if (idx >= cap) {
            inStash = true
        }
        Some((e.key, e.value))
    }
}

// Keys iterator
class CuckooMapKeysIteratorV2<K, V> <: Iterator<K> where K <: Hashable & Equatable<K> {
    private let srcMap: CuckooHashMapV2<K, V>
    private var idx: Int64 = 0
    private let cap: Int64
    private var stashIdx: Int64 = 0
    private var inStash: Bool = false

    @Frozen
    init(m: CuckooHashMapV2<K, V>) {
        srcMap = m
        cap = m.getTotalCapacity()
        while (idx < cap && srcMap.getEntry(idx).hash < 0) {
            idx++
        }
        if (idx >= cap) {
            inStash = true
        }
    }

    @Frozen
    public func next(): ?K {
        if (inStash) {
            let stash = srcMap.getStash()
            if (stashIdx >= stash.size) {
                return None
            }
            let e = stash[stashIdx]
            stashIdx++
            return Some(e.key)
        }

        if (idx >= cap) {
            inStash = true
            return next()
        }
        let e = srcMap.getEntry(idx)
        idx++
        while (idx < cap && srcMap.getEntry(idx).hash < 0) {
            idx++
        }
        if (idx >= cap) {
            inStash = true
        }
        Some(e.key)
    }
}

// Values iterator
class CuckooMapValuesIteratorV2<K, V> <: Iterator<V> where K <: Hashable & Equatable<K> {
    private let srcMap: CuckooHashMapV2<K, V>
    private var idx: Int64 = 0
    private let cap: Int64
    private var stashIdx: Int64 = 0
    private var inStash: Bool = false

    @Frozen
    init(m: CuckooHashMapV2<K, V>) {
        srcMap = m
        cap = m.getTotalCapacity()
        while (idx < cap && srcMap.getEntry(idx).hash < 0) {
            idx++
        }
        if (idx >= cap) {
            inStash = true
        }
    }

    @Frozen
    public func next(): ?V {
        if (inStash) {
            let stash = srcMap.getStash()
            if (stashIdx >= stash.size) {
                return None
            }
            let e = stash[stashIdx]
            stashIdx++
            return Some(e.value)
        }

        if (idx >= cap) {
            inStash = true
            return next()
        }
        let e = srcMap.getEntry(idx)
        idx++
        while (idx < cap && srcMap.getEntry(idx).hash < 0) {
            idx++
        }
        if (idx >= cap) {
            inStash = true
        }
        Some(e.value)
    }
}

// Entry view
class CuckooMapEntryViewV2<K, V> <: MapEntryView<K, V> where K <: Hashable & Equatable<K> {
    private let srcMap: CuckooHashMapV2<K, V>
    private let _key: K

    @Frozen
    init(m: CuckooHashMapV2<K, V>, k: K) {
        srcMap = m
        _key = k
    }

    @Frozen
    public prop key: K {
        get() {
            _key
        }
    }

    @Frozen
    public mut prop value: ?V {
        get() {
            srcMap.get(_key)
        }
        set(v) {
            match (v) {
                case Some(val) => srcMap.add(_key, val)
                case None => srcMap.remove(_key)
            }
        }
    }
}
