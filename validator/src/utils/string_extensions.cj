package jsonschemavalidator.utils

import std.collection.ArrayList
import std.unicode.UnicodeRuneExtension

public func toLowerCase(input: String): String {
    var runes = ArrayList<Rune>()
    for (rune in input.runes()) {
        runes.add(rune.toLowerCase())
    }
    return String(runes.toArray())
}
