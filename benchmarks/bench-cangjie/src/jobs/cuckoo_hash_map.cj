package jsonschemavalidatorbenchmarks.jobs

import std.collection.*
import std.random.*

// Cuckoo hash table implementation.
// Uses two arrays with two hash functions.
// Worst-case O(1) lookup and deletion, amortized O(1) insertion.
// Based on "Cuckoo Hashing" by Pugh and Rodler.

// Hash function interface for cuckoo hashing
interface CuckooHashFunction<K> {
    func hash(key: K): Int64
}

// Default hash function using universal hashing (Thorup's approach)
class DefaultCuckooHashFunction<K> <: CuckooHashFunction<K> where K <: Hashable {
    private let coeffA: Int64
    private let coeffB: Int64
    private let lgSize: Int64 // log2 of bucket count

    public init(a: Int64, b: Int64, lgSize: Int64) {
        this.coeffA = a
        this.coeffB = b
        this.lgSize = lgSize
    }

    public func hash(key: K): Int64 {
        let keyHash = key.hashCode()
        // Split hash into upper and lower 16 bits
        let upper = (keyHash >> 16) & 0xFFFF
        let lower = keyHash & 0xFFFF
        // Universal hash: ((upper * A + lower * B) >>> (32 - lgSize))
        let product = (upper * coeffA + lower * coeffB) & 0xFFFFFFFF
        (product >> (32 - lgSize)) & ((1 << lgSize) - 1)
    }
}

// Universal hash function generator
class CuckooHashFunctionGenerator<K> where K <: Hashable {
    private var rng: Random

    public init() {
        this.rng = Random()
    }

    public init(seed: UInt64) {
        this.rng = Random(seed)
    }

    public func generate(numBuckets: Int64): CuckooHashFunction<K> {
        // Compute log2(numBuckets)
        var lgBuckets: Int64 = -1
        var n = numBuckets
        while (n > 0) {
            lgBuckets++
            n = n >> 1
        }

        let a = Int64(rng.nextUInt32())
        let b = Int64(rng.nextUInt32())
        DefaultCuckooHashFunction<K>(a, b, lgBuckets)
    }
}

// Cuckoo Hash Map implementation
public class CuckooHashMap<K, V> <: Map<K, V> where K <: Hashable & Equatable<K> {
    // Constants
    private static let START_SIZE: Int64 = 16
    private static let MAX_LOAD_FACTOR: Float64 = 0.40

    // Two hash tables (arrays of optional key-value pairs)
    private var table0: Array<Option<(K, V)>>
    private var table1: Array<Option<(K, V)>>

    // Two hash functions
    private var hashFn0: CuckooHashFunction<K>
    private var hashFn1: CuckooHashFunction<K>

    // Hash function generator
    private let hashGenerator: CuckooHashFunctionGenerator<K>

    // Current table size (both tables have same size)
    private var tableSize: Int64

    // Number of stored elements
    private var _size: Int64 = 0

    public init() {
        this(START_SIZE)
    }

    public init(initialCapacity: Int64) {
        let cap = ceilPow2(maxOf(START_SIZE, initialCapacity))
        this.tableSize = cap
        this.table0 = Array<Option<(K, V)>>(cap, repeat: None)
        this.table1 = Array<Option<(K, V)>>(cap, repeat: None)
        this.hashGenerator = CuckooHashFunctionGenerator<K>()
        this.hashFn0 = hashGenerator.generate(cap)
        this.hashFn1 = hashGenerator.generate(cap)
    }

    // Map interface
    public prop size: Int64 {
        get() {
            _size
        }
    }

    public func isEmpty(): Bool {
        _size == 0
    }

    public func get(key: K): ?V {
        // Check table 0
        let h0 = hashFn0.hash(key)
        match (table0[h0]) {
            case Some((k, v)) =>
                if (k == key) {
                    return Some(v)
                }
            case None => ()
        }

        // Check table 1
        let h1 = hashFn1.hash(key)
        match (table1[h1]) {
            case Some((k, v)) =>
                if (k == key) {
                    return Some(v)
                }
            case None => ()
        }

        None
    }

    public operator func [](key: K): V {
        match (get(key)) {
            case Some(v) => v
            case None => throw Exception("Key not found")
        }
    }

    public operator func [](key: K, value!: V): Unit {
        add(key, value)
    }

    public func contains(key: K): Bool {
        get(key).isSome()
    }

    public func contains(all!: Collection<K>): Bool {
        for (k in all) {
            if (!contains(k)) {
                return false
            }
        }
        true
    }

    public func add(key: K, value: V): ?V {
        // Check if key exists and update in place
        let h0 = hashFn0.hash(key)
        match (table0[h0]) {
            case Some((k, oldV)) =>
                if (k == key) {
                    table0[h0] = Some((key, value))
                    return Some(oldV)
                }
            case None => ()
        }

        let h1 = hashFn1.hash(key)
        match (table1[h1]) {
            case Some((k, oldV)) =>
                if (k == key) {
                    table1[h1] = Some((key, value))
                    return Some(oldV)
                }
            case None => ()
        }

        // Check if resize needed (load factor > 40%)
        let totalCapacity = tableSize * 2
        if (_size >= Int64(Float64(totalCapacity) * MAX_LOAD_FACTOR)) {
            grow()
        }

        // Insert with cuckoo displacement
        var toInsert: (K, V) = (key, value)
        while (true) {
            let displaced = tryInsert(toInsert)
            match (displaced) {
                case None =>
                    _size++
                    return None
                case Some(entry) =>
                    // Insertion failed, need to rehash
                    toInsert = entry
                    rehash()
            }
        }
        // Unreachable
        return None
    }

    public func add(all!: Collection<(K, V)>): Unit {
        for ((k, v) in all) {
            add(k, v)
        }
    }

    public func addIfAbsent(key: K, value: V): ?V {
        let existing = get(key)
        if (existing.isSome()) {
            return existing
        }
        add(key, value)
        None
    }

    public func remove(key: K): Option<V> {
        // Check table 0
        let h0 = hashFn0.hash(key)
        match (table0[h0]) {
            case Some((k, v)) =>
                if (k == key) {
                    table0[h0] = None
                    _size--
                    return Some(v)
                }
            case None => ()
        }

        // Check table 1
        let h1 = hashFn1.hash(key)
        match (table1[h1]) {
            case Some((k, v)) =>
                if (k == key) {
                    table1[h1] = None
                    _size--
                    return Some(v)
                }
            case None => ()
        }

        None
    }

    public func remove(all!: Collection<K>): Unit {
        for (k in all) {
            remove(k)
        }
    }

    public func removeIf(predicate: (K, V) -> Bool): Unit {
        let toRemove = ArrayList<K>()
        for (i in 0..tableSize) {
            match (table0[i]) {
                case Some((k, v)) =>
                    if (predicate(k, v)) {
                        toRemove.add(k)
                    }
                case None => ()
            }
            match (table1[i]) {
                case Some((k, v)) =>
                    if (predicate(k, v)) {
                        toRemove.add(k)
                    }
                case None => ()
            }
        }
        for (k in toRemove) {
            remove(k)
        }
    }

    public func replace(key: K, value: V): ?V {
        // Check table 0
        let h0 = hashFn0.hash(key)
        match (table0[h0]) {
            case Some((k, oldV)) =>
                if (k == key) {
                    table0[h0] = Some((key, value))
                    return Some(oldV)
                }
            case None => ()
        }

        // Check table 1
        let h1 = hashFn1.hash(key)
        match (table1[h1]) {
            case Some((k, oldV)) =>
                if (k == key) {
                    table1[h1] = Some((key, value))
                    return Some(oldV)
                }
            case None => ()
        }

        None
    }

    public func clear(): Unit {
        table0 = Array<Option<(K, V)>>(tableSize, repeat: None)
        table1 = Array<Option<(K, V)>>(tableSize, repeat: None)
        _size = 0
        regenerateHashFunctions()
    }

    public func keys(): EquatableCollection<K> {
        let result = ArrayList<K>()
        for (i in 0..tableSize) {
            match (table0[i]) {
                case Some((k, _)) => result.add(k)
                case None => ()
            }
            match (table1[i]) {
                case Some((k, _)) => result.add(k)
                case None => ()
            }
        }
        CuckooMapKeys<K>(result)
    }

    public func values(): Collection<V> {
        let result = ArrayList<V>()
        for (i in 0..tableSize) {
            match (table0[i]) {
                case Some((_, v)) => result.add(v)
                case None => ()
            }
            match (table1[i]) {
                case Some((_, v)) => result.add(v)
                case None => ()
            }
        }
        result
    }

    public func toArray(): Array<(K, V)> {
        let result = ArrayList<(K, V)>()
        for (i in 0..tableSize) {
            match (table0[i]) {
                case Some(entry) => result.add(entry)
                case None => ()
            }
            match (table1[i]) {
                case Some(entry) => result.add(entry)
                case None => ()
            }
        }
        result.toArray()
    }

    public func iterator(): Iterator<(K, V)> {
        CuckooMapIterator<K, V>(this)
    }

    public func entryView(key: K): MapEntryView<K, V> {
        CuckooMapEntryView<K, V>(this, key)
    }

    // Internal access for iterator
    public func getTableSize(): Int64 {
        tableSize
    }
    public func getTable0Entry(idx: Int64): Option<(K, V)> {
        table0[idx]
    }
    public func getTable1Entry(idx: Int64): Option<(K, V)> {
        table1[idx]
    }

    // Try to insert an entry, returns None on success or displaced entry on failure
    private func tryInsert(entry: (K, V)): Option<(K, V)> {
        var current = entry
        let maxTries = _size + 1

        for (numTries in 0..maxTries) {
            let tableIdx = numTries % 2
            let (curKey, curVal) = current

            if (tableIdx == 0) {
                let h = hashFn0.hash(curKey)
                match (table0[h]) {
                    case None =>
                        table0[h] = Some(current)
                        return None
                    case Some(existing) =>
                        table0[h] = Some(current)
                        current = existing
                }
            } else {
                let h = hashFn1.hash(curKey)
                match (table1[h]) {
                    case None =>
                        table1[h] = Some(current)
                        return None
                    case Some(existing) =>
                        table1[h] = Some(current)
                        current = existing
                }
            }
        }

        // Failed to insert after maxTries
        Some(current)
    }

    // Regenerate hash functions
    private func regenerateHashFunctions(): Unit {
        hashFn0 = hashGenerator.generate(tableSize)
        hashFn1 = hashGenerator.generate(tableSize)
    }

    // Rehash all entries with new hash functions
    private func rehash(): Unit {
        // Collect all entries
        let entries = toArray()

        // Keep trying until successful
        var success = false
        while (!success) {
            // Clear tables
            for (i in 0..tableSize) {
                table0[i] = None
                table1[i] = None
            }

            // Generate new hash functions
            regenerateHashFunctions()

            // Try to reinsert all entries
            success = true
            for (entry in entries) {
                if (tryInsert(entry).isSome()) {
                    // Failed, need new hash functions
                    success = false
                    break
                }
            }
        }
    }

    // Grow the tables
    private func grow(): Unit {
        // Save old entries
        let entries = toArray()

        // Double table size
        let newSize = tableSize * 2
        tableSize = newSize
        table0 = Array<Option<(K, V)>>(newSize, repeat: None)
        table1 = Array<Option<(K, V)>>(newSize, repeat: None)
        _size = 0

        // Regenerate hash functions for new size
        regenerateHashFunctions()

        // Reinsert all entries (this may trigger rehash)
        for (entry in entries) {
            let (k, v) = entry
            add(k, v)
        }
    }
}

// Keys collection wrapper
class CuckooMapKeys<K> <: EquatableCollection<K> where K <: Hashable & Equatable<K> {
    private let data: ArrayList<K>

    public init(data: ArrayList<K>) {
        this.data = data
    }

    public prop size: Int64 {
        get() {
            data.size
        }
    }

    public func isEmpty(): Bool {
        data.isEmpty()
    }

    public func toArray(): Array<K> {
        data.toArray()
    }

    public func iterator(): Iterator<K> {
        data.iterator()
    }

    public func contains(element: K): Bool {
        for (k in data) {
            if (k == element) {
                return true
            }
        }
        false
    }

    public func contains(all!: Collection<K>): Bool {
        for (k in all) {
            if (!contains(k)) {
                return false
            }
        }
        true
    }
}

// Iterator for CuckooHashMap
class CuckooMapIterator<K, V> <: Iterator<(K, V)> where K <: Hashable & Equatable<K> {
    private let sourceMap: CuckooHashMap<K, V>
    private let tableSize: Int64
    private var tableIdx: Int64 = 0 // 0 or 1
    private var slotIdx: Int64 = 0
    private var nextEntry: Option<(K, V)> = None

    public init(map: CuckooHashMap<K, V>) {
        this.sourceMap = map
        this.tableSize = map.getTableSize()
        advance()
    }

    private func advance(): Unit {
        nextEntry = None

        while (tableIdx < 2) {
            while (slotIdx < tableSize) {
                let entry = if (tableIdx == 0) {
                    sourceMap.getTable0Entry(slotIdx)
                } else {
                    sourceMap.getTable1Entry(slotIdx)
                }
                slotIdx++

                if (entry.isSome()) {
                    nextEntry = entry
                    return
                }
            }
            // Move to next table
            tableIdx++
            slotIdx = 0
        }
    }

    public func next(): Option<(K, V)> {
        let result = nextEntry
        if (result.isSome()) {
            advance()
        }
        result
    }
}

// MapEntryView for CuckooHashMap
class CuckooMapEntryView<K, V> <: MapEntryView<K, V> where K <: Hashable & Equatable<K> {
    private let sourceMap: CuckooHashMap<K, V>
    private let _key: K

    public init(map: CuckooHashMap<K, V>, key: K) {
        this.sourceMap = map
        this._key = key
    }

    public prop key: K {
        get() {
            _key
        }
    }

    public mut prop value: ?V {
        get() {
            sourceMap.get(_key)
        }
        set(v) {
            match (v) {
                case Some(val) => sourceMap.add(_key, val)
                case None => sourceMap.remove(_key)
            }
        }
    }
}
