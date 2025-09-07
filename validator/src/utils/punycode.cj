package jsonschemavalidator.utils

import std.collection.ArrayList

private const INITIAL_BIAS: Int64 = 72

private class PunycodeEncodeContext {
    public var input: String
    public var runes: Array<Rune>
    public var output: StringBuilder
    public var basicLength: Int64
    public var delta: Int64 = 0
    public var bias: Int64 = INITIAL_BIAS
    public var skipNext: Bool = false
    public var hasNonBasicRune: Bool = false
    public var cpBuffer: ArrayList<Int64> = ArrayList<Int64>()
    public var handledCPCount: Int64

    public init(input: String) {
        this.input = input
        this.runes = input.toRuneArray()
        this.output = StringBuilder()
        this.basicLength = this.output.size
        this.handledCPCount = this.basicLength
    }
}

private class PunycodeDecodeContext {
    public var input: String
    public var runes: Array<Rune>
    public var srcLength: Int64
    public var output: StringBuilder
    public var n: Int64 = 0
    public var destLength: Int64 = 0
    public var i: Int64 = 0
    public var bias: Int64 = 0
    public var basicLength: Int64 = 0
    public var j: Int64 = 0
    public var inIndex: Int64 = 0
    public var oldi: Int64 = 0
    public var w: Int64 = 0
    public var k: Int64 = 0
    public var digit: Int64 = 0
    public var t: Int64 = 0
    public var destCPCount: Int64 = 0
    public var firstSupplementaryIndex: Int64 = 0
    public var cpLength: Int64 = 0
    public var b: Rune = Rune(0)
    public let destCapacity: Int64 = 1000 // MAX_CP_COUNT equivalent
    public var dest: Array<Rune> = Array<Rune>(destCapacity, {_ => Rune(0)})

    public init(input: String) {
        this.input = input
        this.runes = input.toRuneArray()
        this.output = StringBuilder()
        this.srcLength = runes.size
    }
}

private class PunycodeMoveCodePointOffset {
    public var source: Array<Rune>
    public var start: Int64
    public var limit: Int64
    public var offset16: Int64
    public var shift32: Int64
    public var size: Int64
    public var count: Int64 = 0
    public var result: Int64

    public init(source: Array<Rune>, start: Int64, limit: Int64, offset16: Int64, shift32: Int64) {
        this.source = source
        this.size = source.size
        this.result = offset16 + start
        this.start = start
        this.limit = limit
        this.offset16 = offset16
        this.shift32 = shift32
    }
}

/**
 * Punycode converter implementation based on RFC 3492.
 */
public class Punycode {
    private static const BASE: Int64 = 36
    private static const TMIN: Int64 = 1
    private static const TMAX: Int64 = 26
    private static const SKEW: Int64 = 38
    private static const DAMP: Int64 = 700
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

    private static func isOnlyAscii(input: String): Bool {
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
        return onlyAscii
    }

    /**
     * Processes basic code points and builds buffer for non-basic code points.
     * @param context The encoding context
     * @throws Exception if input contains unmatched surrogate pairs
     */
    private static func encodeBasicCodePoints(context: PunycodeEncodeContext): Unit {
        for (i in 0..context.runes.size) {
            if (context.skipNext) {
                context.skipNext = false
                continue
            }
            let c = context.runes[i]
            if (isBasic(c)) {
                context.output.append(String(c))
            } else {
                context.hasNonBasicRune = true
                var n: UInt32 = 0
                if (!isSurrogate(c)) {
                    n |= UInt32(c)
                } else if (isLeadSurrogate(c) && (i + 1 < context.runes.size) && isTrailSurrogate(context.runes[i + 1])) {
                    n |= UInt32(toSurrogatePair(c, context.runes[i + 1]))
                    context.skipNext = true
                } else {
                    /* error: unmatched surrogate */
                    throw Exception("Illegal char found ${c} in input ${context.input}",);
                }
                context.cpBuffer.add(Int64(n))
            }
        }
    }

    private static func encodeNonBasicCodePoints(context: PunycodeEncodeContext): Unit {
        if (context.basicLength > 0) {
            context.output.append(String(DELIMITER))
        }
        // cjlint-ignore -start !G.VAR.02
        var n: Int64 = INITIAL_N
        // cjlint-ignore -end !G.VAR.02
        while (context.handledCPCount < context.runes.size) {
            // Find the next code point to encode
            var m: Int64 = 0x7fffffff
            if (context.hasNonBasicRune) {
                for (maxN in context.cpBuffer) {
                    let q = maxN
                    if (n <= q && m > q) {
                        m = q
                    }
                }
            }
            context.delta = context.delta + (m - n) * (context.handledCPCount + 1)
            n = m
            context.skipNext = false
            for (i in 0..context.runes.size) {
                if (context.skipNext) {
                    context.skipNext = false
                    continue
                }
                let c = context.runes[i]
                let nextChar = if (isLeadSurrogate(c) && i + 1 < context.runes.size && isTrailSurrogate(
                    context.runes[i + 1])) {
                    context.skipNext = true
                    toSurrogatePair(c, context.runes[i + 1])
                } else {
                    c
                }
                if (Int64(UInt32(nextChar)) < n) {
                    context.delta = context.delta + 1
                } else if (Int64(UInt32(nextChar)) == n) {
                    encodeDelta(context)
                }
            }

            context.delta = context.delta + 1
            n = n + 1
        }
    }

    private static func encodeDelta(context: PunycodeEncodeContext): Unit {
        // Encode delta
        var q = context.delta
        // cjlint-ignore -start !G.VAR.02
        var k = BASE
        // cjlint-ignore -end !G.VAR.02
        while (true) {
            let t = if (k <= context.bias + TMIN) {
                TMIN
            } else if (k >= context.bias + TMAX) {
                TMAX
            } else {
                k - context.bias
            }

            if (q < t) {
                break
            }

            context.output.append(String(digitToChar(t + (q - t) % (BASE - t))))
            q = (q - t) / (BASE - t)
            k = k + BASE
        }

        context.output.append(String(digitToChar(q)))
        context.bias = adapt(context.delta, context.handledCPCount + 1, context.handledCPCount == context.basicLength)
        context.delta = 0
        context.handledCPCount = context.handledCPCount + 1
    }

    /**
     * Converts a Unicode string to Punycode.
     * @param input The Unicode string to convert
     * @return The Punycode representation
     * @throws Exception if input is too long or contains invalid characters
     */
    public static func encode(input: String): String {
        if (input.size > ENCODE_MAX_CODE_UNITS) {
            throw Exception("Input too long: ${input.size} code units")
        }

        if (isOnlyAscii(input)) {
            return input
        }

        let context = PunycodeEncodeContext(input)
        encodeBasicCodePoints(context)

        context.basicLength = context.output.size
        context.handledCPCount = context.basicLength

        encodeNonBasicCodePoints(context)

        return context.output.toString()
    }

    /**
     * Extracts and validates basic code points from input.
     * @param context The decoding context
     * @throws Exception if basic code points contain non-ASCII characters
     */
    private static func decodeBasicCodePoints(context: PunycodeDecodeContext): Unit {
        /*
         * Handle the basic code points:
         * Let basicLength be the number of input code points
         * before the last delimiter, or 0 if there is none,
         * then copy the first basicLength code points to the output.
         *
         * The two following loops iterate backward.
         */
        context.j = context.srcLength
        while (context.j > 0) {
            context.j -= 1
            if (context.runes[context.j] == DELIMITER) {
                break
            }
        }
        context.destLength = context.j
        context.basicLength = context.j
        context.destCPCount = context.j

        while (context.j > 0) {
            context.j -= 1
            context.b = context.runes[context.j]
            if (!isBasic(context.b)) {
                throw Exception("Illegal char found")
            }

            if (context.j < context.destCapacity) {
                context.dest[context.j] = context.b
            }
        }
    }

    private static func insertDecodedChar(context: PunycodeDecodeContext): Unit {
        /* Insert n at position i of the output: */
        context.cpLength = Int64(getCharCount(Rune(context.n)))
        if ((context.destLength + context.cpLength) < context.destCapacity) {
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
            if (context.i <= context.firstSupplementaryIndex) {
                codeUnitIndex = context.i
                if (context.cpLength > 1) {
                    context.firstSupplementaryIndex = codeUnitIndex
                } else {
                    context.firstSupplementaryIndex += 1
                }
            } else {
                codeUnitIndex = context.firstSupplementaryIndex
                codeUnitIndex = moveCodePointOffset(context.dest, 0, context.destLength, codeUnitIndex,
                    context.i - codeUnitIndex)
            }

            /* use the UChar index codeUnitIndex instead of the code point index i */
            if (codeUnitIndex < context.destLength) {
                // Shift elements to make room for insertion
                context
                    .dest
                    .copyTo(context.dest, codeUnitIndex, codeUnitIndex + context.cpLength,
                        context.destLength - codeUnitIndex)
            }
            if (context.cpLength == 1) {
                /* BMP, insert one code unit */
                context.dest[codeUnitIndex] = Rune(context.n)
            } else {
                /* supplementary character, insert two code units */
                context.dest[codeUnitIndex] = getLeadSurrogate(Rune(context.n))
                context.dest[codeUnitIndex + 1] = getTrailSurrogate(Rune(context.n))
            }
        }
        context.destLength += context.cpLength
        context.i += 1
    }

    /**
     * Main decoding loop that processes encoded delta values.
     * @param context The decoding context
     * @throws Exception if input is malformed, contains invalid characters,
     *                  causes integer overflow, or contains invalid Unicode code points
     */
    private static func decodeMainLoop(context: PunycodeDecodeContext): Unit {
        while (context.inIndex < context.srcLength) {
            /*
             * in is the index of the next character to be consumed, and
             * destCPCount is the number of code points in the output array.
             *
             * Decode a generalized variable-length integer into delta,
             * which gets added to i.  The overflow checking is easier
             * if we increase i as we go, then subtract off its starting
             * value at the end to obtain delta.
             */
            context.oldi = context.i
            context.w = 1
            context.k = BASE
            while (true) {
                if (context.inIndex >= context.srcLength) {
                    throw Exception("Illegal char found")
                }

                context.digit = decodeDigit(Int64(UInt32(context.runes[context.inIndex])))
                context.inIndex += 1
                if (context.digit < 0) {
                    throw Exception("Invalid char found")
                }
                if (context.digit > (0x7fffffff - context.i) / context.w) {
                    /* integer overflow */
                    throw Exception("Illegal char found")
                }

                context.i += context.digit * context.w
                context.t = context.k - context.bias
                if (context.t < TMIN) {
                    context.t = TMIN
                } else if (context.k >= (context.bias + TMAX)) {
                    context.t = TMAX
                }
                if (context.digit < context.t) {
                    break
                }

                if (context.w > 0x7fffffff / (BASE - context.t)) {
                    /* integer overflow */
                    throw Exception("Illegal char found")
                }
                context.w *= (BASE - context.t)
                context.k += BASE
            }

            /*
             * Modification from sample code:
             * Increments destCPCount here,
             * where needed instead of in for() loop tail.
             */
            context.destCPCount += 1
            context.bias = adapt(context.i - context.oldi, context.destCPCount, (context.oldi == 0))

            if (context.i / context.destCPCount > (0x7fffffff - context.n)) {
                /* integer overflow */
                throw Exception("Illegal char found")
            }

            context.n += context.i / context.destCPCount
            context.i %= context.destCPCount

            if (context.n > 0x10ffff || isSurrogate(Rune(context.n))) {
                /* Unicode code point overflow */
                throw Exception("Illegal char found")
            }

            insertDecodedChar(context)
        }
    }

    /**
     * Converts Punycode to Unicode.
     * The Unicode string will be at most as long as the Punycode string.
     *
     * @param input The Punycode string to convert
     * @return The Unicode representation
     * @throws Exception if input is too long or contains invalid characters
     */
    public static func decode(input: String): String {
        let context = PunycodeDecodeContext(input)
        if (context.srcLength > DECODE_MAX_CHARS) {
            throw Exception("input too long: ${context.srcLength} characters")
        }

        decodeBasicCodePoints(context)

        /* Initialize the state: */
        context.n = INITIAL_N
        context.i = 0
        context.bias = INITIAL_BIAS
        context.firstSupplementaryIndex = 1000000000

        /*
         * Main decoding loop:
         * Start just after the last delimiter if any
         * basic code points were copied; start at the beginning otherwise.
         */
        context.inIndex = if (context.basicLength > 0) {
            context.basicLength + 1
        } else {
            0
        }

        decodeMainLoop(context)

        // Convert dest array to string
        for (index in 0..context.destLength) {
            context.output.append(context.dest[index])
        }
        return context.output.toString()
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
     * @throws Exception if parameters are invalid
     */
    private static func validateMoveParameters(start: Int64, limit: Int64, offset16: Int64, size: Int64, result: Int64): Unit {
        if (start < 0 || limit < start) {
            throw Exception("StringIndexOutOfBoundsException: ${start}")
        }
        if (limit > size) {
            throw Exception("StringIndexOutOfBoundsException: ${limit}")
        }
        if (offset16 < 0 || result > limit) {
            throw Exception("StringIndexOutOfBoundsException: ${offset16}")
        }
    }

    /**
     * @throws Exception if parameters are invalid
     */
    private static func moveForwardInCodePoints(context: PunycodeMoveCodePointOffset) {
        if (context.shift32 + context.result > context.size) {
            throw Exception("StringIndexOutOfBoundsException: ${context.result}")
        }
        context.count = context.shift32
        while (context.result < context.limit && context.count > 0) {
            let ch = context.source[context.result]
            if (isLeadSurrogate(ch) && (context.result + 1 < context.limit) && isTrailSurrogate(
                context.source[context.result + 1])) {
                context.result += 1
            }
            context.count -= 1
            context.result += 1
        }
    }

    /**
     * @throws Exception if parameters are invalid
     */
    private static func moveBackwardInCodePoints(context: PunycodeMoveCodePointOffset) {
        if (context.result + context.shift32 < context.start) {
            throw Exception("StringIndexOutOfBoundsException: ${context.result}")
        }
        context.count = -context.shift32
        while (context.count > 0) {
            context.result -= 1
            if (context.result < context.start) {
                break
            }
            let ch = context.source[context.result]
            if (isTrailSurrogate(ch) && context.result > context.start && isLeadSurrogate(
                context.source[context.result - 1])) {
                context.result -= 1
            }
            context.count -= 1
        }
    }

    /**
     * Shifts offset16 by the argument number of codepoints within a subarray.
     * @param source char array
     * @param start position of the subarray to be performed on
     * @param limit position of the subarray to be performed on
     * @param offset16 UTF16 position to shift relative to start
     * @param shift32 number of codepoints to shift
     * @return new shifted offset16 relative to start
     * @throws Exception if parameters are invalid, array bounds are exceeded,
     *                  or shift operation cannot be completed within bounds
     */
    public static func moveCodePointOffset(source: Array<Rune>, start: Int64, limit: Int64, offset16: Int64,
        shift32: Int64): Int64 {
        let context = PunycodeMoveCodePointOffset(source, start, limit, offset16, shift32)

        validateMoveParameters(start, limit, offset16, context.size, context.result)

        if (shift32 > 0) {
            moveForwardInCodePoints(context)
        } else {
            moveBackwardInCodePoints(context)
        }

        if (context.count != 0) {
            throw Exception("StringIndexOutOfBoundsException: ${shift32}")
        }

        context.result -= start
        return context.result
    }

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
