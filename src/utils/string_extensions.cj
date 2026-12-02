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

class ReversedRuneIterator <: Iterator<Rune> {
    let data: Array<Byte>
    var pos: Int64

    init(raw: Array<Byte>) {
        this.data = raw
        this.pos = raw.size - 1
    }

    @OverflowWrapping
    public func next(): Option<Rune> {
        var idx = pos
        while (idx >= 0) {
            match (data.get(idx)) {
                case Option<Byte>.Some(b: Byte) =>
                    if ((b >> 6) != 0b10) {
                        let (rune, len) = Rune.fromUtf8(data, idx)
                        pos = idx - 1
                        return Some(rune)
                    }
                case Option<Byte>.None =>
                    pos = -1
                    return None
            }
            idx--
        }
        pos = -1
        return None
    }
}

public func reversedRunes(input: String): Iterator<Rune> {
    return unsafe { ReversedRuneIterator(input.rawData()) }
}
