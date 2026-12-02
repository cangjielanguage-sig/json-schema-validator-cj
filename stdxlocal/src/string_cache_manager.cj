package stdxlocal

/**
 * Manager class providing static access to a shared string cache.
 * 
 * This class provides convenient static methods for interning strings
 * using a shared cache instance. The cache is thread-safe and can be
 * used across multiple threads.
 */
public class StringCacheManager {
    // Immutable shared cache instance: a mutable static would let any code
    // hot-swap the cache mid-run and silently invalidate already interned
    // reference identities.
    public static let stringCache: ConcurrentStringCache = ConcurrentStringCache()

    /**
     * Interns a string using the shared cache, returning the cached
     * FCMPString instance if it exists, or adding it to the cache and returning it.
     *
     * @param str the string to intern
     * @return the cached FCMPString instance
     */
    public static func intern(str: String): FCMPString {
        return stringCache.intern(str)
    }

    /**
     * Interns an FCMPString using the shared cache, returning the cached
     * instance if it exists, or adding it to the cache and returning it.
     *
     * @param fcmpStr the FCMPString to intern
     * @return the cached FCMPString instance
     */
    public static func intern(fcmpStr: FCMPString): FCMPString {
        return stringCache.intern(fcmpStr)
    }
}
