package jsonschemavalidator

import std.collection.Set
import std.collection.HashSet
import stdx.encoding.json.JsonNull
import stdx.encoding.json.JsonValue

public interface JsonValidator {
    func validate(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath): Unit

    func preloadJsonSchema() {
        // do nothing by default - to be overridden in subclasses
    }

    func walk(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        shouldValidateSchema: Bool
    ): Unit

    func getSchemaLocation(): SchemaLocation

    func getEvaluationPath(): JsonNodePath

    func getKeyword(): String
}
