package stdxlocal.encoding.json

// @FastNative
// foreign func memcpy_s(dest: CPointer<UInt8>, destMax: UIntNative, src: CPointer<UInt8>, count: UIntNative): Int32

let BOOL_TRUE_STRING = "true".toArray()
let BOOL_FALSE_STRING = "false".toArray()
let NULL_STRING = "null".toArray()
let HEX_ESCAPE_CHARS: Array<Byte> = [b'0', b'1', b'2', b'3', b'4', b'5', b'6', b'7', b'8', b'9', b'a', b'b', b'c', b'd', b'e', b'f']
const MIN_CAPACITY = 16
const BLANK: Byte = ' '

// Maximum JSON nesting depth allowed during serialization. Serialization
// recurses per value nesting level; programmatically built values can be
// arbitrarily deep, so the cap converts a stack overflow crash into a
// regular JsonException.
const MAX_JSON_WRITE_DEPTH: Int64 = 1000

/*
 * This is a stringbuilder customized for json serialization.
 * Compared with stringbuilder, it has the following optimization points:
 *  1. Constructor with capacity, and func asumecapacity(jv: JsonVaule) is used to
 *     estimate the capacity in advance. Although this is not accurate,
 *     it can reduce a large amount of memory application and copy during
 *     long jsonvalue serialization.
 *  2. The cache(_buffer) is initialized with blank character. when adding blanks,
 *     only need to move the pointer.
 *  3. append(str: String), faster then StringBuilder.
 *  4. func removetail(), faster then StringBuilder.
 */
class WriteBuffer {
    private var _buffer: Array<Byte>
    private var _size: Int64 = 0

    /*
     * buff must be filled with blank
     */
    init(capacity: Int64) {
        let cap = if (capacity > MIN_CAPACITY) {
            capacity
        } else {
            MIN_CAPACITY
        }
        _buffer = Array<Byte>(cap, repeat: BLANK)
    }

    prop size: Int64 {
        get() {
            return _size
        }
    }

    /*
     * buff must be filled with blank
     */
    func checkAndExpend(addition: Int64): Unit {
        let minCapacity = _size + addition
        let oldCapacity: Int64 = _buffer.size
        if (minCapacity < oldCapacity) {
            return
        }

        var newCapacity: Int64 = oldCapacity + (oldCapacity >> 1)
        if (newCapacity < minCapacity) {
            newCapacity = minCapacity
        }
        let newArr: Array<Byte> = Array<Byte>(newCapacity, repeat: BLANK)
        _buffer.copyTo(newArr, 0, 0, _size)
        _buffer = newArr
    }

    func append(arr: Array<Byte>): WriteBuffer {
        checkAndExpend(arr.size)

        if (arr.size < 32) {
            for (index in 0..arr.size) {
                _buffer[_size] = arr[index]
                _size++
            }
        } else {
            arr.copyTo(_buffer, 0, _size, arr.size)
            _size += arr.size
        }
        return this
    }

    func append(str: String): WriteBuffer {
        append(unsafe { str.rawData() })
        return this
    }

    func append(byte: Byte): WriteBuffer {
        checkAndExpend(1)
        _buffer[_size] = byte
        _size++
        return this
    }

    func append(n: Int64): WriteBuffer {
        checkAndExpend(22)
        // unsafe {
        //     let buff = acquireArrayRawData<Byte>(_buffer)
        //     let len = CJ_JSON_WriteBufferAppendInt(buff.pointer + _size, n)
        //     releaseArrayRawData(buff)
        //     _size += len
        // }
        return append(n.toString())
    }

    func append(fl: Float64): WriteBuffer {
        // unsafe {
        //     let p: CPointer<UInt8> = CJ_CORE_Float64ToCPointer(fl)
        //     if (p.isNull()) {
        //         return this
        //     }
        //     let cpSize = Int64(strlen(p))
        //     checkAndExpend(cpSize)
        //     let dest = acquireArrayRawData(_buffer)
        //     memcpy_s(dest.pointer + _size, UIntNative(_buffer.size - _size), p, UIntNative(cpSize))
        //     releaseArrayRawData(dest)
        //     LibC.free(p)
        //     _size += cpSize
        // }

        // // the result of CJ_CORE_Float64ToCPointer have at least 6 decimal points
        // // there is no out-of-bounds risk
        // while (_buffer[_size - 1] == b'0') {
        //     _size--
        // }
        // if (_buffer[_size - 1] == b'.') {
        //     _size--
        // }
        return append(fl.toString())
    }

    func append(b: Bool): WriteBuffer {
        if (b) {
            append(BOOL_TRUE_STRING)
        } else {
            append(BOOL_FALSE_STRING)
        }
    }

    func appendBlank(n: Int64): WriteBuffer {
        checkAndExpend(n)
        _size += n
        return this
    }

    func removetail(): WriteBuffer {
        if (_size > 0) {
            _size--
        }
        return this
    }

    func appendEscape(str: String) {
        let bytes = unsafe { str.rawData() }
        var escapenum = 0
        for (b in bytes) {
            if (b == 0x22 || b == 0x5C || b < 0x20) {
                escapenum += 1
            }
        }

        if (escapenum == 0) {
            append(str)
            return this
        }
        // Pure-Cangjie escaping: quotes, backslashes and control characters
        // (including \b \f \n \r \t) must be escaped so the serialized output
        // is well-formed JSON. Multi-byte UTF-8 bytes are all >= 0x80 and
        // pass through unchanged.
        checkAndExpend(bytes.size + escapenum * 5)
        for (b in bytes) {
            if (b == 0x22) {
                append(b'\\').append(b'"')
            } else if (b == 0x5C) {
                append(b'\\').append(b'\\')
            } else if (b == 0x08) {
                append(b'\\').append(b'b')
            } else if (b == 0x09) {
                append(b'\\').append(b't')
            } else if (b == 0x0A) {
                append(b'\\').append(b'n')
            } else if (b == 0x0C) {
                append(b'\\').append(b'f')
            } else if (b == 0x0D) {
                append(b'\\').append(b'r')
            } else if (b < 0x20) {
                append(b'\\').append(b'u').append(b'0').append(b'0')
                append(HEX_ESCAPE_CHARS[Int64((b >> 4) & 0x0F)])
                append(HEX_ESCAPE_CHARS[Int64(b & 0x0F)])
            } else {
                append(b)
            }
        }
        return this
    }

    func getAndClear(): Array<Byte> {
        let ret = _buffer[0.._size]
        _buffer = Array<Byte>(0, repeat: BLANK)
        _size = 0
        return ret
    }
}

func jsonWriteWithoutFormat(json: JsonValue, buff: WriteBuffer, depth: Int64): Unit {
    if (depth > MAX_JSON_WRITE_DEPTH) {
        throw JsonException("the json value exceeds the maximum serialization depth of ${MAX_JSON_WRITE_DEPTH}")
    }
    match (json) {
        case jo: JsonObject =>
            if (jo.size() == 0) {
                buff.append("{}".toArray())
                return
            }
            buff.append(b'{')
            for ((strKey, jv) in jo.getFields()) {
                buff.append(b'\"').appendEscape(strKey.value).append("\":".toArray())
                jsonWriteWithoutFormat(jv, buff, depth + 1)
                buff.append(b',')
            }
            buff.removetail()
            buff.append(b'}')
        case ja: JsonArray =>
            if (ja.size() == 0) {
                buff.append("[]".toArray())
                return
            }
            buff.append(b'[')
            for (item in ja.getItems()) {
                jsonWriteWithoutFormat(item, buff, depth + 1)
                buff.append(b',')
            }
            buff.removetail()
            buff.append(b']')
        case js: JsonString => buff.append(b'\"').appendEscape(js.getValue()).append(b'\"')
        case jb: JsonBool => buff.append(jb.getValue())
        case ji: JsonInt => buff.append(ji.getValue())
        case jf: JsonFloat => buff.append(jf.getValue())
        case _ => buff.append(NULL_STRING)
    }
}

func jsonWriteObject(json: JsonObject, buff: WriteBuffer, depth: Int64, nesting: Int64, bracketInNewLine: Bool,
    indent: String): Unit {
    // `nesting` counts real value recursion (the stack-overflow guard);
    // `depth` is only the indentation level and is independent of it.
    if (nesting > MAX_JSON_WRITE_DEPTH) {
        throw JsonException("the json value exceeds the maximum serialization depth of ${MAX_JSON_WRITE_DEPTH}")
    }
    if (bracketInNewLine) {
        for (_ in 0..depth) {
            buff.append(indent)
        }
    }

    if (json.size() == 0) {
        buff.append("{}".toArray())
        return
    }

    buff.append(b'{')
    let new_depth = depth + 1
    for ((key, jv) in json.getFields()) {
        buff.append(b'\n')
        for (_ in 0..new_depth) {
            buff.append(indent)
        }
        buff.append(b'\"').appendEscape(key.value).append(b'\"').append(b':').appendBlank(1)
        match (jv) {
            case jo: JsonObject => jsonWriteObject(jo, buff, new_depth, nesting + 1, false, indent)
            case ja: JsonArray => jsonWriteArray(ja, buff, new_depth, nesting + 1, false, indent)
            case _ => jsonWriteWithoutFormat(jv, buff, nesting + 1)
        }
        buff.append(b',')
    }
    buff.removetail()
    buff.append(b'\n')
    for (_ in 0..depth) {
        buff.append(indent)
    }
    buff.append(b'}')
}

func jsonWriteArray(json: JsonArray, buff: WriteBuffer, depth: Int64, nesting: Int64, bracketInNewLine: Bool,
    indent: String): Unit {
    // `nesting` counts real value recursion (the stack-overflow guard);
    // `depth` is only the indentation level and is independent of it.
    if (nesting > MAX_JSON_WRITE_DEPTH) {
        throw JsonException("the json value exceeds the maximum serialization depth of ${MAX_JSON_WRITE_DEPTH}")
    }
    if (bracketInNewLine) {
        for (_ in 0..depth) {
            buff.append(indent)
        }
    }

    if (json.size() == 0) {
        buff.append("[]".toArray())
        return
    }

    buff.append(b'[')
    let new_depth = depth + 1
    for (v in json.getItems()) {
        buff.append(b'\n')
        for (_ in 0..new_depth) {
            buff.append(indent)
        }
        match (v) {
            case jo: JsonObject => jsonWriteObject(jo, buff, new_depth, nesting + 1, false, indent)
            case ja: JsonArray => jsonWriteArray(ja, buff, new_depth, nesting + 1, false, indent)
            case _ => jsonWriteWithoutFormat(v, buff, nesting + 1)
        }
        buff.append(b',')
    }
    buff.removetail()
    buff.append(b'\n')
    for (_ in 0..depth) {
        buff.append(indent)
    }
    buff.append(b']')
}

func asumecapacity(json: JsonValue): Int64 {
    return asumecapacityAtDepth(json, 0)
}

func asumecapacityAtDepth(json: JsonValue, depth: Int64): Int64 {
    // Capacity hint only: subtrees past the serialization depth cap are never
    // written (jsonWriteObject/jsonWriteArray throw first), so stop descending
    // here instead of risking an unbounded recursion stack overflow on deep
    // programmatically built values (SEC-H1: parse-depth capping does not
    // apply to JsonValue trees assembled through the public builder API).
    if (depth > MAX_JSON_WRITE_DEPTH) {
        return 0
    }
    match (json) {
        case jo: JsonObject =>
            var sum = 2
            for ((k, v) in jo.getFields()) {
                sum = sum + k.value.size + 4 // + "key": value,
                sum += asumecapacityAtDepth(v, depth + 1)
            }
            return sum
        case ja: JsonArray =>
            var sum = 2
            for (v in ja.getItems()) {
                sum = sum + asumecapacityAtDepth(v, depth + 1) + 1
            }
            return sum
        case js: JsonString => return js.value.size + 2 // "value"
        case _: JsonBool => return 5 // max of "false" and "true"
        case _: JsonInt => return 22 // max len is 22
        case _: JsonFloat => return 200 // not precision
        case _ => return 4 // len of "null" is 4
    }
}
