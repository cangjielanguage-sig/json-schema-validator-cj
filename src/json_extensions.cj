package jsonschemavalidator

import stdxlocal.encoding.json.{JsonArray, JsonBool, JsonFloat, JsonInt, JsonKind, JsonNull, JsonObject, JsonString, 
    JsonValue}
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager
import std.collection.map
import std.collection.HashMap
import std.convert.Parsable
import std.math.numeric.Decimal
import std.math.floor

extend JsonKind {
    public func toString(): String {
        return match (this) {
            case JsonKind.JsString => "JsString"
            case JsonKind.JsInt => "JsInt"
            case JsonKind.JsFloat => "JsFloat"
            case JsonKind.JsBool => "JsBool"
            case JsonKind.JsNull => "JsNull"
            case JsonKind.JsArray => "JsArray"
            case JsonKind.JsObject => "JsObject"
        }
    }

    // cjlint-ignore -start !G.OPR.01
    public operator func ==(right: JsonKind) {
        return this.toString() == right.toString()
    }

    public operator func !=(right: JsonKind) {
        return this.toString() != right.toString()
    }
    // cjlint-ignore -end !G.OPR.01
}

extend Option<JsonValue> {
    public func tryAsString(): Option<String> {
        if (let Some(object) <- this) {
            match (object.kind()) {
                case JsonKind.JsString => return object.asString().getValue()
                case _ => return Option<String>.None
            }
        }
        return Option<String>.None
    }

    public func tryAsObject(): Option<JsonObject> {
        if (let Some(object) <- this) {
            match (object.kind()) {
                case JsonKind.JsObject => return object.asObject()
                case _ => return Option<JsonObject>.None
            }
        }
        return Option<JsonObject>.None
    }

    public func tryAsInt(): Option<Int64> {
        if (let Some(object) <- this) {
            match (object.kind()) {
                case JsonKind.JsInt => return object.asInt().getValue()
                case _ => return Option<Int64>.None
            }
        }
        return Option<Int64>.None
    }

    public func tryAsDecimal(): Option<Decimal> {
        if (let Some(object) <- this) {
            match (object.kind()) {
                case JsonKind.JsInt => Decimal(object.asInt().getValue())
                case JsonKind.JsFloat => Decimal(object.asFloat().getValue())
                case _ => Option<Decimal>.None
            }
        } else {
            Option<Decimal>.None
        }
    }

    public func tryAsBool(): Option<Bool> {
        if (let Some(object) <- this) {
            match (object.kind()) {
                case JsonKind.JsBool => return object.asBool().getValue()
                case _ => return Option<Bool>.None
            }
        }
        return Option<Bool>.None
    }

    public func tryNestedField(field: String): Option<JsonValue> {
        if (let Some(object) <- this) {
            match (object.kind()) {
                case JsonKind.JsObject => return object.asObject().get(StringCacheManager.intern(field))
                case _ => return Option<JsonValue>.None
            }
        }
        return Option<JsonValue>.None
    }

    public func tryNestedField(field: FCMPString): Option<JsonValue> {
        if (let Some(object) <- this) {
            match (object.kind()) {
                case JsonKind.JsObject => return object.asObject().get(field)
                case _ => return Option<JsonValue>.None
            }
        }
        return Option<JsonValue>.None
    }

    public func tryAsNull(): Option<JsonNull> {
        if (let Some(object) <- this) {
            match (object.kind()) {
                case JsonKind.JsNull => return object.asNull()
                case _ => return Option<JsonNull>.None
            }
        }
        return Option<JsonNull>.None
    }

    public func isNumericIntValue(): Bool {
        if (let Some(object) <- this) {
            return object.isNumericIntValue()
        }
        return false
    }
}

extend JsonValue {
    public func tryObjectFields(block: (FCMPString, JsonValue) -> Unit): Unit {
        match (kind()) {
            case JsonKind.JsObject =>
                let fields = asObject().getFields()
                if (fields.isEmpty()) {
                    return
                }
                for ((fieldName, fieldValue) in fields) {
                    block(fieldName, fieldValue)
                }
            case _ => ()
        }
    }

    public func tryAsString(): Option<String> {
        Option<JsonValue>.Some(this).tryAsString()
    }

    public func tryStringField(field: String): Option<String> {
        match (kind()) {
            case JsonKind.JsObject => asObject().get(StringCacheManager.intern(field)).tryAsString()
            case _ => return Option<String>.None
        }
    }

    public func tryStringField(field: FCMPString): Option<String> {
        match (kind()) {
            case JsonKind.JsObject => asObject().get(field).tryAsString()
            case _ => return Option<String>.None
        }
    }

    public func tryAsObject(): Option<JsonObject> {
        Option<JsonValue>.Some(this).tryAsObject()
    }

    public func tryObjectField(field: String): Option<JsonObject> {
        match (kind()) {
            case JsonKind.JsObject => asObject().get(StringCacheManager.intern(field)).tryAsObject()
            case _ => return Option<JsonObject>.None
        }
    }

    public func tryObjectField(field: FCMPString): Option<JsonObject> {
        match (kind()) {
            case JsonKind.JsObject => asObject().get(field).tryAsObject()
            case _ => return Option<JsonObject>.None
        }
    }

    public func tryNullField(field: String): Option<JsonNull> {
        match (kind()) {
            case JsonKind.JsNull => asObject().get(StringCacheManager.intern(field)).tryAsNull()
            case _ => return Option<JsonNull>.None
        }
    }

    public func tryNullField(field: FCMPString): Option<JsonNull> {
        match (kind()) {
            case JsonKind.JsNull => asObject().get(field).tryAsNull()
            case _ => return Option<JsonNull>.None
        }
    }

    public func tryAsInt(): Option<Int64> {
        Option<JsonValue>.Some(this).tryAsInt()
    }

    public func tryAsDecimal(): Option<Decimal> {
        Option<JsonValue>.Some(this).tryAsDecimal()
    }

    public func castNumericAsInt(): ?Int64 {
        if (this.isJsInt()) {
            return this.asInt().getValue()
        } else if (this.isJsFloat()) {
            return Int64(this.asFloat().getValue())
        } else {
            return Option<Int64>.None
        }
    }

    public func tryAsFloat(): Option<Float64> {
        return match (this.kind()) {
            case JsonKind.JsFloat => this.asFloat().getValue()
            case _ => Option<Float64>.None
        }
    }

    public func tryCastNumericAsIntField(field: String): Option<Int64> {
        match (kind()) {
            case JsonKind.JsObject =>
                if (let Some(fieldObj) <- asObject().get(StringCacheManager.intern(field))) {
                    return fieldObj.castNumericAsInt()
                } else {
                    return Option<Int64>.None
                }
            case _ => return Option<Int64>.None
        }
    }

    public func tryCastNumericAsIntField(field: FCMPString): Option<Int64> {
        match (kind()) {
            case JsonKind.JsObject =>
                if (let Some(fieldObj) <- asObject().get(field)) {
                    return fieldObj.castNumericAsInt()
                } else {
                    return Option<Int64>.None
                }
            case _ => return Option<Int64>.None
        }
    }

    public func tryIntField(field: String): Option<Int64> {
        match (kind()) {
            case JsonKind.JsObject => asObject().get(StringCacheManager.intern(field)).tryAsInt()
            case _ => return Option<Int64>.None
        }
    }

    public func tryIntField(field: FCMPString): Option<Int64> {
        match (kind()) {
            case JsonKind.JsObject => asObject().get(field).tryAsInt()
            case _ => return Option<Int64>.None
        }
    }

    public func tryAsBool(): Option<Bool> {
        Option<JsonValue>.Some(this).tryAsBool()
    }

    public func tryBoolField(field: String): Option<Bool> {
        match (kind()) {
            case JsonKind.JsObject => asObject().get(StringCacheManager.intern(field)).tryAsBool()
            case _ => return Option<Bool>.None
        }
    }

    public func tryBoolField(field: FCMPString): Option<Bool> {
        match (kind()) {
            case JsonKind.JsObject => asObject().get(field).tryAsBool()
            case _ => return Option<Bool>.None
        }
    }

    public func tryNestedField(field: String): ?JsonValue {
        match (kind()) {
            case JsonKind.JsObject => asObject().get(StringCacheManager.intern(field))
            case _ => return Option<JsonValue>.None
        }
    }

    public func tryNestedField(field: FCMPString): ?JsonValue {
        match (kind()) {
            case JsonKind.JsObject => asObject().get(field)
            case _ => return Option<JsonValue>.None
        }
    }

    /**
     * Attempts to retrieve a nested value from a JSON structure using a JsonNodePath and index.
     * This method handles both array and object access patterns.
     *
     * @param path the JsonNodePath containing the path elements
     * @param index the index within the path to access
     * @return Some(JsonValue) if the value exists and can be accessed, None otherwise
     */
    public func tryNestedValueByIndex(path: JsonNodePath, index: Int): ?JsonValue {
        // Disable linter issue G.EXP.03: "Right operand '...' include side effect"
        // Splitting && operation to two "if" opeartions reduces code readability.
        if (this.isJsArray() && path.isElementArrayIndex(index)) { // cjlint-ignore !G.EXP.03
            return this.asArray().get(Int64.parse(path.getElement(index).value))
        } else {
            return this.asObject().get(path.getElement(index))
        }
    }

    /**
     * Attempts to retrieve a nested value from a JSON structure using a property name or array index.
     * This method automatically determines whether to treat the input as an array index or object property.
     *
     * @param propertyOrIndex a string that can be either a property name for objects or a numeric index for arrays
     * @return Some(JsonValue) if the value exists and can be accessed, None otherwise
     */
    public func tryNestedValueByPropertyOrIndex(propertyOrIndex: String): ?JsonValue {
        if (this.isJsArray() && Int64.tryParse(propertyOrIndex).isSome()) {
            return this.asArray().get(Int64.parse(propertyOrIndex))
        } else {
            return this.asObject().get(StringCacheManager.intern(propertyOrIndex))
        }
    }

    public func tryNestedValueByPropertyOrIndex(propertyOrIndex: FCMPString): ?JsonValue {
        // For FCMPString, we can't parse as array index, so treat it as object property
        return this.asObject().get(propertyOrIndex)
    }

    public func isNumericIntValue(): Bool {
        // 对齐上游 JsonNode.canConvertToExactIntegral：非 NaN 且非 Inf 且数学上为整数
        // （此前用 isNormal() 会把 0.0/±0.0 这类非规格化数误判为非整数，RC4）
        return if (this.isJsInt()) {
            true
        } else if (let Some(value) <- this.tryAsFloat()) {
            !value.isNaN() && !value.isInf() && value == floor(value)
        } else {
            false
        }
    }

    public func isJsNull(): Bool {
        match (kind()) {
            case JsonKind.JsNull => true
            case _ => false
        }
    }

    public func isJsObject(): Bool {
        match (kind()) {
            case JsonKind.JsObject => true
            case _ => false
        }
    }

    public func isJsArray(): Bool {
        match (kind()) {
            case JsonKind.JsArray => true
            case _ => false
        }
    }

    public func isJsString(): Bool {
        match (kind()) {
            case JsonKind.JsString => true
            case _ => false
        }
    }

    public func isJsInt(): Bool {
        match (kind()) {
            case JsonKind.JsInt => true
            case _ => false
        }
    }

    public func isJsFloat(): Bool {
        match (kind()) {
            case JsonKind.JsFloat => true
            case _ => false
        }
    }

    public func isJsBool(): Bool {
        match (kind()) {
            case JsonKind.JsBool => true
            case _ => false
        }
    }

    public func isJsNumber(): Bool {
        match (kind()) {
            case JsonKind.JsInt => true
            case JsonKind.JsFloat => true
            case _ => false
        }
    }

    public operator func ==(right: JsonValue): Bool {
        if (this.kind() != right.kind()) {
            return false
        }
        match (this.kind()) {
            case JsonKind.JsString =>
                if (let Some(thisValue) <- this.tryAsString() && let Some(rightValue) <- right.tryAsString() &&
                    thisValue == rightValue) {
                    return true
                } else {
                    return false
                }

            case JsonKind.JsInt =>
                if (let Some(thisValue) <- this.tryAsInt() && let Some(rightValue) <- right.tryAsInt() && thisValue ==
                    rightValue) {
                    return true
                } else {
                    return false
                }

            case JsonKind.JsFloat =>
                if (let Some(thisValue) <- this.tryAsFloat() && let Some(rightValue) <- right.tryAsFloat() &&
                    thisValue == rightValue) {
                    return true
                } else {
                    return false
                }

            case JsonKind.JsBool =>
                if (let Some(thisValue) <- this.tryAsBool() && let Some(rightValue) <- right.tryAsBool() && thisValue ==
                    rightValue) {
                    return true
                } else {
                    return false
                }

            case JsonKind.JsNull => return true

            case JsonKind.JsArray => return equalsJsonArray(this.asArray(), right.asArray())

            case JsonKind.JsObject => return equalsJsonObject(this.asObject(), right.asObject())
        }
        return true
    }

    func equalsJsonArray(leftValue: JsonArray, rightValue: JsonArray): Bool {
        if (leftValue.size() != rightValue.size()) {
            return false
        }
        for (i in 0..leftValue.size()) {
            if (let Some(leftValueItem) <- leftValue.get(i) && let Some(rightValueItem) <- rightValue.get(i) &&
                !(leftValueItem == rightValueItem)) {
                return false
            }
        }
        return true
    }

    func equalsJsonObject(leftValue: JsonObject, rightValue: JsonObject): Bool {
        if (leftValue.size() != rightValue.size()) {
            return false
        }
        let fields = leftValue.getFields()
        if (fields.isEmpty()) {
            return true
        }
        // cjlint-ignore -start !G.VAR.02
        for ((fieldName, leftField) in fields) {
            // cjlint-ignore -end !G.VAR.02
            if (let Some(rightField) <- rightValue.get(fieldName)) {
                if (!(leftField == rightField)) {
                    return false
                }
            } else {
                return false
            }
        }
        return true
    }

    func asBoolean(): Bool {
        if (let Some(thisValue) <- this.tryAsBool()) {
            return thisValue
        } else {
            return false
        }
    }

    func deepCopy(): JsonValue {
        return match (this.kind()) {
            case JsonKind.JsString => JsonString(this.asString().getValue())

            case JsonKind.JsInt => JsonInt(this.asInt().getValue())

            case JsonKind.JsFloat => JsonFloat(this.asFloat().getValue())

            case JsonKind.JsBool => JsonBool(this.asBool().getValue())

            case JsonKind.JsNull => JsonNull()

            case JsonKind.JsArray =>
                let clonedArray = JsonArray()
                let items = this.asArray().getItems()
                if (!items.isEmpty()) {
                    for (child in items) {
                        clonedArray.add(child.deepCopy())
                    }
                }
                clonedArray

            case JsonKind.JsObject =>
                let clonedObj = JsonObject()
                let fields = this.asObject().getFields()
                if (!fields.isEmpty()) {
                    for ((fieldName, fieldValue) in fields) {
                        clonedObj.put(fieldName, fieldValue.deepCopy())
                    }
                }
                clonedObj
        }
    }

    /**
     * Hash code.
     */
    public func hashCode(): Int64 {
        if (let Some(stringNode) <- (this as JsonString)) {
            return stringNode.getValue().hashCode()
        } else if (let Some(intNode) <- (this as JsonInt)) {
            return intNode.getValue().hashCode()
        } else if (let Some(floatNode) <- (this as JsonFloat)) {
            return floatNode.getValue().hashCode()
        } else if (let Some(boolNode) <- (this as JsonBool)) {
            return boolNode.getValue().hashCode()
        }
        return this.toString().hashCode()
    }
}

extend JsonArray {
    /**
     * Sets the element at the specified position in this array.
     * Creates a new array with the element at the specified index replaced by the given value.
     *
     * @param index the index of the element to replace
     * @param value the element to be stored at the specified position
     * @return a new array with the element at the specified position replaced
     * @throws IndexOutOfBoundsException if the index is out of range (index < 0 || index >= size())
     */
    public func set(index: Int64, value: JsonValue): JsonArray {
        let arraySize = this.size()

        if (index < 0 || index >= arraySize) {
            throw IndexOutOfBoundsException("Illegal index ${index}, array size ${arraySize}")
        }

        let newArray = JsonArray()
        for (i in 0..arraySize) {
            if (i == index) {
                newArray.add(value)
            } else {
                newArray.add(if (let Some(item) <- this.get(i)) {
                    item
                } else {
                    JsonNull()
                })
            }
        }
        newArray
    }
}
