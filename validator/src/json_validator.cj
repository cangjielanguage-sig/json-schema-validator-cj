package jsonschemavalidator

import std.collection.Set
import std.collection.HashSet
import stdx.encoding.json.JsonNull
import stdx.encoding.json.JsonValue

public interface JsonValidator <: JsonSchemaWalker {

    // cjlint-ignore -start !G.ITF.04
    func validate(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath): Set<ValidationMessage>
    // cjlint-ignore -end !G.ITF.04

    func preloadJsonSchema() {
        // do nothing by default - to be overridden in subclasses
    }

    // cjlint-ignore -start !G.ITF.04
    // cjlint-ignore -start !G.FUN.02
    override func walk(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        shouldValidateSchema: Bool
    ): Set<ValidationMessage> {
        if (refEq(node, NULL_NODE)) {
            return HashSet<ValidationMessage>()
        }
        if (shouldValidateSchema) {
            return validate(executionContext, node, rootNode, instanceLocation)
        }
        HashSet<ValidationMessage>()
    }
    // cjlint-ignore -end !G.FUN.02
    // cjlint-ignore -end !G.ITF.04

    func getSchemaLocation(): SchemaLocation

    func getEvaluationPath(): JsonNodePath

    func getKeyword(): String
}
