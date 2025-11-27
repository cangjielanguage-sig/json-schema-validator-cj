package jsonschemavalidator.utils

import std.unicode.UnicodeRuneExtension

public func toLowerCase(input: String): String {
    let result = StringBuilder()
    for (rune in input.runes()) {
        result.append(String(rune.toLowerCase()))
    }
    return result.toString()
}
