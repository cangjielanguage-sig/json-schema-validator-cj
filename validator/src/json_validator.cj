package jsonschemavalidator

import std.collection.Set
import std.collection.HashSet
import stdx.encoding.json.JsonNull
import stdx.encoding.json.JsonValue

public interface JsonValidator <: JsonSchemaWalker {
    func validateNode(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath): Unit

    func preloadJsonSchema() {
        // do nothing by default - to be overridden in subclasses
    }

    override func walk(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        shouldValidateSchema: Bool
    ): Unit {
        if (refEq(node, NULL_NODE)) {
            return
        }
        if (shouldValidateSchema) {
            validateNode(executionContext, node, rootNode, instanceLocation)
        }
    }

    func getSchemaLocation(): SchemaLocation

    func getEvaluationPath(): JsonNodePath

    func getKeyword(): String
}
