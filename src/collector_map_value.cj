package jsonschemavalidator

import std.collection.ArrayList
import std.collection.HashMap
import std.sync.AtomicInt32
import stdxlocal.encoding.json.JsonValue

public enum CollectorMapValue {
    | StringValue(String)
    | CollectorValue(AbstractCollector)
    | ArrayListValue(ArrayList<String>)
    | ArrayListValueOfWalkEvent(ArrayList<WalkEvent>)
    | MapOfStringToInt64(HashMap<String, Int64>)
    | JsonValue(JsonValue)
    | AtomicInt32Value(AtomicInt32)
}
