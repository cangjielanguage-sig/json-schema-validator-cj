package jsonschemavalidator

import std.unicode.UnicodeRuneExtension

extend String {
    
    public func toLowerCase(): String {
        let existingRunes = this.toRuneArray()
        let loweredRunes = Array<Rune>(existingRunes.size, { i => existingRunes[i].toLowerCase() })
        return String(loweredRunes)
    }
}