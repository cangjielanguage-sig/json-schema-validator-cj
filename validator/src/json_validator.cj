package jsonschemavalidator

import std.collection.Set
import std.collection.HashSet
import stdx.encoding.json.JsonNull
import stdx.encoding.json.JsonValue

public interface JsonValidator <: JsonSchemaWalker {
    func validate(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath): Set<ValidationMessage>

    func preloadJsonSchema() {
        // do nothing by default - to be overridden in subclasses
    }

    override func walk(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        shouldValidateSchema: Bool
    ): Set<ValidationMessage> {
        if (refEq(node, NULL_NODE)) {
            return LazyHashSet<ValidationMessage>()
        }
        if (shouldValidateSchema) {
            return validate(executionContext, node, rootNode, instanceLocation)
        }
        LazyHashSet<ValidationMessage>()
    }

    func getSchemaLocation(): SchemaLocation

    func getEvaluationPath(): JsonNodePath

    func getKeyword(): String
}
