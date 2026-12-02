package stdxlocal

import std.collection.ArrayList
import std.collection.HashMap
import std.collection.concurrent.ConcurrentHashMap
import std.sync.Mutex

/**
 * Wrapper class for strings that stores the hashcode for efficient caching.
 * This class implements Equatable (via equals method) and Hashable (via hashCode method).
 */
public class FCMPString <: Hashable & Equatable<FCMPString> {
    public var value: String
    private var _hashCode: Int64

    public init(value: String) {
        this.value = value
        this._hashCode = value.hashCode()
    }

    /**
     * Compares this FCMPString with another for equality.
     * Required by Equatable interface.
     *
     * @param other the other FCMPString to compare
     * @return true if both FCMPStrings have the same value, false otherwise
     */
    public operator func ==(other: FCMPString): Bool {
        return refEq(this, other)
    }

    public operator func !=(other: FCMPString): Bool {
        return !refEq(this, other)
    }

    /**
     * Returns the hashcode of this FCMPString.
     * Required by Hashable interface.
     *
     * @return the hashcode value
     */
    public func hashCode(): Int64 {
        return this._hashCode
    }

    /**
     * Returns the cached content hash without Hashable interface dispatch.
     * Intended for hot internal probing paths (open-addressing tables built
     * on interned FCMPString instances).
     */
    public func cachedHash(): Int64 {
        return this._hashCode
    }
}

/**
 * Internal class to hold a string and a list of strings for hash collision handling.
 */
private class StringCacheEntry {
    public var string: ?FCMPString = None
    public var strings: ArrayList<FCMPString> = ArrayList<FCMPString>()

    public init() {
    }

    public init(str: String) {
        this.string = FCMPString(str)
    }
}

/**
 * A string cache similar to Java's StringPool.
 * 
 * This class maintains a pool of unique strings to reduce memory usage
 * by reusing string instances. When a string is interned, if an identical
 * string already exists in the cache, the cached instance is returned.
 * Otherwise, the string is added to the cache and returned.
 * 
 * The implementation uses hashcode-based mapping with collision handling:
 * - Key: hashcode of the string
 * - Value: object with a string field and ArrayList of strings
 * - When hash collision occurs, strings are moved to ArrayList for lookup
 * 
 * This is useful when you have many duplicate string values and want to
 * reduce memory consumption and enable reference equality checks.
 */
public class StringCache {
    private var stringPool: HashMap<Int64, StringCacheEntry>
    private var cacheSize: Int64 = 0

    /**
     * Creates a new StringCache with default initial capacity.
     */
    public init() {
        stringPool = HashMap<Int64, StringCacheEntry>()
    }

    /**
     * Creates a new StringCache with the specified initial capacity.
     *
     * @param initialCapacity the initial capacity of the string pool
     */
    public init(initialCapacity: Int) {
        stringPool = HashMap<Int64, StringCacheEntry>(initialCapacity)
    }

    /**
     * Interns an FCMPString, returning the cached instance if it exists,
     * or adding it to the cache and returning it.
     *
     * This method ensures that equal strings will return the same
     * cached instance, allowing reference equality checks (===).
     *
     * @param fcmpStr the FCMPString to intern
     * @return the cached FCMPString instance
     */
    public func intern(fcmpStr: FCMPString): FCMPString {
        let hashCode = fcmpStr.hashCode()
        
        if (let Some(entry) <- stringPool.get(hashCode)) {
            // Hashcode exists - check for match or collision
            if (let Some(cachedStr) <- entry.string) {
                if (cachedStr.value == fcmpStr.value) {
                    // Exact match found
                    return cachedStr
                }
                // Hash collision detected - move existing string to ArrayList
                entry.strings.add(cachedStr)
                entry.string = None
            }
            
            // Check ArrayList for match
            for (cachedStr in entry.strings) {
                if (cachedStr.value == fcmpStr.value) {
                    return cachedStr
                }
            }
            
            // Not found in ArrayList - add new string
            entry.strings.add(fcmpStr)
            cacheSize = cacheSize + 1
            return fcmpStr
        } else {
            // Hashcode missing - add new entry with string
            let entry = StringCacheEntry()
            entry.string = fcmpStr
            stringPool[hashCode] = entry
            cacheSize = cacheSize + 1
            return fcmpStr
        }
    }

    /**
     * Interns a string, returning the cached FCMPString instance if it exists,
     * or adding it to the cache and returning it.
     *
     * This method ensures that equal strings will return the same
     * cached instance, allowing reference equality checks (===).
     *
     * @param str the string to intern
     * @return the cached FCMPString instance
     */
    public func intern(str: String): FCMPString {
        return intern(FCMPString(str))
    }

    /**
     * Checks if a string is already in the cache.
     *
     * @param str the string to check
     * @return true if the string is cached, false otherwise
     */
    public func contains(str: String): Bool {
        let hashCode = str.hashCode()
        
        if (let Some(entry) <- stringPool.get(hashCode)) {
            if (let Some(cachedStr) <- entry.string) {
                return cachedStr.value == str
            }
            // Check ArrayList
            for (cachedStr in entry.strings) {
                if (cachedStr.value == str) {
                    return true
                }
            }
        }
        return false
    }

    /**
     * Gets the number of strings currently in the cache.
     *
     * @return the size of the cache
     */
    public func size(): Int64 {
        return cacheSize
    }

    /**
     * Clears all strings from the cache.
     */
    public func clear(): Unit {
        stringPool.clear()
        cacheSize = 0
    }

    /**
     * Checks if the cache is empty.
     *
     * @return true if the cache is empty, false otherwise
     */
    public func isEmpty(): Bool {
        return stringPool.isEmpty()
    }
}

/**
 * A thread-safe version of StringCache using ConcurrentHashMap.
 * 
 * This class provides the same functionality as StringCache but is
 * safe for use in multi-threaded environments.
 */
public class ConcurrentStringCache {
    private var stringPool: ConcurrentHashMap<Int64, StringCacheEntry>
    private var cacheSize: Int64 = 0
    // Serializes the whole intern check-then-add sequence. Without it two
    // threads interning the same fresh string could both pass the lookup and
    // create two distinct cached instances, breaking the refEq identity the
    // cache is designed to guarantee.
    private let internLock: Mutex = Mutex()

    /**
     * Creates a new ConcurrentStringCache with default initial capacity.
     */
    public init() {
        stringPool = ConcurrentHashMap<Int64, StringCacheEntry>()
    }

    /**
     * Creates a new ConcurrentStringCache with the specified initial capacity.
     *
     * @param initialCapacity the initial capacity of the string pool
     */
    public init(initialCapacity: Int) {
        stringPool = ConcurrentHashMap<Int64, StringCacheEntry>(initialCapacity)
    }

    /**
     * Interns an FCMPString, returning the cached instance if it exists,
     * or adding it to the cache and returning it.
     *
     * This method is thread-safe and ensures that equal strings will
     * return the same cached instance, allowing reference equality checks (===).
     *
     * @param fcmpStr the FCMPString to intern
     * @return the cached FCMPString instance
     */
    public func intern(fcmpStr: FCMPString): FCMPString {
        let hashCode = fcmpStr.hashCode()

        synchronized(internLock) {
            if (let Some(entry) <- stringPool.get(hashCode)) {
                // Hashcode exists - check for match or collision
                if (let Some(cachedStr) <- entry.string) {
                    if (cachedStr.value == fcmpStr.value) {
                        // Exact match found
                        return cachedStr
                    }
                    // Hash collision detected - move existing string to ArrayList
                    entry.strings.add(cachedStr)
                    entry.string = None
                }

                // Check ArrayList for match
                for (cachedStr in entry.strings) {
                    if (cachedStr.value == fcmpStr.value) {
                        return cachedStr
                    }
                }

                // Not found in ArrayList - add new string
                entry.strings.add(fcmpStr)
                cacheSize = cacheSize + 1
                return fcmpStr
            } else {
                // Hashcode missing - add new entry with string
                let entry = StringCacheEntry()
                entry.string = fcmpStr
                stringPool.put(hashCode, entry)
                cacheSize = cacheSize + 1
                return fcmpStr
            }
        }
    }

    /**
     * Interns a string, returning the cached FCMPString instance if it exists,
     * or adding it to the cache and returning it.
     *
     * This method is thread-safe and ensures that equal strings will
     * return the same cached instance, allowing reference equality checks (===).
     *
     * @param str the string to intern
     * @return the cached FCMPString instance
     */
    public func intern(str: String): FCMPString {
        return intern(FCMPString(str))
    }

    /**
     * Checks if a string is already in the cache.
     *
     * @param str the string to check
     * @return true if the string is cached, false otherwise
     */
    public func contains(str: String): Bool {
        let hashCode = str.hashCode()

        // Guarded by the same lock as intern: intern mutates entries (moves a
        // matched string into the collision list) while checking, so an
        // unsynchronized read could observe a half-migrated entry and miss a
        // cached string (breaking the refEq identity contract, SEC-M4).
        synchronized(internLock) {
            if (let Some(entry) <- stringPool.get(hashCode)) {
                if (let Some(cachedStr) <- entry.string) {
                    return cachedStr.value == str
                }
                // Check ArrayList
                for (cachedStr in entry.strings) {
                    if (cachedStr.value == str) {
                        return true
                    }
                }
            }
            return false
        }
    }

    /**
     * Gets the number of strings currently in the cache.
     *
     * Note: This is an approximate size in concurrent scenarios.
     *
     * @return the size of the cache
     */
    public func size(): Int64 {
        return cacheSize
    }

    /**
     * Clears all strings from the cache.
     */
    public func clear(): Unit {
        // Guarded by the same lock as intern: clearing while another thread
        // interns could resurrect entries into a concurrently emptied pool or
        // lose the cacheSize reset (SEC-M4: every mutating path must hold
        // internLock to preserve the refEq identity contract).
        synchronized(internLock) {
            // ConcurrentHashMap doesn't have clear(), so we need to remove all entries
            let keys = ArrayList<Int64>()
            for ((key, _) in stringPool) {
                keys.add(key)
            }
            for (key in keys) {
                stringPool.remove(key)
            }
            cacheSize = 0
        }
    }

    /**
     * Checks if the cache is empty.
     *
     * @return true if the cache is empty, false otherwise
     */
    public func isEmpty(): Bool {
        return stringPool.isEmpty()
    }
}
