package jsonschemavalidator

import std.collection.ArrayList
import std.sync.AtomicInt32

public enum CollectorMapValue {
    | StringValue(String)
    | CollectorValue(AbstractCollector)
    | ArrayListValue(ArrayList<String>)
    | ArrayListValueOfWalkEvent(ArrayList<WalkEvent>)
    | AtomicInt32Value(AtomicInt32)
}
