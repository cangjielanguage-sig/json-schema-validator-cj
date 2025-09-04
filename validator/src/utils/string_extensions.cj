package jsonschemavalidator.utils

import std.unicode.UnicodeRuneExtension

public func toLowerCase(input: String): String {
    let existingRunes = input.toRuneArray()
    let loweredRunes = Array<Rune>(existingRunes.size, {i => existingRunes[i].toLowerCase()})
    return String(loweredRunes)
}
