package jsonschemavalidator

import std.collection.Set
import std.collection.HashSet
import jsonschemavalidator.exceptions.ValidationMessage

public interface JsonValidator <: JsonSchemaWalker {
    // cjlint-ignore -start !G.ITF.04
    func validate(executionContext: ExecutionContext, node: JsonNode, rootNode: JsonNode, instanceLocation: JsonNodePath): Set<ValidationMessage>
    // cjlint-ignore -end !G.ITF.04

    func preloadJsonSchema() {
        // do nothing by default - to be overridden in subclasses
    }

    // cjlint-ignore -start !G.ITF.04
    // cjlint-ignore -start !G.FUN.02
    func walk(_: ExecutionContext, _: JsonNode, _: JsonNode, instanceLocation: JsonNodePath, shouldValidateSchema: Bool): Set<ValidationMessage> {
        return HashSet<ValidationMessage>()
    }
    // cjlint-ignore -end !G.FUN.02
    // cjlint-ignore -end !G.ITF.04

    func getSchemaLocation(): SchemaLocation

    func getEvaluationPath(): JsonNodePath

    func getKeyword(): String
}
