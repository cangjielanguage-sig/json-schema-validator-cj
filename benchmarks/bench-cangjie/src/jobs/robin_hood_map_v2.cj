package jsonschemavalidatorbenchmarks.jobs

import std.collection.*

// Entry struct - все данные в одном месте для cache locality
struct RHEntry<K, V> {
    var hash: Int64 // -1 = empty slot
    var distance: Int64 // probe distance from ideal position
    var key: K
    var value: V

    @Frozen
    init() {
        hash = -1
        distance = 0
        key = unsafe { zeroValue<K>() }
        value = unsafe { zeroValue<V>() }
    }

    @Frozen
    init(h: Int64, d: Int64, k: K, v: V) {
        hash = h
        distance = d
        key = k
        value = v
    }
}

// Optimized Robin Hood HashMap with single entry array
public class RobinHoodMapV2<K, V> <: Map<K, V> where K <: Hashable & Equatable<K> {
    private static let DEFAULT_CAPACITY: Int64 = 16
    private static let LOAD_FACTOR: Float64 = 0.6 // Lower for open addressing
    private static let GOLDEN_RATIO: UInt64 = 0x9E3779B97F4A7C15

    private var entries: Array<RHEntry<K, V>>
    private var _capacity: Int64
    private var _size: Int64 = 0
    private var maxLoad: Int64
    private var mask: Int64

    @Frozen
    public init() {
        _capacity = DEFAULT_CAPACITY
        mask = _capacity - 1
        maxLoad = Int64(Float64(_capacity) * LOAD_FACTOR)
        entries = Array<RHEntry<K, V>>(_capacity, repeat: RHEntry<K, V>())
    }

    @Frozen
    public init(initialCapacity: Int64) {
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
        _capacity = x + 1
        mask = _capacity - 1
        maxLoad = Int64(Float64(_capacity) * LOAD_FACTOR)
        entries = Array<RHEntry<K, V>>(_capacity, repeat: RHEntry<K, V>())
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

    @Frozen
    public func get(key: K): ?V {
        let h = fibHash(key.hashCode())
        var idx = h & mask
        var d: Int64 = 0

        while (true) {
            let entry = entries[idx]

            // Empty slot - key not found
            if (entry.hash < 0) {
                return None
            }

            // Early termination: if current slot's distance < our probe distance,
            // the key would have been placed here by Robin Hood invariant
            if (entry.distance < d) {
                return None
            }

            // Check hash first (cheap), then key (expensive)
            if (entry.hash == h && entry.key == key) {
                return entry.value
            }

            idx = (idx + 1) & mask
            d++
        }
        return None // Unreachable
    }

    @Frozen
    public func contains(key: K): Bool {
        let h = fibHash(key.hashCode())
        var idx = h & mask
        var d: Int64 = 0

        while (true) {
            let entry = entries[idx]

            if (entry.hash < 0 || entry.distance < d) {
                return false
            }

            if (entry.hash == h && entry.key == key) {
                return true
            }

            idx = (idx + 1) & mask
            d++
        }
        return false // Unreachable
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
    @OverflowWrapping
    public func add(key: K, value: V): ?V {
        if (_size >= maxLoad) {
            resize(_capacity << 1)
        }

        let h = fibHash(key.hashCode())
        var idx = h & mask
        var d: Int64 = 0

        var curHash = h
        var curKey = key
        var curVal = value
        var curDist = d

        while (true) {
            let entry = entries[idx]

            // Empty slot - insert here
            if (entry.hash < 0) {
                entries[idx] = RHEntry<K, V>(curHash, curDist, curKey, curVal)
                _size++
                return None
            }

            // Key exists - update value
            if (entry.hash == curHash && entry.key == curKey) {
                let oldVal = entry.value
                entries[idx] = RHEntry<K, V>(entry.hash, entry.distance, entry.key, curVal)
                return oldVal
            }

            // Robin Hood: steal from the rich (lower distance) give to the poor (higher distance)
            if (entry.distance < curDist) {
                // Swap current with slot
                let tmpHash = entry.hash
                let tmpKey = entry.key
                let tmpVal = entry.value
                let tmpDist = entry.distance

                entries[idx] = RHEntry<K, V>(curHash, curDist, curKey, curVal)

                curHash = tmpHash
                curKey = tmpKey
                curVal = tmpVal
                curDist = tmpDist
            }

            idx = (idx + 1) & mask
            curDist++
        }
        return None // Unreachable
    }

    @Frozen
    public func add(all!: Collection<(K, V)>): Unit {
        for ((k, v) in all) {
            add(k, v)
        }
    }

    @Frozen
    @OverflowWrapping
    public func remove(key: K): ?V {
        let h = fibHash(key.hashCode())
        var idx = h & mask
        var d: Int64 = 0

        // Find the key
        while (true) {
            let entry = entries[idx]

            if (entry.hash < 0 || entry.distance < d) {
                return None
            }

            if (entry.hash == h && entry.key == key) {
                let oldVal = entry.value
                backwardShiftDelete(idx)
                return oldVal
            }

            idx = (idx + 1) & mask
            d++
        }
        return None // Unreachable
    }

    @Frozen
    public func remove(all!: Collection<K>): Unit {
        for (k in all) {
            remove(k)
        }
    }

    @Frozen
    public func removeIf(predicate: (K, V) -> Bool): Unit {
        var i: Int64 = 0
        while (i < _capacity) {
            let entry = entries[i]
            if (entry.hash >= 0 && predicate(entry.key, entry.value)) {
                backwardShiftDelete(i)
            // Don't increment i - new element shifted into this position
            } else {
                i++
            }
        }
    }

    @Frozen
    public func clear(): Unit {
        for (i in 0.._capacity) {
            entries[i] = RHEntry<K, V>()
        }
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
        RobinHoodMapKeysV2<K, V>(this)
    }

    @Frozen
    public func values(): Collection<V> {
        RobinHoodMapValuesV2<K, V>(this)
    }

    @Frozen
    public func iterator(): Iterator<(K, V)> {
        RobinHoodMapIteratorV2<K, V>(this)
    }

    @Frozen
    public func toArray(): Array<(K, V)> {
        let result = Array<(K, V)>(_size, repeat: unsafe { (zeroValue<K>(), zeroValue<V>()) })
        var idx = 0
        for (i in 0.._capacity) {
            if (entries[i].hash >= 0) {
                result[idx] = (entries[i].key, entries[i].value)
                idx++
            }
        }
        result
    }

    @Frozen
    public func entryView(key: K): MapEntryView<K, V> {
        RobinHoodMapEntryViewV2<K, V>(this, key)
    }

    // Internal: get entry at index (for iterator)
    @Frozen
    func getEntry(idx: Int64): RHEntry<K, V> {
        entries[idx]
    }

    @Frozen
    func getCapacity(): Int64 {
        _capacity
    }

    // Fibonacci hash - better distribution
    @Frozen
    @OverflowWrapping
    private func fibHash(h: Int64): Int64 {
        let mixed = UInt64(h) * GOLDEN_RATIO
        // Take upper bits which have better distribution
        Int64(mixed >> 32) & 0x7FFFFFFFFFFFFFFF // Ensure positive
    }

    // Backward shift deletion - maintains Robin Hood invariant
    @Frozen
    private func backwardShiftDelete(startIdx: Int64): Unit {
        var cur = startIdx

        while (true) {
            let next = (cur + 1) & mask
            let entry = entries[next]

            // Stop if next slot is empty or at its ideal position
            if (entry.hash < 0 || entry.distance == 0) {
                entries[cur] = RHEntry<K, V>()
                _size--
                return
            }

            // Shift entry back and decrement its distance
            entries[cur] = RHEntry<K, V>(entry.hash, entry.distance - 1, entry.key, entry.value)
            cur = next
        }
    }

    @Frozen
    @OverflowWrapping
    private func resize(newCapacity: Int64): Unit {
        let oldEntries = entries
        let oldCapacity = _capacity

        _capacity = newCapacity
        mask = _capacity - 1
        maxLoad = Int64(Float64(_capacity) * LOAD_FACTOR)
        entries = Array<RHEntry<K, V>>(_capacity, repeat: RHEntry<K, V>())
        _size = 0

        // Reinsert all entries
        for (i in 0..oldCapacity) {
            let entry = oldEntries[i]
            if (entry.hash >= 0) {
                insertDuringResize(entry.hash, entry.key, entry.value)
            }
        }
    }

    // Simplified insert during resize - no Robin Hood swaps needed for fresh table
    @Frozen
    private func insertDuringResize(h: Int64, key: K, value: V): Unit {
        var idx = h & mask
        var d: Int64 = 0

        while (entries[idx].hash >= 0) {
            idx = (idx + 1) & mask
            d++
        }

        entries[idx] = RHEntry<K, V>(h, d, key, value)
        _size++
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
class RobinHoodMapKeysV2<K, V> <: EquatableCollection<K> where K <: Hashable & Equatable<K> {
    private let map: RobinHoodMapV2<K, V>

    @Frozen
    init(m: RobinHoodMapV2<K, V>) {
        map = m
    }

    @Frozen
    public prop size: Int64 {
        get() {
            map.size
        }
    }

    @Frozen
    public func isEmpty(): Bool {
        map.isEmpty()
    }

    @Frozen
    public func contains(element: K): Bool {
        map.contains(element)
    }

    @Frozen
    public func contains(all!: Collection<K>): Bool {
        map.contains(all: all)
    }

    @Frozen
    public func iterator(): Iterator<K> {
        RobinHoodMapKeysIteratorV2<K, V>(map)
    }

    @Frozen
    public func toArray(): Array<K> {
        let result = Array<K>(size, repeat: unsafe { zeroValue<K>() })
        var idx = 0
        for (i in 0..map.getCapacity()) {
            let entry = map.getEntry(i)
            if (entry.hash >= 0) {
                result[idx] = entry.key
                idx++
            }
        }
        result
    }
}

// Values collection
class RobinHoodMapValuesV2<K, V> <: Collection<V> where K <: Hashable & Equatable<K> {
    private let map: RobinHoodMapV2<K, V>

    @Frozen
    init(m: RobinHoodMapV2<K, V>) {
        map = m
    }

    @Frozen
    public prop size: Int64 {
        get() {
            map.size
        }
    }

    @Frozen
    public func isEmpty(): Bool {
        map.isEmpty()
    }

    @Frozen
    public func iterator(): Iterator<V> {
        RobinHoodMapValuesIteratorV2<K, V>(map)
    }

    @Frozen
    public func toArray(): Array<V> {
        let result = Array<V>(size, repeat: unsafe { zeroValue<V>() })
        var idx = 0
        for (i in 0..map.getCapacity()) {
            let entry = map.getEntry(i)
            if (entry.hash >= 0) {
                result[idx] = entry.value
                idx++
            }
        }
        result
    }
}

// Iterator - simple sequential scan
class RobinHoodMapIteratorV2<K, V> <: Iterator<(K, V)> where K <: Hashable & Equatable<K> {
    private let srcMap: RobinHoodMapV2<K, V>
    private var idx: Int64 = 0
    private let cap: Int64

    @Frozen
    init(m: RobinHoodMapV2<K, V>) {
        srcMap = m
        cap = m.getCapacity()
        // Advance to first valid entry
        while (idx < cap && srcMap.getEntry(idx).hash < 0) {
            idx++
        }
    }

    @Frozen
    public func next(): ?(K, V) {
        if (idx >= cap) {
            return None
        }
        let entry = srcMap.getEntry(idx)
        idx++
        // Advance to next valid entry
        while (idx < cap && srcMap.getEntry(idx).hash < 0) {
            idx++
        }
        Some((entry.key, entry.value))
    }
}

// Entry view
class RobinHoodMapEntryViewV2<K, V> <: MapEntryView<K, V> where K <: Hashable & Equatable<K> {
    private let map: RobinHoodMapV2<K, V>
    private let _key: K

    @Frozen
    init(m: RobinHoodMapV2<K, V>, k: K) {
        map = m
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
            map.get(_key)
        }
        set(v) {
            match (v) {
                case Some(val) => map.add(_key, val)
                case None => map.remove(_key)
            }
        }
    }
}

// Keys iterator
class RobinHoodMapKeysIteratorV2<K, V> <: Iterator<K> where K <: Hashable & Equatable<K> {
    private let srcMap: RobinHoodMapV2<K, V>
    private var idx: Int64 = 0
    private let cap: Int64

    @Frozen
    init(m: RobinHoodMapV2<K, V>) {
        srcMap = m
        cap = m.getCapacity()
        while (idx < cap && srcMap.getEntry(idx).hash < 0) {
            idx++
        }
    }

    @Frozen
    public func next(): ?K {
        if (idx >= cap) {
            return None
        }
        let entry = srcMap.getEntry(idx)
        idx++
        while (idx < cap && srcMap.getEntry(idx).hash < 0) {
            idx++
        }
        Some(entry.key)
    }
}

// Values iterator
class RobinHoodMapValuesIteratorV2<K, V> <: Iterator<V> where K <: Hashable & Equatable<K> {
    private let srcMap: RobinHoodMapV2<K, V>
    private var idx: Int64 = 0
    private let cap: Int64

    @Frozen
    init(m: RobinHoodMapV2<K, V>) {
        srcMap = m
        cap = m.getCapacity()
        while (idx < cap && srcMap.getEntry(idx).hash < 0) {
            idx++
        }
    }

    @Frozen
    public func next(): ?V {
        if (idx >= cap) {
            return None
        }
        let entry = srcMap.getEntry(idx)
        idx++
        while (idx < cap && srcMap.getEntry(idx).hash < 0) {
            idx++
        }
        Some(entry.value)
    }
}
