package jsonschemavalidator.utils

import std.collection.ArrayList

/**
 * Punycode converter implementation based on RFC 3492.
 */
public class Punycode {
    private static const BASE: Int64 = 36
    private static const TMIN: Int64 = 1
    private static const TMAX: Int64 = 26
    private static const SKEW: Int64 = 38
    private static const DAMP: Int64 = 700
    private static const INITIAL_BIAS: Int64 = 72
    private static const INITIAL_N: Int64 = 128
    private static let DELIMITER: Rune = Rune(45)
    private static const SURROGATE_BITMASK: UInt32 = 0xFFFFF800
    private static const SURROGATE_BITS: UInt32 = 0xD800
    private static const LEAD_SURROGATE_BITMASK: UInt32 = 0xFFFFFC00
    private static const LEAD_SURROGATE_BITS: UInt32 = 0xD800
    private static const TRAIL_SURROGATE_BITMASK: UInt32 = 0xFFFFFC00
    private static const TRAIL_SURROGATE_BITS: UInt32 = 0xDC00
    private static const LEAD_SURROGATE_SHIFT_: UInt32 = 10
    private static const SURROGATE_OFFSET_: Int32 = 0x10000 - (0xD800 << LEAD_SURROGATE_SHIFT_) - 0xDC00
    private static const SUPPLEMENTARY_MIN_VALUE: UInt32 = 0x10000

    // Maximum input length limits
    private static const ENCODE_MAX_CODE_UNITS: Int64 = 1000
    private static const DECODE_MAX_CHARS: Int64 = 2000

    /**
     * Converts a Unicode string to Punycode.
     * @param input The Unicode string to convert
     * @return The Punycode representation
     * @throws Exception if input is too long or contains invalid characters
     */
    // cjlint-ignore -start !G.FUN.01
    public static func encode(input: String): String {
        if (input.size > ENCODE_MAX_CODE_UNITS) {
            throw Exception("Input too long: ${input.size} code units")
        }

        // If only ASCII — return as is
        let asciiRunes = input.toRuneArray()
        var onlyAscii = true
        // var hasDigits = false
        for (i in 0..asciiRunes.size) {
            if (UInt32(asciiRunes[i]) > 0x7F) {
                onlyAscii = false
                break
            }
            if (asciiRunes[i] >= Rune(b'0') && asciiRunes[i] <= Rune(b'9')) {
                // hasDigits = true
            }
        }
        if (onlyAscii) {
            return input
        }

        // cjlint-ignore -start !G.VAR.02
        var delta: Int64 = 0
        var bias: Int64 = INITIAL_BIAS
        // cjlint-ignore -end !G.VAR.02
        let output = StringBuilder()
        let runes = input.toRuneArray()
        var skipNext = false
        var hasNonBasicRune = false
        let cpBuffer = ArrayList<Int64>()

        // Handle basic code points
        for (i in 0..runes.size) {
            if (skipNext) {
                skipNext = false
                continue
            }
            let c = runes[i]
            if (isBasic(c)) {
                output.append(String(c))
            } else {
                hasNonBasicRune = true
                var n: UInt32 = 0
                if (!isSurrogate(c)) {
                    n |= UInt32(c)
                } else if (isLeadSurrogate(c) && (i + 1 < runes.size) && isTrailSurrogate(runes[i + 1])) {
                    n |= UInt32(toSurrogatePair(c, runes[i + 1]))
                    skipNext = true
                } else {
                    /* error: unmatched surrogate */
                    throw Exception("Illegal char found ${c} in input ${input}",);
                }
                cpBuffer.add(Int64(n))
            }
        }

        let basicLength = output.size
        var handledCPCount = basicLength

        // Handle non-basic code points
        if (basicLength > 0) {
            output.append(String(DELIMITER))
        }
        // cjlint-ignore -start !G.VAR.02
        var n: Int64 = INITIAL_N
        // cjlint-ignore -end !G.VAR.02
        while (handledCPCount < runes.size) {
            // Find the next code point to encode
            var m: Int64 = 0x7fffffff
            if (hasNonBasicRune) {
                for (maxN in cpBuffer) {
                    let q = maxN
                    if (n <= q && m > q) {
                        m = q
                    }
                }
            }
            delta = delta + (m - n) * (handledCPCount + 1)
            n = m
            skipNext = false
            for (i in 0..runes.size) {
                if (skipNext) {
                    skipNext = false
                    continue
                }
                let c = runes[i]
                let nextChar = if (isLeadSurrogate(c) && i + 1 < runes.size && isTrailSurrogate(runes[i + 1])) {
                    skipNext = true
                    toSurrogatePair(c, runes[i + 1])
                } else {
                    c
                }
                if (Int64(UInt32(nextChar)) < n) {
                    delta = delta + 1
                } else if (Int64(UInt32(nextChar)) == n) {
                    // Encode delta
                    var q = delta
                    // cjlint-ignore -start !G.VAR.02
                    var k = BASE
                    // cjlint-ignore -end !G.VAR.02
                    while (true) {
                        let t = if (k <= bias + TMIN) {
                            TMIN
                        } else if (k >= bias + TMAX) {
                            TMAX
                        } else {
                            k - bias
                        }

                        if (q < t) {
                            break
                        }

                        output.append(String(digitToChar(t + (q - t) % (BASE - t))))
                        q = (q - t) / (BASE - t)
                        k = k + BASE
                    }

                    output.append(String(digitToChar(q)))
                    bias = adapt(delta, handledCPCount + 1, handledCPCount == basicLength)
                    delta = 0
                    handledCPCount = handledCPCount + 1
                }
            }

            delta = delta + 1
            n = n + 1
        }

        return output.toString()
    }

    /**
     * Converts Punycode to Unicode.
     * The Unicode string will be at most as long as the Punycode string.
     *
     * @param src The Punycode string to convert
     * @return The Unicode representation
     * @throws Exception if input is too long or contains invalid characters
     */
    public static func decode(src: String): String {
        let runes = src.toRuneArray()
        let srcLength = runes.size
        if (srcLength > DECODE_MAX_CHARS) {
            throw Exception("input too long: ${srcLength} characters")
        }

        let result = StringBuilder()
        var n: Int64 = 0
        var destLength: Int64 = 0
        var i: Int64 = 0
        var bias: Int64 = 0
        var basicLength: Int64 = 0
        var j: Int64 = 0
        var inIndex: Int64 = 0
        // cjlint-ignore -start !G.VAR.02
        var oldi: Int64 = 0
        var w: Int64 = 0
        var k: Int64 = 0
        var digit: Int64 = 0
        var t: Int64 = 0
        var destCPCount: Int64 = 0
        var firstSupplementaryIndex: Int64 = 0
        var cpLength: Int64 = 0
        var b: Rune = Rune(0)
        // cjlint-ignore -end !G.VAR.02
        let destCapacity: Int64 = 1000 // MAX_CP_COUNT equivalent
        var dest = Array<Rune>(destCapacity, {_ => Rune(0)})

        /*
         * Handle the basic code points:
         * Let basicLength be the number of input code points
         * before the last delimiter, or 0 if there is none,
         * then copy the first basicLength code points to the output.
         *
         * The two following loops iterate backward.
         */
        j = srcLength
        while (j > 0) {
            j -= 1
            if (runes[j] == DELIMITER) {
                break
            }
        }
        destLength = j
        basicLength = j
        destCPCount = j

        while (j > 0) {
            j -= 1
            b = runes[j]
            if (!isBasic(b)) {
                throw Exception("Illegal char found")
            }

            if (j < destCapacity) {
                dest[j] = b
            }
        }

        /* Initialize the state: */
        n = INITIAL_N
        i = 0
        bias = INITIAL_BIAS
        firstSupplementaryIndex = 1000000000

        /*
         * Main decoding loop:
         * Start just after the last delimiter if any
         * basic code points were copied; start at the beginning otherwise.
         */
        inIndex = if (basicLength > 0) {
            basicLength + 1
        } else {
            0
        }
        while (inIndex < srcLength) {
            /*
             * in is the index of the next character to be consumed, and
             * destCPCount is the number of code points in the output array.
             *
             * Decode a generalized variable-length integer into delta,
             * which gets added to i.  The overflow checking is easier
             * if we increase i as we go, then subtract off its starting
             * value at the end to obtain delta.
             */
            oldi = i
            w = 1
            k = BASE
            while (true) {
                if (inIndex >= srcLength) {
                    throw Exception("Illegal char found")
                }

                digit = decodeDigit(Int64(UInt32(runes[inIndex])))
                inIndex += 1
                if (digit < 0) {
                    throw Exception("Invalid char found")
                }
                if (digit > (0x7fffffff - i) / w) {
                    /* integer overflow */
                    throw Exception("Illegal char found")
                }

                i += digit * w
                t = k - bias
                if (t < TMIN) {
                    t = TMIN
                } else if (k >= (bias + TMAX)) {
                    t = TMAX
                }
                if (digit < t) {
                    break
                }

                if (w > 0x7fffffff / (BASE - t)) {
                    /* integer overflow */
                    throw Exception("Illegal char found")
                }
                w *= (BASE - t)
                k += BASE
            }

            /*
             * Modification from sample code:
             * Increments destCPCount here,
             * where needed instead of in for() loop tail.
             */
            destCPCount += 1
            bias = adapt(i - oldi, destCPCount, (oldi == 0))

            if (i / destCPCount > (0x7fffffff - n)) {
                /* integer overflow */
                throw Exception("Illegal char found")
            }

            n += i / destCPCount
            i %= destCPCount

            if (n > 0x10ffff || isSurrogate(Rune(n))) {
                /* Unicode code point overflow */
                throw Exception("Illegal char found")
            }

            /* Insert n at position i of the output: */
            cpLength = Int64(getCharCount(Rune(n)))
            if ((destLength + cpLength) < destCapacity) {
                var codeUnitIndex: Int64

                /*
                 * Handle indexes when supplementary code points are present.
                 *
                 * In almost all cases, there will be only BMP code points before i
                 * and even in the entire string.
                 * This is handled with the same efficiency as with UTF-32.
                 *
                 * Only the rare cases with supplementary code points are handled
                 * more slowly - but not too bad since this is an insertion anyway.
                 */
                if (i <= firstSupplementaryIndex) {
                    codeUnitIndex = i
                    if (cpLength > 1) {
                        firstSupplementaryIndex = codeUnitIndex
                    } else {
                        firstSupplementaryIndex += 1
                    }
                } else {
                    codeUnitIndex = firstSupplementaryIndex
                    codeUnitIndex = moveCodePointOffset(dest, 0, destLength, codeUnitIndex, i - codeUnitIndex)
                }

                /* use the UChar index codeUnitIndex instead of the code point index i */
                if (codeUnitIndex < destLength) {
                    // Shift elements to make room for insertion
                    dest.copyTo(dest, codeUnitIndex, codeUnitIndex + cpLength, destLength - codeUnitIndex)
                    // System.arraycopy(dest, codeUnitIndex,
                    //                  dest, codeUnitIndex+cpLength,
                    //                 (destLength-codeUnitIndex));
                    // for (shiftIndex in (codeUnitIndex + cpLength)..destLength) {
                    //     dest[shiftIndex] = dest[shiftIndex - cpLength]
                    // }
                }
                if (cpLength == 1) {
                    /* BMP, insert one code unit */
                    dest[codeUnitIndex] = Rune(n)
                } else {
                    /* supplementary character, insert two code units */
                    dest[codeUnitIndex] = getLeadSurrogate(Rune(n))
                    dest[codeUnitIndex + 1] = getTrailSurrogate(Rune(n))
                }
            }
            destLength += cpLength
            i += 1
        }

        // Convert dest array to string
        for (index in 0..destLength) {
            result.append(dest[index])
        }
        return result.toString()
    }

    private static func adapt(delta: Int64, numpoints: Int64, first: Bool): Int64 {
        var d = if (first) {
            delta / DAMP
        } else {
            delta / 2
        }

        d = d + d / numpoints

        var k: Int64 = 0
        while (d > ((BASE - TMIN) * TMAX) / 2) {
            d = d / (BASE - TMIN)
            k = k + BASE
        }

        return k + (BASE - TMIN + 1) * d / (d + SKEW)
    }

    private static func isBasic(c: Rune): Bool {
        return Int64(UInt32(c)) < 0x80
    }

    private static func digitToChar(digit: Int64): Rune {
        return if (digit < 26) {
            Rune(digit + Int64(b'a'))
        } else {
            Rune(digit - 26 + Int64(b'0'))
        }
    }

    private static func isSurrogate(c: Rune): Bool {
        return (UInt32(c) & SURROGATE_BITMASK) == SURROGATE_BITS
    }

    private static func isLeadSurrogate(c: Rune): Bool {
        return (UInt32(c) & LEAD_SURROGATE_BITMASK) == LEAD_SURROGATE_BITS
    }

    private static func isTrailSurrogate(c: Rune): Bool {
        return (UInt32(c) & TRAIL_SURROGATE_BITMASK) == TRAIL_SURROGATE_BITS
    }
    private static func toSurrogatePair(lead: Rune, trail: Rune): Rune {
        return Rune((UInt32(lead) << LEAD_SURROGATE_SHIFT_) + UInt32(trail) - UInt32(-SURROGATE_OFFSET_))
    }

    private static func getCharCount(c: Rune): UInt32 {
        return if (UInt32(c) >= SUPPLEMENTARY_MIN_VALUE) {
            2
        } else {
            1
        }
    }

    private static func getLeadSurrogate(c: Rune): Rune {
        return Rune((UInt32(c) >> 10) + 0xD800)
    }

    private static func getTrailSurrogate(c: Rune): Rune {
        return Rune((UInt32(c) & 0x3FF) + 0xDC00)
    }

    /**
     * Shifts offset16 by the argument number of codepoints within a subarray.
     * @param source char array
     * @param start position of the subarray to be performed on
     * @param limit position of the subarray to be performed on
     * @param offset16 UTF16 position to shift relative to start
     * @param shift32 number of codepoints to shift
     * @return new shifted offset16 relative to start
     * @exception IndexOutOfBoundsException if the new offset16 is out of
     *            bounds with respect to the subarray or the subarray bounds
     *            are out of range.
     */
    public static func moveCodePointOffset(source: Array<Rune>, start: Int64, limit: Int64, offset16: Int64,
        shift32: Int64): Int64 {
        let size = source.size
        var count: Int64
        var ch: Rune
        var result = offset16 + start

        if (start < 0 || limit < start) {
            throw Exception("StringIndexOutOfBoundsException: ${start}")
        }
        if (limit > size) {
            throw Exception("StringIndexOutOfBoundsException: ${limit}")
        }
        if (offset16 < 0 || result > limit) {
            throw Exception("StringIndexOutOfBoundsException: ${offset16}")
        }

        if (shift32 > 0) {
            if (shift32 + result > size) {
                throw Exception("StringIndexOutOfBoundsException: ${result}")
            }
            count = shift32
            while (result < limit && count > 0) {
                ch = source[result]
                if (isLeadSurrogate(ch) && (result + 1 < limit) && isTrailSurrogate(source[result + 1])) {
                    result += 1
                }
                count -= 1
                result += 1
            }
        } else {
            if (result + shift32 < start) {
                throw Exception("StringIndexOutOfBoundsException: ${result}")
            }
            count = -shift32
            while (count > 0) {
                result -= 1
                if (result < start) {
                    break
                }
                ch = source[result]
                if (isTrailSurrogate(ch) && result > start && isLeadSurrogate(source[result - 1])) {
                    result -= 1
                }
                count -= 1
            }
        }

        if (count != 0) {
            throw Exception("StringIndexOutOfBoundsException: ${shift32}")
        }

        result -= start
        return result
    }
    // cjlint-ignore -end !G.FUN.01

    /**
     * @return the numeric value of a basic code point (for use in representing integers)
     *         in the range 0 to BASE-1, or a negative value if cp is invalid.
     */
    private static func decodeDigit(cp: Int64): Int64 {
        if (cp <= Int64(b'Z')) {
            if (cp <= Int64(b'9')) {
                if (cp < Int64(b'0')) {
                    return -1
                } else {
                    return cp - Int64(b'0') + 26 // 0..9 -> 26..35
                }
            } else {
                return cp - Int64(b'A') // A-Z -> 0..25
            }
        } else if (cp <= Int64(b'z')) {
            return cp - Int64(b'a') // a..z -> 0..25
        } else {
            return -1
        }
    }
}
