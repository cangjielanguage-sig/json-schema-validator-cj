package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import stdx.encoding.json.JsonObject
import stdx.encoding.json.JsonNull
import std.collection.map
import std.collection.HashMap
import std.collection.forEach
import std.convert.Parsable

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

    public func tryAsBool(): Option<Bool> {
        if (let Some(object) <- this) {
            match (object.kind()) {
                case JsonKind.JsBool => return object.asBool().getValue()
                case _ => return Option<Bool>.None
            }
        }
        return Option<Bool>.None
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
}

extend JsonValue {
    public func tryObjectFields(block: (String, JsonValue) -> Unit): Unit {
        match (kind()) {
            case JsonKind.JsObject => asObject().getFields() |>
                forEach {entry: (String, JsonValue) => block(entry[0], entry[1])}
            case _ => ()
        }
    }

    public func tryAsString(): Option<String> {
        Option<JsonValue>.Some(this).tryAsString()
    }

    public func tryStringField(field: String): Option<String> {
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
            case JsonKind.JsObject => asObject().get(field).tryAsObject()
            case _ => return Option<JsonObject>.None
        }
    }

    public func tryNullField(field: String): Option<JsonNull> {
        match (kind()) {
            case JsonKind.JsNull => asObject().get(field).tryAsNull()
            case _ => return Option<JsonNull>.None
        }
    }

    public func tryAsInt(): Option<Int64> {
        Option<JsonValue>.Some(this).tryAsInt()
    }

    public func tryAsFloat(): Option<Float64> {
        return match (this.kind()) {
            case JsonKind.JsFloat => this.asFloat().getValue()
            case _ => Option<Float64>.None
        }
    }

    public func tryIntField(field: String): Option<Int64> {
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
            case JsonKind.JsObject => asObject().get(field).tryAsBool()
            case _ => return Option<Bool>.None
        }
    }

    public func tryNestedField(field: String): ?JsonValue {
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
        if (this.isJsArray() && path.isElementArrayIndex(index)) {
            return this.asArray().get(Int64.parse(path.getElement(index)))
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
            return this.asObject().get(propertyOrIndex)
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
}
