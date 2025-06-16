package jsonschemavalidator.schema

/**
 * Punycode converter implementation based on RFC 3492.
 */
public class Punycode {
    private static let BASE: Int64 = 36
    private static let TMIN: Int64 = 1
    private static let TMAX: Int64 = 26
    private static let SKEW: Int64 = 38
    private static let DAMP: Int64 = 700
    private static let INITIAL_BIAS: Int64 = 72
    private static let INITIAL_N: Int64 = 128
    private static let DELIMITER: Rune = Rune(45)

    // Maximum input length limits
    private static let ENCODE_MAX_CODE_UNITS: Int64 = 1000
    private static let DECODE_MAX_CHARS: Int64 = 2000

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

        // If only ASCII — return as is
        let asciiRunes = input.toRuneArray()
        var onlyAscii = true
        var hasDigits = false
        for (i in 0..asciiRunes.size) {
            if (UInt32(asciiRunes[i]) > 0x7F) {
                onlyAscii = false
                break
            }
            if (asciiRunes[i] >= Rune(b'0') && asciiRunes[i] <= Rune(b'9')) {
                hasDigits = true
            }
        }
        if (onlyAscii) {
            return input
        }

        var delta: Int64 = 0
        var bias: Int64 = INITIAL_BIAS
        let output = StringBuilder()
        let runes = input.toRuneArray()

        // Handle basic code points
        for (i in 0..runes.size) {
            let c = runes[i]
            if (isBasic(c)) {
                output.append(String(c))
            }
        }

        let basicLength = output.size
        var handledCPCount = basicLength

        // Handle non-basic code points
        if (basicLength > 0) {
            output.append(String(DELIMITER))
        } else if (runes.size > 0) {
            // Add delimiter even if there are no basic code points
            output.append(String(DELIMITER))
        }

        var n: Int64 = INITIAL_N
        while (handledCPCount < runes.size) {
            // Find the next code point to encode
            var m: Int64 = 0x7fffffff
            for (i in 0..runes.size) {
                let c = runes[i]
                if (!isBasic(c) && Int64(UInt32(c)) >= n && Int64(UInt32(c)) < m) {
                    m = Int64(UInt32(c))
                }
            }

            delta = delta + (m - n) * (handledCPCount + 1)
            n = m

            for (i in 0..runes.size) {
                let c = runes[i]
                if (Int64(UInt32(c)) < n) {
                    delta = delta + 1
                } else if (Int64(UInt32(c)) == n) {
                    // Encode delta
                    var q = delta
                    var k = BASE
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
     * Converts a Punycode string to Unicode.
     * @param input The Punycode string to convert
     * @return The Unicode representation
     * @throws Exception if input is too long or contains invalid characters
     */
    public static func decode(input: String): String {
        if (input.size > DECODE_MAX_CHARS) {
            let msg = StringBuilder()
            msg.append("Input too long: ")
            msg.append(input.size.toString())
            msg.append(" characters")
            throw Exception(msg.toString())
        }

        if (input.size == 0) {
            return input
        }

        let runes = input.toRuneArray()
        let delimiterOpt = input.lastIndexOf("-")

        // Step 1: Handle basic code points
        var outputRunes: Array<Rune>
        if (delimiterOpt.isSome()) {
            let delimiter = delimiterOpt.getOrThrow()
            outputRunes = runes.slice(0, delimiter)

            // Validate basic code points
            for (i in 0..outputRunes.size) {
                if (!isBasic(outputRunes[i])) {
                    throw Exception("Invalid basic code point in input")
                }
            }
        } else {
            // No delimiter — no punycode section
            return input
        }

        // Step 2: Initialize state
        var n: Int64 = INITIAL_N
        var i: Int64 = 0
        var bias: Int64 = INITIAL_BIAS

        // Get punycode part (after last hyphen)
        var punycodeRunes: Array<Rune>
        if (delimiterOpt.getOrThrow() + 1 < runes.size) {
            let punycodeLength = runes.size - (delimiterOpt.getOrThrow() + 1)
            punycodeRunes = runes.slice(delimiterOpt.getOrThrow() + 1, punycodeLength)
        } else {
            punycodeRunes = Array<Rune>(0, {i => Rune(0)})
        }

        // Step 3: Main decoding loop
        var inIndex: Int64 = 0
        while (inIndex < punycodeRunes.size) {
            var oldi = i
            var w: Int64 = 1
            var k: Int64 = BASE

            while (true) {
                if (inIndex >= punycodeRunes.size) {
                    throw Exception("Invalid input")
                }

                let digit = charToDigit(punycodeRunes[inIndex])
                if (digit >= BASE) {
                    throw Exception("Invalid input character")
                }

                inIndex += 1

                if (digit > (Int64.Max - i) / w) {
                    throw Exception("Overflow")
                }

                i += digit * w

                let t = if (k <= bias + TMIN) {
                    TMIN
                } else if (k >= bias + TMAX) {
                    TMAX
                } else {
                    k - bias
                }

                if (digit < t) {
                    break
                }

                if (w > Int64.Max / (BASE - t)) {
                    throw Exception("Overflow")
                }

                w *= (BASE - t)
                k += BASE
            }

            let outLen = outputRunes.size
            bias = adapt(i - oldi, outLen + 1, oldi == 0)
            n += i / (outLen + 1)
            i %= (outLen + 1)

            // Insert new rune at position i
            let before = outputRunes.slice(0, i)
            let after = outputRunes.slice(i, outputRunes.size - i)
            let newRunes = Array<Rune>(before.size + 1 + after.size, {_ => Rune(0)})

            var idx = 0
            for (j in 0..before.size) {
                newRunes[idx] = before[j]
                idx += 1
            }

            newRunes[idx] = Rune(n)
            idx += 1

            for (j in 0..after.size) {
                newRunes[idx] = after[j]
                idx += 1
            }

            outputRunes = newRunes
            i += 1
        }

        return String(outputRunes)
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

    private static func charToDigit(c: Rune): Int64 {
        return if (c >= Rune(b'a') && c <= Rune(b'z')) {
            Int64(UInt32(c)) - Int64(UInt32(b'a'))
        } else if (c >= Rune(b'0') && c <= Rune(b'9')) {
            Int64(UInt32(c)) - Int64(UInt32(b'0')) + 26
        } else {
            BASE
        }
    }
}
