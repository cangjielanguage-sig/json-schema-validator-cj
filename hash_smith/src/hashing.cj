package hash_smith

/**
 * Static hashing helpers based on Guava-style smear (MurmurHash3 intermediate step).
 * Used to mix key hash codes before SwissTable h1/h2 split.
 */
public class Hashing {
    private static const C1: Int64 = 0xcc9e2d51
    private static const C2: Int64 = 0x1b873593

    private init() {}

    /**
     * Rotate left for 32-bit value (used in smear).
     */
    private static func rotateLeft32(value: Int32, distance: Int): Int32 {
        let n = distance & 31
        if (n == 0) {
            return value
        }
        let u = Int64(value) & 0xFFFFFFFF
        let rotated = (u << n) | (u >> (32 - n))
        reinterpretU32AsI32(rotated & 0xFFFFFFFF)
    }

    /**
     * Smear a 32-bit hashCode (MurmurHash3-style mixing).
     */
    public static func smear(hashCode: Int32): Int32 {
        let mixed64 = (Int64(hashCode) * C1) & 0xFFFFFFFF
        let mixed = reinterpretU32AsI32(mixed64)
        let rotated = rotateLeft32(mixed, 15)
        let result64 = (Int64(rotated) * C2) & 0xFFFFFFFF
        reinterpretU32AsI32(result64)
    }

    /** Reinterpret lower 32 bits of Int64 as signed Int32 (for hash mixing). */
    private static func reinterpretU32AsI32(u: Int64): Int32 {
        let lo = u & 0xFFFFFFFF
        if (lo <= 0x7FFFFFFF) {
            return Int32(lo)
        }
        Int32(lo - 0x100000000)
    }

    /**
     * Smeared hash for a Hashable key (for use in maps). Null keys not supported.
     */
    public static func smearedHash<K>(key: K): Int32 where K <: Hashable {
        let h64 = Int64(key.hashCode() & 0xFFFFFFFF)
        smear(reinterpretU32AsI32(h64))
    }
}
