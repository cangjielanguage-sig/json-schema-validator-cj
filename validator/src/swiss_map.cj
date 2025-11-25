package jsonschemavalidator

import std.collection.Map
import std.collection.ArrayList
import std.collection.EquatableCollection
import std.collection.MapEntryView
import std.core.Iterator

/**
 * Swiss Map - A high-performance hash map implementation based on Google's Swiss Table.
 * 
 * This implementation uses open addressing with quadratic probing and control bytes
 * for efficient lookups and insertions.
 * 
 * @param K the type of keys, must be Hashable and Equatable
 * @param V the type of values
 */
public class SwissMap<K, V> <: Map<K, V> where K <: Hashable & Equatable<K> {
    // Control byte constants
    private static let EMPTY: UInt8 = 0u8
    private static let DELETED: UInt8 = 0x80u8
    private static let CONTROL_MASK: UInt8 = 0x7Fu8
    
    // Default initial capacity (must be power of 2)
    private static let DEFAULT_INITIAL_CAPACITY: Int = 16
    private static let MAX_CAPACITY: Int = 1 << 30
    
    // Load factor threshold (resize when size >= capacity * 7 / 8)
    private static let LOAD_FACTOR_NUMERATOR: Int = 7
    private static let LOAD_FACTOR_DENOMINATOR: Int = 8
    
    // Control bytes array - each byte tracks the state of a slot
    private var controlArray: Array<UInt8>
    
    // Keys array
    private var keysArray: Array<?K>
    
    // Values array
    private var valuesArray: Array<?V>
    
    // Current number of elements
    private var elementCount: Int = 0
    
    // Current capacity (must be power of 2)
    private var capacity: Int
    
    /**
     * Creates a new SwissMap with default initial capacity.
     */
    public init() {
        capacity = DEFAULT_INITIAL_CAPACITY
        controlArray = Array<UInt8>(capacity) {_ => EMPTY}
        keysArray = Array<?K>(capacity) {_ => Option.None}
        valuesArray = Array<?V>(capacity) {_ => Option.None}
    }
    
    /**
     * Creates a new SwissMap with the specified initial capacity.
     * The capacity will be rounded up to the next power of 2.
     * 
     * @param initialCapacity the initial capacity
     */
    public init(initialCapacity: Int) {
        if (initialCapacity < 0) {
            throw IllegalArgumentException("Initial capacity must be non-negative")
        }
        if (initialCapacity > MAX_CAPACITY) {
            throw IllegalArgumentException("Initial capacity exceeds maximum")
        }
        capacity = roundUpToPowerOf2(initialCapacity)
        if (capacity < DEFAULT_INITIAL_CAPACITY) {
            capacity = DEFAULT_INITIAL_CAPACITY
        }
        controlArray = Array<UInt8>(capacity) {_ => EMPTY}
        keysArray = Array<?K>(capacity) {_ => Option.None}
        valuesArray = Array<?V>(capacity) {_ => Option.None}
    }
    
    /**
     * Creates a new SwissMap from a collection of key-value pairs.
     * 
     * @param entries the initial entries
     */
    public init(entries: Collection<(K, V)>) {
        let initialSize = entries.size
        capacity = roundUpToPowerOf2(initialSize * 2)
        if (capacity < DEFAULT_INITIAL_CAPACITY) {
            capacity = DEFAULT_INITIAL_CAPACITY
        }
        controlArray = Array<UInt8>(capacity) {_ => EMPTY}
        keysArray = Array<?K>(capacity) {_ => Option.None}
        valuesArray = Array<?V>(capacity) {_ => Option.None}
        
        for ((key, value) in entries) {
            put(key, value)
        }
    }
    
    /**
     * Rounds up a number to the next power of 2.
     */
    private static func roundUpToPowerOf2(n: Int): Int {
        if (n <= 0) {
            return 1
        }
        var result = 1
        while (result < n) {
            result = result << 1
            if (result <= 0) {
                return MAX_CAPACITY
            }
        }
        return result
    }
    
    /**
     * Computes the hash value for a key and extracts the control byte.
     */
    private func hashToControl(hash: Int64): UInt8 {
        // Use the lower 7 bits of the hash for the control byte
        let masked = hash & 0x7F
        return UInt8(masked) & CONTROL_MASK
    }
    
    /**
     * Computes the initial slot index from a hash value.
     */
    private func hashToIndex(hash: Int64): Int {
        // Use the hash modulo capacity (since capacity is power of 2, this is just bit masking)
        return hash & (capacity - 1)
    }
    
    /**
     * Finds the slot index for a given key, or returns the first empty slot if not found.
     * Returns (index, found) where found indicates if the key was found.
     */
    private func findSlot(key: K): (Int, Bool) {
        let hash64 = key.hashCode()
        let controlByte = hashToControl(hash64)
        var index = hashToIndex(hash64)
        var probeCount = 0
        
        // Quadratic probing
        while (true) {
            let currentControl = controlArray[index]
            
            if (currentControl == EMPTY) {
                // Empty slot found
                return (index, false)
            }
            
            if (currentControl == controlByte) {
                // Potential match - check if key matches
                if (let Some(slotKey) <- keysArray[index]) {
                    if (slotKey == key) {
                        return (index, true)
                    }
                }
            }
            
            // Continue probing
            probeCount += 1
            index = (index + probeCount) & (capacity - 1)
            
            // Safety check to prevent infinite loops
            if (probeCount >= capacity) {
                // Should not happen if load factor is maintained, but handle gracefully
                throw IllegalStateException("Hash table is full or corrupted")
            }
        }
        throw IllegalStateException("Hash table is full or corrupted")
    }
    
    /**
     * Puts a key-value pair into the map.
     * 
     * @param key the key
     * @param value the value
     * @return the previous value associated with the key, or None if there was no mapping
     */
    public func put(key: K, value: V): ?V {
        // Check if we need to resize
        let loadThreshold = (capacity * LOAD_FACTOR_NUMERATOR) / LOAD_FACTOR_DENOMINATOR
        if (elementCount >= loadThreshold) {
            resize()
        }
        
        let (index, found) = findSlot(key)
        
        if (found) {
            // Update existing entry
            let oldValue = valuesArray[index]
            valuesArray[index] = Option.Some(value)
            return oldValue
        } else {
            // Insert new entry
            let hash64 = key.hashCode()
            let controlByte = hashToControl(hash64)
            controlArray[index] = controlByte
            keysArray[index] = Option.Some(key)
            valuesArray[index] = Option.Some(value)
            elementCount += 1
            return Option.None
        }
    }
    
    /**
     * Gets the value associated with a key.
     * 
     * @param key the key
     * @return the value associated with the key, or None if not found
     */
    public func get(key: K): ?V {
        let (index, found) = findSlot(key)
        if (found) {
            return valuesArray[index]
        }
        return Option.None
    }
    
    /**
     * Removes a key-value pair from the map.
     * 
     * @param key the key to remove
     * @return the value that was removed, or None if the key was not found
     */
    public func remove(key: K): ?V {
        let (index, found) = findSlot(key)
        if (!found) {
            return Option.None
        }
        
        let oldValue = valuesArray[index]
        controlArray[index] = DELETED
        keysArray[index] = Option.None
        valuesArray[index] = Option.None
        elementCount -= 1
        return oldValue
    }
    
    /**
     * Removes all key-value pairs for the keys in the collection from the map.
     * 
     * @param all the collection of keys to remove
     */
    public func remove(all!: Collection<K>): Unit {
        if (all.isEmpty()) {
            return
        }
        for (key in all) {
            remove(key)
        }
    }
    
    /**
     * Checks if the map contains a key.
     * 
     * @param key the key to check
     * @return true if the key is present, false otherwise
     */
    public func contains(key: K): Bool {
        let (_, found) = findSlot(key)
        return found
    }
    
    /**
     * Checks if the map contains all keys from the collection.
     * 
     * @param all the collection of keys to check
     * @return true if all keys are present in the map, false otherwise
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
     * 
     * @return true if the map is empty, false otherwise
     */
    public func isEmpty(): Bool {
        return elementCount == 0
    }
    
    /**
     * Gets the number of key-value pairs in the map.
     * 
     * @return the size of the map
     */
    public prop size: Int {
        get() {
            return elementCount
        }
    }
    
    /**
     * Clears all entries from the map.
     */
    public func clear(): Unit {
        for (i in 0..capacity) {
            controlArray[i] = EMPTY
            keysArray[i] = Option.None
            valuesArray[i] = Option.None
        }
        elementCount = 0
    }
    
    /**
     * Resizes the map to double its current capacity.
     */
    private func resize(): Unit {
        if (capacity >= MAX_CAPACITY) {
            return
        }
        
        let oldCapacity = capacity
        let oldControl = controlArray
        let oldKeys = keysArray
        let oldValues = valuesArray
        
        capacity = capacity << 1
        if (capacity <= 0 || capacity > MAX_CAPACITY) {
            capacity = MAX_CAPACITY
        }
        
        controlArray = Array<UInt8>(capacity) {_ => EMPTY}
        keysArray = Array<?K>(capacity) {_ => Option.None}
        valuesArray = Array<?V>(capacity) {_ => Option.None}
        
        elementCount = 0
        
        // Rehash all entries
        for (i in 0..oldCapacity) {
            if (oldControl[i] != EMPTY && oldControl[i] != DELETED) {
                if (let Some(key) <- oldKeys[i]) {
                    if (let Some(value) <- oldValues[i]) {
                        put(key, value)
                    }
                }
            }
        }
    }
    
    /**
     * Gets an iterator over the key-value pairs in the map.
     * 
     * @return an iterator
     */
    public func iterator(): Iterator<(K, V)> {
        return SwissMapIterator<K, V>(this)
    }
    
    /**
     * Index operator for setting values.
     * If the key exists, the new value overwrites the old value;
     * if the key does not exist, the key-value pair is added.
     */
    public operator func [](key: K, value!: V): Unit {
        put(key, value)
    }
    
    /**
     * Index operator for getting values.
     * If the key exists, it returns the value corresponding to the key;
     * otherwise, it throws an exception.
     * 
     * @param key the key
     * @return the value associated with the key
     * @throws IllegalArgumentException if the key is not found
     */
    public operator func [](key: K): V {
        if (let Some(value) <- get(key)) {
            return value
        }
        throw IllegalArgumentException("Key not found")
    }
    
    /**
     * Adds a key-value pair to the map.
     * 
     * @param key the key
     * @param value the value
     * @return If the key existed before the assignment, return the old value; otherwise, return None.
     */
    public func add(key: K, value: V): ?V {
        return put(key, value)
    }
    
    /**
     * Adds all key-value pairs from the collection to the map.
     * 
     * @param all the collection of key-value pairs to add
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
            remove(key)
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
     * 
     * @param k the key
     * @return a MapEntryView for the key
     */
    public func entryView(k: K): MapEntryView<K, V> {
        return SwissMapEntryView<K, V>(this, k)
    }
    
    // Package-private accessors for iterator
    func getCapacity(): Int {
        return capacity
    }
    
    func getControl(index: Int): UInt8 {
        return controlArray[index]
    }
    
    func getKey(index: Int): ?K {
        return keysArray[index]
    }
    
    func getValue(index: Int): ?V {
        return valuesArray[index]
    }
    
    // Package-private constants for iterator
    static func getEmpty(): UInt8 {
        return EMPTY
    }
    
    static func getDeleted(): UInt8 {
        return DELETED
    }
}

/**
 * Iterator implementation for SwissMap.
 */
private class SwissMapIterator<K, V> <: Iterator<(K, V)> where K <: Hashable & Equatable<K> {
    private let swissMap: SwissMap<K, V>
    private var currentIndex: Int = 0
    
    public init(map: SwissMap<K, V>) {
        this.swissMap = map
        advanceToNext()
    }
    
    private func advanceToNext(): Unit {
        let empty: UInt8 = 0u8
        let deleted: UInt8 = 0x80u8
        while (currentIndex < swissMap.getCapacity()) {
            let control = swissMap.getControl(currentIndex)
            if (control != empty && control != deleted) {
                if (let Some(_) <- swissMap.getKey(currentIndex)) {
                    if (let Some(_) <- swissMap.getValue(currentIndex)) {
                        return
                    }
                }
            }
            currentIndex += 1
        }
    }
    
    public func next(): ?(K, V) {
        if (currentIndex >= swissMap.getCapacity()) {
            return Option.None
        }
        
        if (let Some(key) <- swissMap.getKey(currentIndex)) {
            if (let Some(value) <- swissMap.getValue(currentIndex)) {
                let result = (key, value)
                currentIndex += 1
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
