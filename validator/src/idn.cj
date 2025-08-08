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
    private static let DOT_RUNE = Rune(46)
    private static let IDEOGRAPHIC_FULL_STOP = Rune(0x3002)
    private static let FULLWIDTH_FULL_STOP = Rune(0xFF0E)
    private static let HALFWIDTH_IDEOGRAPHIC_FULL_STOP = Rune(0xFF61)

    /**
     * Translates a string from Unicode to ASCII Compatible Encoding (ACE),
     * as defined by the ToASCII operation of RFC 3490.
     *
     * ToASCII operation can fail. ToASCII fails if any step of it fails.
     * If ToASCII operation fails, an IllegalArgumentException will be thrown.
     * In this case, the input string should not be used in an internationalized domain name.
     *
     * A label is an individual part of a domain name. The original ToASCII operation,
     * as defined in RFC 3490, only operates on a single label. This method can handle
     * both label and entire domain name, by assuming that labels in a domain name are
     * always separated by dots. The following characters are recognized as dots:
     * \u002E (full stop), \u3002 (ideographic full stop), \uFF0E (fullwidth full stop),
     * and \uFF61 (halfwidth ideographic full stop). if dots are
     * used as label separators, this method also changes all of them to \u002E (full stop)
     * in output translated string.
     *
     * @param input     the string to be processed
     *
     * @return          the translated String
     *
     * @throws IllegalArgumentException   if the input string doesn't conform to RFC 3490 specification
     * @spec https://www.rfc-editor.org/info/rfc3490
     *      RFC 3490: Internationalizing Domain Names in Applications (IDNA)
     */
    public static func toASCII(input: String): String {
        if (isRootLabel(input)) {
            return "."
        }
        var p = 0
        var q = 0
        let out = StringBuilder()
        let runes = input.toRuneArray()
        while (p < runes.size) {
            q = searchDots(input, p)
            out.append(toASCIIInternal(String(runes[p..q])))
            if (q != runes.size) {
                // has more labels, or keep the trailing dot as at present
                out.append(".")
            }
            p = q + 1
        }
        return out.toString()
    }

    /**
     * Translates a string from ASCII Compatible Encoding (ACE) to Unicode,
     * as defined by the ToUnicode operation of RFC 3490.
     *
     * ToUnicode never fails. In case of any error, the input string is returned unmodified.
     *
     * A label is an individual part of a domain name. The original ToUnicode operation,
     * as defined in RFC 3490, only operates on a single label. This method can handle
     * both label and entire domain name, by assuming that labels in a domain name are
     * always separated by dots. The following characters are recognized as dots:
     * \u002E (full stop), \u3002 (ideographic full stop), \uFF0E (fullwidth full stop),
     * and \uFF61 (halfwidth ideographic full stop).
     *
     * @param input     the string to be processed
     *
     * @return          the translated String
     * @spec https://www.rfc-editor.org/info/rfc3490
     *      RFC 3490: Internationalizing Domain Names in Applications (IDNA)
     */
    public static func toUnicode(input: String): String {
        if (isRootLabel(input)) {
            return "."
        }
        var p = 0
        var q = 0
        let out = StringBuilder()
        let runes = input.toRuneArray()
        while (p < runes.size) {
            q = searchDots(input, p)
            out.append(toUnicodeInternal(String(runes[p..q])))
            if (q != runes.size) {
                // has more labels, or keep the trailing dot as at present
                out.append(".")
            }
            p = q + 1
        }
        return out.toString()
    }

    private static func toASCIIInternal(label: String): String {
        var dest = try {
            NamePrep.prepare(label)
        } catch (e: Exception) {
            throw IllegalArgumentException("Failed to prepare string: " + e.toString())
        }

        if (!isAllASCII(dest)) {
            if (!startsWithACEPrefix(dest)) {
                try {
                    dest = Punycode.encode(dest)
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
            // Code below run only if STD-3 ASCII rules applied. By default it is false
            // for (i in 0..runes.size) {
            //     if (isNonLDHAsciiCodePoint(runes[i])) {
            //         throw IllegalArgumentException("Contains non-LDH ASCII characters")
            //     }
            // }
            // let firstRune = runes[0]
            // let lastRune = runes[runes.size - 1]
            // let hyphenRune = Rune(45)
            // if (firstRune == hyphenRune || lastRune == hyphenRune) {
            //     throw IllegalArgumentException("Has leading or trailing hyphen")
            // }
        }

        if (dest.size > MAX_LABEL_LENGTH) {
            throw IllegalArgumentException("The label in the input is too long")
        }
        return dest
    }

    private static func toUnicodeInternal(label: String): String {
        let isASCII = isAllASCII(label)

        let dest = if (!isASCII) {
            try {
                NamePrep.prepare(label)
            } catch (e: Exception) {
                // Return input if any step fails
                return label
            }
        } else {
            label
        }

        if (startsWithACEPrefix(dest)) {
            let runes = dest.toRuneArray()
            let temp = dest[ACE_PREFIX_LENGTH..runes.size]
            try {
                let decodeOut = Punycode.decode(temp)
                let toASCIIOut = toASCII(decodeOut)
                if (dest == toASCIIOut) {
                    return decodeOut
                }
            } catch (e: Exception) {
                // Return input if any step fails
                return String(runes)
            }
        }

        return dest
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
        return c == DOT_RUNE || c == IDEOGRAPHIC_FULL_STOP || c == FULLWIDTH_FULL_STOP || c ==
            HALFWIDTH_IDEOGRAPHIC_FULL_STOP
    }
}
