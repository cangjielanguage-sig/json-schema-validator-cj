package jsonschemavalidatorbenchmarks.jobs

import std.collection.*
import std.random.*

// Utility functions (static)
func ceilPow2(n: Int64): Int64 {
    var x = n - 1
    x = x | (x >> 1)
    x = x | (x >> 2)
    x = x | (x >> 4)
    x = x | (x >> 8)
    x = x | (x >> 16)
    x = x | (x >> 32)
    x + 1
}

func maxOf(a: Int64, b: Int64): Int64 {
    if (a > b) {
        a
    } else {
        b
    }
}

func calcMaxLoad(capacity: Int64, loadFactor: Float64): Int64 {
    Int64(Float64(capacity) * loadFactor)
}

// RandomCycle for iteration order scrambling
class RandomCycle {
    public let start: Int64
    public let cycleStep: Int64

    public init(capacity: Int64, seed: UInt64) {
        let rng = Random(seed)
        this.start = Int64(rng.nextUInt64(UInt64(capacity)))
        // step must be odd (coprime with power-of-2 capacity) and > 0
        this.cycleStep = Int64(rng.nextUInt64(UInt64(capacity))) | 1
    }
}

// Robin Hood hashing map (null keys NOT allowed).
// Backward-shift deletion, linear probing.
public class RobinHoodMap<K, V> <: Map<K, V> where K <: Hashable & Equatable<K> {
    // Defaults
    private static let DEFAULT_INITIAL_CAPACITY: Int64 = 16
    private static let DEFAULT_LOAD_FACTOR: Float64 = 0.75

    // Storage
    private var keysArr: Array<Option<K>>
    private var valsArr: Array<Option<V>>
    private var distArr: Array<Int64> // probe distance (0-based)

    private var _capacity: Int64
    private var _size: Int64 = 0
    private var maxLoad: Int64
    private var loadFactor: Float64
    public var iterationSeed: UInt64

    public init() {
        this(DEFAULT_INITIAL_CAPACITY, DEFAULT_LOAD_FACTOR)
    }

    public init(initialCapacity: Int64) {
        this(initialCapacity, DEFAULT_LOAD_FACTOR)
    }

    public init(initialCapacity: Int64, loadFactor: Float64) {
        this.loadFactor = loadFactor
        this.iterationSeed = Random().nextUInt64()
        let targetCap = ceilPow2(maxOf(DEFAULT_INITIAL_CAPACITY, initialCapacity))
        this.keysArr = Array<Option<K>>(targetCap, repeat: None)
        this.valsArr = Array<Option<V>>(targetCap, repeat: None)
        this.distArr = Array<Int64>(targetCap, repeat: 0)
        this._capacity = targetCap
        this.maxLoad = calcMaxLoad(targetCap, loadFactor)
    }

    // Access internal state for iterator
    public func getCapacity(): Int64 {
        _capacity
    }
    public func getKey(idx: Int64): Option<K> {
        keysArr[idx]
    }
    public func getValue(idx: Int64): Option<V> {
        valsArr[idx]
    }

    // Map interface implementation
    public prop size: Int64 {
        get() {
            _size
        }
    }

    public func isEmpty(): Bool {
        _size == 0
    }

    public func toArray(): Array<(K, V)> {
        let result = ArrayList<(K, V)>()
        for (i in 0.._capacity) {
            match (keysArr[i]) {
                case Some(k) =>
                    let v = valsArr[i].getOrThrow()
                    result.add((k, v))
                case None => ()
            }
        }
        result.toArray()
    }

    public func iterator(): Iterator<(K, V)> {
        RobinHoodMapIterator<K, V>(this)
    }

    public func get(key: K): ?V {
        let idx = findIndex(key)
        if (idx < 0) {
            return None
        }
        valsArr[idx]
    }

    public operator func [](key: K): V {
        let idx = findIndex(key)
        if (idx < 0) {
            throw Exception("Key not found")
        }
        valsArr[idx].getOrThrow()
    }

    public operator func [](key: K, value!: V): Unit {
        add(key, value)
    }

    public func contains(key: K): Bool {
        findIndex(key) >= 0
    }

    public func contains(all!: Collection<K>): Bool {
        for (k in all) {
            if (!contains(k)) {
                return false
            }
        }
        true
    }

    public func keys(): EquatableCollection<K> {
        let result = ArrayList<K>()
        for (i in 0.._capacity) {
            match (keysArr[i]) {
                case Some(k) => result.add(k)
                case None => ()
            }
        }
        RobinHoodMapKeys<K>(result)
    }

    public func values(): Collection<V> {
        let result = ArrayList<V>()
        for (i in 0.._capacity) {
            match (valsArr[i]) {
                case Some(v) => result.add(v)
                case None => ()
            }
        }
        result
    }

    public func add(key: K, value: V): ?V {
        let h = hash(key)
        let mask = _capacity - 1
        var idx = h & mask

        var curDist: Int64 = 0
        var curKey = key
        var curVal = value

        while (true) {
            match (keysArr[idx]) {
                case None =>
                    setSlot(idx, curKey, curVal, curDist)
                    _size++
                    if (_size > maxLoad) {
                        resize(_capacity << 1)
                    }
                    return None
                case Some(k) =>
                    if (k == curKey) {
                        let old = valsArr[idx]
                        valsArr[idx] = Some(curVal)
                        return old
                    }
                    let slotDist = distArr[idx]
                    if (slotDist < curDist) {
                        // Robin Hood swap
                        let swapKey = k
                        let swapVal = valsArr[idx].getOrThrow()
                        let swapDist = slotDist

                        setSlot(idx, curKey, curVal, curDist)

                        curKey = swapKey
                        curVal = swapVal
                        curDist = swapDist
                    }
            }
            idx = (idx + 1) & mask
            curDist++
        }
        // Unreachable, but needed for type checking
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
        let idx = findIndex(key)
        if (idx < 0) {
            return None
        }
        // Extract value before deletion to avoid reference issues
        let oldVal = match (valsArr[idx]) {
            case Some(v) => v
            case None => return None
        }
        deleteAt(idx)
        Some(oldVal)
    }

    public func remove(all!: Collection<K>): Unit {
        for (k in all) {
            remove(k)
        }
    }

    public func removeIf(predicate: (K, V) -> Bool): Unit {
        let toRemove = ArrayList<K>()
        for (i in 0.._capacity) {
            match (keysArr[i]) {
                case Some(k) =>
                    let v = valsArr[i].getOrThrow()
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
        let idx = findIndex(key)
        if (idx < 0) {
            return None
        }
        let old = valsArr[idx]
        valsArr[idx] = Some(value)
        old
    }

    public func clear(): Unit {
        for (i in 0.._capacity) {
            keysArr[i] = None
            valsArr[i] = None
            distArr[i] = 0
        }
        _size = 0
    }

    public func entryView(k: K): MapEntryView<K, V> {
        RobinHoodMapEntryView<K, V>(this, k)
    }

    // Resize/rebuild helpers
    private func resize(newCapacity: Int64): Unit {
        let targetCap = ceilPow2(maxOf(DEFAULT_INITIAL_CAPACITY, newCapacity))
        let oldKeys = this.keysArr
        let oldVals = this.valsArr

        this._capacity = targetCap
        this.keysArr = Array<Option<K>>(targetCap, repeat: None)
        this.valsArr = Array<Option<V>>(targetCap, repeat: None)
        this.distArr = Array<Int64>(targetCap, repeat: 0)
        this._size = 0
        this.maxLoad = calcMaxLoad(targetCap, this.loadFactor)

        if (oldKeys.size == 0) {
            return
        }

        // Insert into a fresh table (empty, so no Robin Hood swaps needed)
        for (i in 0..oldKeys.size) {
            match (oldKeys[i]) {
                case None => continue
                case Some(key) =>
                    let val = oldVals[i].getOrThrow()
                    let h = hash(key)
                    let mask = _capacity - 1
                    var localIdx = h & mask
                    var d: Int64 = 0
                    while (keysArr[localIdx].isSome()) {
                        localIdx = (localIdx + 1) & mask
                        d++
                    }
                    setSlot(localIdx, key, val, d)
                    _size++
            }
        }
    }

    // Hash helpers
    private func hash(key: K): Int64 {
        var h = key.hashCode()
        // Spread bits to reduce collisions
        h = h ^ (h >> 16)
        h
    }

    // Internal helpers
    private func findIndex(key: K): Int64 {
        let h = hash(key)
        let mask = _capacity - 1
        var idx = h & mask
        var d: Int64 = 0
        while (true) {
            match (keysArr[idx]) {
                case None => return -1
                case Some(k) =>
                    if (k == key) {
                        return idx
                    }
                    let slotDist = distArr[idx]
                    if (slotDist < d) {
                        return -1 // early stop
                    }
            }
            idx = (idx + 1) & mask
            d++
        }
        // Unreachable
        return -1
    }

    private func deleteAt(idx: Int64): Unit {
        // Backward shift: pull following cluster left to fill the hole
        let mask = _capacity - 1
        var cur = idx
        while (true) {
            let next = (cur + 1) & mask
            match (keysArr[next]) {
                case None =>
                    clearSlot(cur)
                    _size--
                    return
                case Some(_) =>
                    let nd = distArr[next]
                    if (nd == 0) {
                        clearSlot(cur)
                        _size--
                        return
                    }
                    setSlot(cur, keysArr[next].getOrThrow(), valsArr[next].getOrThrow(), nd - 1)
                    cur = next
            }
        }
    }

    // Slot helpers
    private func setSlot(idx: Int64, key: K, value: V, distance: Int64): Unit {
        keysArr[idx] = Some(key)
        valsArr[idx] = Some(value)
        distArr[idx] = distance
    }

    private func clearSlot(idx: Int64): Unit {
        keysArr[idx] = None
        valsArr[idx] = None
        distArr[idx] = 0
    }
}

// EquatableCollection wrapper for keys
class RobinHoodMapKeys<K> <: EquatableCollection<K> where K <: Hashable & Equatable<K> {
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

// Entry iterator with randomized order
class RobinHoodMapIterator<K, V> <: Iterator<(K, V)> where K <: Hashable & Equatable<K> {
    private let sourceMap: RobinHoodMap<K, V>
    private let startPos: Int64
    private let stepSize: Int64
    private let maskVal: Int64
    private let capacityVal: Int64
    private var iterCount: Int64 = 0
    private var nextIdx: Int64 = -1

    public init(srcMap: RobinHoodMap<K, V>) {
        this.sourceMap = srcMap
        this.capacityVal = srcMap.getCapacity()
        this.maskVal = capacityVal - 1
        let cycle = RandomCycle(capacityVal, srcMap.iterationSeed)
        this.startPos = cycle.start
        this.stepSize = cycle.cycleStep
        advance()
    }

    private func advance(): Unit {
        nextIdx = -1
        while (iterCount < capacityVal) {
            let idx = (startPos + (iterCount * stepSize)) & maskVal
            iterCount++
            if (sourceMap.getKey(idx).isSome()) {
                nextIdx = idx
                return
            }
        }
    }

    public func next(): Option<(K, V)> {
        if (nextIdx < 0) {
            return None
        }
        let key = sourceMap.getKey(nextIdx).getOrThrow()
        let value = sourceMap.getValue(nextIdx).getOrThrow()
        advance()
        Some((key, value))
    }
}

// MapEntryView implementation
class RobinHoodMapEntryView<K, V> <: MapEntryView<K, V> where K <: Hashable & Equatable<K> {
    private let sourceMap: RobinHoodMap<K, V>
    private let _key: K

    public init(srcMap: RobinHoodMap<K, V>, key: K) {
        this.sourceMap = srcMap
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
