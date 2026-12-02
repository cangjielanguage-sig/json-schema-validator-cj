package jsonschemavalidator.utils

public class IDN {
    /**
     * Flag to allow processing of unassigned code points
     */
    public static const ALLOW_UNASSIGNED: Int = 0x01

    /**
     * Flag to turn on the check against STD-3 ASCII rules
     */
    public static const USE_STD3_ASCII_RULES: Int = 0x02

    // ACE Prefix is "xn--"
    private static const ACE_PREFIX = "xn--"
    private static let ACE_PREFIX_LENGTH: Int = ACE_PREFIX.size
    private static const MAX_LABEL_LENGTH: Int = 63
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
     * @spec RFC 3490: Internationalizing Domain Names in Applications (IDNA)
     */
    // cjlint-ignore -start !G.OTH.03
    // https://www.rfc-editor.org/info/rfc3490
    // cjlint-ignore -end !G.OTH.03
    public static func toASCII(input: String): String {
        if (isRootLabel(input)) {
            return "."
        }
        var p = 0
        // cjlint-ignore -start !G.VAR.02
        var q = 0
        // cjlint-ignore -end !G.VAR.02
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
     * @spec RFC 3490: Internationalizing Domain Names in Applications (IDNA)
     */
    // cjlint-ignore -start !G.OTH.03
    // https://www.rfc-editor.org/info/rfc3490
    // cjlint-ignore -end !G.OTH.03
    public static func toUnicode(input: String): String {
        if (isRootLabel(input)) {
            return "."
        }
        var p = 0
        // cjlint-ignore -start !G.VAR.02
        var q = 0
        // cjlint-ignore -end !G.VAR.02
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

    /**
     * @throws IllegalArgumentException if the input label is invalid per RFC 3490 or encoding fails
     */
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
                } catch (_: Exception) {
                    throw IllegalArgumentException("Failed to encode with Punycode")
                }
            } else {
                throw IllegalArgumentException("The input starts with the ACE Prefix")
            }
        } else {
            if (dest.isEmpty()) {
                return dest
            }
        }

        if (dest.size > MAX_LABEL_LENGTH) {
            throw IllegalArgumentException("The label in the input is too long")
        }
        return dest
    }

    /**
     * Converts a single label from ACE to Unicode. Never throws and returns input on error.
     */
    private static func toUnicodeInternal(label: String): String {
        let isASCII = isAllASCII(label)

        let dest = if (!isASCII) {
            try {
                NamePrep.prepare(label)
            } catch (_: Exception) {
                // Return input if any step fails
                return label
            }
        } else {
            label
        }

        if (startsWithACEPrefix(dest)) {
            // cjlint-ignore -start !G.VAR.02
            let temp = dest[ACE_PREFIX_LENGTH..dest.size]
            // cjlint-ignore -end !G.VAR.02
            try {
                let decodeOut = Punycode.decode(temp)
                let toASCIIOut = toASCII(decodeOut)
                if (dest == toASCIIOut) {
                    return decodeOut
                }
            } catch (_: Exception) {
                // Return input if any step fails
                return dest
            }
        }

        return dest
    }

    private static func startsWithACEPrefix(input: String): Bool {
        return input.toAsciiLower().startsWith(ACE_PREFIX)
    }

    //
    // to check if a string only contains US-ASCII code point
    //
    public static func isAllASCII(input: String): Bool {
        for (rune in input.runes()) {
            if (!rune.isAscii()) {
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
        var index = 0
        for (rune in input.runes()) {
            if (index >= start && isLabelSeparator(rune)) { // cjlint-ignore !G.EXP.03 pure predicate, no side effect
                return index
            }
            index++
        }
        return index
    }

    //
    // to check if a string is a root label, ".".
    //
    private static func isRootLabel(s: String): Bool {
        match (s.runes().first()) {
            case Option<Rune>.Some(rune) => return s.size == 1 && isLabelSeparator(rune) // cjlint-ignore !G.EXP.03 pure predicate, no side effect
            case Option<Rune>.None => return false
        }
    }

    //
    // to check if a character is a label separator, i.e. a dot character.
    //
    private static func isLabelSeparator(c: Rune): Bool {
        return c == DOT_RUNE || c == IDEOGRAPHIC_FULL_STOP || c == FULLWIDTH_FULL_STOP || c ==
            HALFWIDTH_IDEOGRAPHIC_FULL_STOP
    }
}
