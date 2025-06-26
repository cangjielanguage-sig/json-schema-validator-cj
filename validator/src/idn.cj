package jsonschemavalidator

public class IDN {
    /**
     * Flag to allow processing of unassigned code points
     */
    public static let ALLOW_UNASSIGNED: Int = 0x01

    /**
     * Flag to turn on the check against STD-3 ASCII rules
     */
    public static let USE_STD3_ASCII_RULES: Int = 0x02

    // ACE Prefix is "xn--"
    private static let ACE_PREFIX: String = "xn--"
    private static let ACE_PREFIX_LENGTH: Int = ACE_PREFIX.size
    private static let MAX_LABEL_LENGTH: Int = 63

    /**
     * Translates a string from Unicode to ASCII Compatible Encoding (ACE),
     * as defined by the ToASCII operation of RFC 3490.
     */
    public static func toASCII(input: String): String {
        let runes = input.toRuneArray()
        var p = 0
        let out = StringBuilder()

        if (runes.size == 1 && isLabelSeparator(runes[0])) {
            return "."
        }

        while (p < runes.size) {
            var q = p
            while (q < runes.size && !isLabelSeparator(runes[q])) {
                q += 1
            }

            if (q == p) {
                p = q + 1
                continue
            }

            let label = String(runes.slice(p, q - p))
            out.append(toASCIIInternal(label))

            if (q < runes.size) {
                out.append(".")
            }

            p = q + 1
        }

        return out.toString()
    }

    /**
     * Translates a string from ASCII Compatible Encoding (ACE) to Unicode,
     * as defined by the ToUnicode operation of RFC 3490.
     */
    public static func toUnicode(input: String): String {
        let runes = input.toRuneArray()
        var p = 0
        let out = StringBuilder()

        if (runes.size == 1 && isLabelSeparator(runes[0])) {
            return "."
        }

        while (p < runes.size) {
            var q = p
            while (q < runes.size && !isLabelSeparator(runes[q])) {
                q += 1
            }

            if (q == p) {
                p = q + 1
                continue
            }

            let label = String(runes.slice(p, q))
            out.append(toUnicodeInternal(label))

            if (q < runes.size) {
                out.append(".")
            }

            p = q + 1
        }

        return out.toString()
    }

    private static func toASCIIInternal(label: String): String {
        var dest: String
        try {
            dest = NamePrep.prepare(label)
        } catch (e: Exception) {
            throw IllegalArgumentException("Failed to prepare string: " + e.toString())
        }

        if (!isAllASCII(dest)) {
            if (!startsWithACEPrefix(dest)) {
                try {
                    dest = Punycode.encode(dest)
                    // TODO: Kindly ask Damir to investigate issue with extra "-" in Punycoded strings
                    dest = dest.toAsciiLower().removePrefix("-")
                    dest = ACE_PREFIX + dest
                } catch (e: Exception) {
                    throw IllegalArgumentException("Failed to encode with Punycode")
                }
            } else {
                throw IllegalArgumentException("The input starts with the ACE Prefix")
            }
        } else {
            let runes = dest.toRuneArray()
            if (runes.size == 0) {
                return dest
            }
            for (i in 0..runes.size) {
                if (isNonLDHAsciiCodePoint(runes[i])) {
                    throw IllegalArgumentException("Contains non-LDH ASCII characters")
                }
            }
            let firstRune = runes[0]
            let lastRune = runes[runes.size - 1]
            let hyphenRune = Rune(45)
            if (firstRune == hyphenRune || lastRune == hyphenRune) {
                throw IllegalArgumentException("Has leading or trailing hyphen")
            }
        }

        if (dest.size > MAX_LABEL_LENGTH) {
            throw IllegalArgumentException("The label in the input is too long")
        }
        return dest
    }

    private static func toUnicodeInternal(label: String): String {
        let isASCII = isAllASCII(label)
        var dest: String

        if (!isASCII) {
            try {
                dest = NamePrep.prepare(label)
            } catch (e: Exception) {
                // Return input if any step fails
                return label
            }
        } else {
            dest = label
        }

        if (startsWithACEPrefix(dest)) {
            let runes = dest.toRuneArray()
            let temp = String(runes.slice(ACE_PREFIX_LENGTH, runes.size))
            try {
                let decodeOut = Punycode.decode(temp)
                let toASCIIOut = toASCII(decodeOut)
                if (dest == toASCIIOut) {
                    return decodeOut
                }
            } catch (e: Exception) {
                // Return input if any step fails
                return label
            }
        }

        return label
    }

    private static func isNonLDHAsciiCodePoint(ch: Rune): Bool {
        let code = UInt32(ch)
        return (0x0000 <= code && code <= 0x002C) || (0x002E <= code && code <= 0x002F) || (0x003A <= code && code <=
            0x0040) || (0x005B <= code && code <= 0x0060) || (0x007B <= code && code <= 0x007F)
    }

    private static func startsWithACEPrefix(input: String): Bool {
        return input.toAsciiLower().startsWith(ACE_PREFIX)
    }

    //
    // to check if a string only contains US-ASCII code point
    //
    public static func isAllASCII(input: String): Bool {
        let runes = input.toRuneArray()
        for (i in 0..runes.size) {
            if (!runes[i].isAscii()) {
                return false
            }
        }
        return true
    }

    //
    // search dots in a string and return the index of that character;
    // or if there is no dots, return the length of input string
    // dots might be: \u002E (full stop), \u3002 (ideographic full stop), \uFF0E (fullwidth full stop),
    // and \uFF61 (halfwidth ideographic full stop).
    //
    private static func searchDots(input: String, start: Int): Int {
        let ra = input.toRuneArray()
        for (i in start..ra.size) {
            if (isLabelSeparator(ra[i])) {
                return i
            }
        }
        return ra.size
    }

    //
    // to check if a string is a root label, ".".
    //
    private static func isRootLabel(s: String): Bool {
        return s.size == 1 && isLabelSeparator(s.toRuneArray()[0])
    }

    //
    // to check if a character is a label separator, i.e. a dot character.
    //
    private static func isLabelSeparator(c: Rune): Bool {
        let dotRune = Rune(46)
        let ideographicFullStop = Rune(0x3002)
        let fullwidthFullStop = Rune(0xFF0E)
        let halfwidthIdeographicFullStop = Rune(0xFF61)
        return c == dotRune || c == ideographicFullStop || c == fullwidthFullStop || c == halfwidthIdeographicFullStop
    }
}
