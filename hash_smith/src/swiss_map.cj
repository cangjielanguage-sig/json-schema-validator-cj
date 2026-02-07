package hash_smith

import std.collection.Map
import std.collection.MapEntryView
import std.collection.ArrayList
import std.collection.EquatableCollection
import std.core.Collection
import std.core.Iterator

/**
 * SwissTable variant in Cangjie: open-addressed hash map with control bytes,
 * quadratic probing over groups of 8 slots. Implements std.collection.Map.
 *
 * Control byte values: EMPTY=0x80, DELETED=0xFE, full slots store h2 in 0..127.
 */
public class SwissMap<K, V> <: Map<K, V> where K <: Hashable & Equatable<K> {

    private static const EMPTY: Int32 = 0x80
    private static const DELETED: Int32 = 0xFE
    private static const H2_MASK: Int = 0x7F
    private static const GROUP_SIZE: Int = 8
    private static const DEFAULT_LOAD_FACTOR: Float64 = 0.875

    private var capacity: Int
    private var _size: Int = 0
    private var tombstones: Int = 0
    private var maxLoad: Int
    private let loadFactor: Float64
    private var ctrl: Array<Int32>
    private var keysArray: Array<Option<K>>
    private var valsArray: Array<Option<V>>

    public init() {
        Utils.validateLoadFactor(DEFAULT_LOAD_FACTOR)
        loadFactor = DEFAULT_LOAD_FACTOR
        let nGroups = max(1, (16 + GROUP_SIZE - 1) / GROUP_SIZE)
        let numGroups = Utils.ceilPow2(nGroups)
        capacity = numGroups * GROUP_SIZE
        maxLoad = Utils.calcMaxLoad(capacity, loadFactor)
        ctrl = Array<Int32>(capacity, { _ => EMPTY })
        keysArray = Array<Option<K>>(capacity, { _ => Option<K>.None })
        valsArray = Array<Option<V>>(capacity, { _ => Option<V>.None })
        _size = 0
        tombstones = 0
    }

    public init(initialCapacity: Int) {
        Utils.validateLoadFactor(DEFAULT_LOAD_FACTOR)
        loadFactor = DEFAULT_LOAD_FACTOR
        let nGroups = max(1, (initialCapacity + GROUP_SIZE - 1) / GROUP_SIZE)
        let numGroups = Utils.ceilPow2(nGroups)
        capacity = numGroups * GROUP_SIZE
        maxLoad = Utils.calcMaxLoad(capacity, loadFactor)
        ctrl = Array<Int32>(capacity, { _ => EMPTY })
        keysArray = Array<Option<K>>(capacity, { _ => Option<K>.None })
        valsArray = Array<Option<V>>(capacity, { _ => Option<V>.None })
        _size = 0
        tombstones = 0
    }

    public init(initialCapacity: Int, loadFactor: Float64) {
        Utils.validateLoadFactor(loadFactor)
        this.loadFactor = loadFactor
        let nGroups = max(1, (initialCapacity + GROUP_SIZE - 1) / GROUP_SIZE)
        let numGroups = Utils.ceilPow2(nGroups)
        capacity = numGroups * GROUP_SIZE
        maxLoad = Utils.calcMaxLoad(capacity, loadFactor)
        ctrl = Array<Int32>(capacity, { _ => EMPTY })
        keysArray = Array<Option<K>>(capacity, { _ => Option<K>.None })
        valsArray = Array<Option<V>>(capacity, { _ => Option<V>.None })
        _size = 0
        tombstones = 0
    }

    private static func h1(hash: Int32): Int {
        let u = (Int64(hash) & 0xFFFFFFFF) >> 7
        (u as Int).getOrThrow()  // high bits for group index
    }

    private static func h2(hash: Int32): Int32 {
        hash & Int32(H2_MASK)
    }

    private func hash(key: K): Int32 {
        Hashing.smearedHash(key)
    }

    private func ctrlAt(idx: Int): Int32 {
        ctrl[idx]
    }

    private func setCtrlAt(idx: Int, value: Int32): Unit {
        ctrl[idx] = value
    }

    private func isDeleted(c: Int32): Bool {
        c == DELETED
    }

    private func isFull(c: Int32): Bool {
        c >= 0 && c <= Int32(H2_MASK)
    }

    private func findIndex(key: K): Int {
        if (_size == 0) {
            return -1
        }
        let h = hash(key)
        let h1Val = h1(h)
        let h2Val = h2(h)
        let mask = ctrl.size / GROUP_SIZE - 1
        var g = h1Val & mask
        var step = 0
        while (true) {
            let base = g * GROUP_SIZE
            var i = 0
            while (i < GROUP_SIZE) {
                let idx = base + i
                let c = ctrlAt(idx)
                if (c == h2Val) {
                    match (keysArray[idx]) {
                        case Option.Some(k) => if (k == key) { return idx }
                        case Option.None => ()
                    }
                } else if (c == EMPTY) {
                    return -1
                }
                i++
            }
            step++
            g = (g + step) & mask
        }
        -1
    }

    private func maybeRehash(): Unit {
        let overMaxLoad = (_size + tombstones) >= maxLoad
        let tooManyTombstones = tombstones > (_size / 2)
        if (!overMaxLoad && !tooManyTombstones) {
            return
        }
        let newCap = if (overMaxLoad) { max(capacity * 2, GROUP_SIZE) } else { capacity }
        rehash(newCap)
    }

    private func rehash(newCapacity: Int): Unit {
        let oldCtrl = ctrl
        let oldKeysArray = keysArray
        let oldValsArray = valsArray
        let oldCap = ctrl.size

        let desiredGroups = max(1, (max(newCapacity, GROUP_SIZE) + GROUP_SIZE - 1) / GROUP_SIZE)
        let numGroups = Utils.ceilPow2(desiredGroups)
        capacity = numGroups * GROUP_SIZE
        maxLoad = Utils.calcMaxLoad(capacity, loadFactor)
        ctrl = Array<Int32>(capacity, { _ => EMPTY })
        keysArray = Array<Option<K>>(capacity, { _ => Option<K>.None })
        valsArray = Array<Option<V>>(capacity, { _ => Option<V>.None })
        _size = 0
        tombstones = 0

        var i = 0
        while (i < oldCap) {
            let c = oldCtrl[i]
            if (isFull(c)) {
                match (oldKeysArray[i]) {
                    case Option.Some(k) => match (oldValsArray[i]) {
                        case Option.Some(v) => insertFresh(k, v)
                        case Option.None => ()
                    }
                    case Option.None => ()
                }
            }
            i++
        }
    }

    private func insertFresh(key: K, value: V): Unit {
        let h = hash(key)
        let h1Val = h1(h)
        let h2Val = h2(h)
        let mask = ctrl.size / GROUP_SIZE - 1
        var g = h1Val & mask
        var step = 0
        while (true) {
            let base = g * GROUP_SIZE
            var i = 0
            while (i < GROUP_SIZE) {
                let idx = base + i
                if (ctrlAt(idx) == EMPTY) {
                    keysArray[idx] = Option.Some(key)
                    valsArray[idx] = Option.Some(value)
                    setCtrlAt(idx, h2Val)
                    _size++
                    return
                }
                i++
            }
            step++
            g = (g + step) & mask
        }
    }

    private func insertAt(idx: Int, key: K, value: V, h2Val: Int32): Unit {
        if (isDeleted(ctrlAt(idx))) {
            tombstones--
        }
        keysArray[idx] = Option.Some(key)
        valsArray[idx] = Option.Some(value)
        setCtrlAt(idx, h2Val)
        _size++
    }

    private func putVal(key: K, value: V): Option<V> {
        let h = hash(key)
        let h1Val = h1(h)
        let h2Val = h2(h)
        let mask = ctrl.size / GROUP_SIZE - 1
        var g = h1Val & mask
        var step = 0
        var firstTombstone = -1
        while (true) {
            let base = g * GROUP_SIZE
            var i = 0
            while (i < GROUP_SIZE) {
                let idx = base + i
                let c = ctrlAt(idx)
                if (c == h2Val) {
                    match (keysArray[idx]) {
                        case Option.Some(k) => if (k == key) {
                            match (valsArray[idx]) {
                                case Option.Some(old) =>
                                    valsArray[idx] = Option.Some(value)
                                    return Option.Some(old)
                                case Option.None => ()
                            }
                        }
                        case Option.None => ()
                    }
                } else if (c == DELETED && firstTombstone < 0) {
                    firstTombstone = idx
                } else if (c == EMPTY) {
                    let target = if (firstTombstone >= 0) { firstTombstone } else { idx }
                    insertAt(target, key, value, h2Val)
                    return Option.None
                }
                i++
            }
            step++
            g = (g + step) & mask
        }
        Option.None
    }

    // --- Map interface ---

    public override func get(key: K): ?V {
        let idx = findIndex(key)
        if (idx < 0) {
            return Option.None
        }
        valsArray[idx]
    }

    public override operator func [](key: K): V {
        get(key).getOrThrow()
    }

    public override func add(key: K, value: V): Option<V> {
        maybeRehash()
        putVal(key, value)
    }

    public override func add(all!: Collection<(K, V)>): Unit {
        for ((k, v) in all) {
            add(k, v)
        }
    }

    public override func contains(key: K): Bool {
        findIndex(key) >= 0
    }

    public override func contains(all!: Collection<K>): Bool {
        for (k in all) {
            if (!contains(k)) { return false }
        }
        true
    }

    public override func isEmpty(): Bool {
        _size == 0
    }

    public override prop size: Int64 {
        get() { Int64(_size) }
    }

    public override operator func [](key: K, value!: V): Unit {
        add(key, value)
    }

    public override func entryView(k: K): MapEntryView<K, V> {
        throw Exception("SwissMap.entryView not implemented")
    }

    public override func clear(): Unit {
        var i = 0
        while (i < capacity) {
            ctrl[i] = EMPTY
            keysArray[i] = Option<K>.None
            valsArray[i] = Option<V>.None
            i++
        }
        _size = 0
        tombstones = 0
        maxLoad = Utils.calcMaxLoad(capacity, loadFactor)
    }

    public override func remove(key: K): Option<V> {
        let idx = findIndex(key)
        if (idx < 0) {
            return Option.None
        }
        let old = valsArray[idx]
        setCtrlAt(idx, DELETED)
        keysArray[idx] = Option<K>.None
        valsArray[idx] = Option<V>.None
        _size--
        tombstones++
        maybeRehash()
        old
    }

    public override func remove(all!: Collection<K>): Unit {
        for (k in all) {
            remove(k)
        }
    }

    public override func removeIf(predicate: (K, V) -> Bool): Unit {
        var toRemove = ArrayList<K>()
        for ((k, v) in this) {
            if (predicate(k, v)) {
                toRemove.add(k)
            }
        }
        for (k in toRemove) {
            remove(k)
        }
    }

    public override func iterator(): Iterator<(K, V)> {
        SwissMapIterator(this)
    }

    public override func keys(): EquatableCollection<K> {
        SwissMapKeys(this)
    }

    public override func values(): Collection<V> {
        SwissMapValues(this)
    }

    /** Used by iterator to get capacity. */
    public func getCapacity(): Int {
        capacity
    }

    /** Used by iterator: returns Some((k,v)) if slot idx is full, else None. */
    public func getEntryAt(idx: Int): Option<(K, V)> {
        if (!isFull(ctrlAt(idx))) {
            return Option.None
        }
        match (keysArray[idx]) {
            case Option.Some(k) => match (valsArray[idx]) {
                case Option.Some(v) => return Option.Some((k, v))
                case Option.None => return Option.None
            }
            case Option.None => return Option.None
        }
    }
}

/**
 * Keys view of SwissMap; implements EquatableCollection<K>.
 */
private class SwissMapKeys<K, V> <: EquatableCollection<K> where K <: Hashable & Equatable<K> {
    private let map: SwissMap<K, V>
    init(map: SwissMap<K, V>) { this.map = map }
    public prop size: Int64 { get() { map.size } }
    public func isEmpty(): Bool { map.isEmpty() }
    public func contains(element: K): Bool { map.contains(element) }
    public func contains(all!: Collection<K>): Bool { map.contains(all: all) }
    public func iterator(): Iterator<K> { SwissMapKeyIterator(map.iterator()) }
}

private class SwissMapKeyIterator<K, V> <: Iterator<K> {
    private let inner: Iterator<(K, V)>
    init(inner: Iterator<(K, V)>) { this.inner = inner }
    public override func next(): Option<K> {
        match (inner.next()) {
            case Option.Some(entry) => Option.Some(entry[0])
            case Option.None => Option.None
        }
    }
}

/**
 * Values view of SwissMap; implements Collection<V>.
 */
private class SwissMapValues<K, V> <: Collection<V> where K <: Hashable & Equatable<K> {
    private let map: SwissMap<K, V>
    init(map: SwissMap<K, V>) { this.map = map }
    public prop size: Int64 { get() { map.size } }
    public func isEmpty(): Bool { map.isEmpty() }
    public func iterator(): Iterator<V> { SwissMapValueIterator(map.iterator()) }
}

private class SwissMapValueIterator<K, V> <: Iterator<V> {
    private let inner: Iterator<(K, V)>
    init(inner: Iterator<(K, V)>) { this.inner = inner }
    public override func next(): Option<V> {
        match (inner.next()) {
            case Option.Some(entry) => Option.Some(entry[1])
            case Option.None => Option.None
        }
    }
}

/**
 * Iterator over SwissMap entries for "for ((k, v) in map)".
 */
private class SwissMapIterator<K, V> <: Iterator<(K, V)> where K <: Hashable & Equatable<K> {
    private let owner: SwissMap<K, V>
    private let cycle: RandomCycle
    private var iter: Int = 0
    private var nextEntry: Option<(K, V)> = Option.None

    init(owner: SwissMap<K, V>) {
        this.owner = owner
        cycle = RandomCycle(owner.getCapacity())
        advance()
    }

    private func advance(): Unit {
        nextEntry = Option.None
        while (iter < owner.getCapacity()) {
            let idx = cycle.indexAt(iter)
            iter++
            if (let Some(entry) <- owner.getEntryAt(idx)) {
                nextEntry = Option.Some(entry)
                return
            }
        }
    }

    public override func next(): Option<(K, V)> {
        let result = nextEntry
        advance()
        result
    }
}
