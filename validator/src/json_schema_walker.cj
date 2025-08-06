package jsonschemavalidator

import std.collection.Set
import stdx.encoding.json.JsonValue

public interface JsonSchemaWalker {
    /**
     *
     * This method gives the capability to walk through the given JsonValue, allowing
     * functionality beyond validation like collecting information,handling cross-cutting
     * concerns like logging or instrumentation. This method also performs
     * the validation if {@code shouldValidateSchema} is set to true. <br>
     * <br>
     * {@link BaseJsonValidator#walk(ExecutionContext, JsonNode, JsonNode, JsonNodePath, boolean)} provides
     * a default implementation of this method. However, validators that parse
     * sub-schemas should override this method to call walk method on those
     * sub-schemas.
     *
     * @param executionContext     ExecutionContext
     * @param node                 JsonValue
     * @param rootNode             JsonValue
     * @param instanceLocation     JsonNodePath
     * @param shouldValidateSchema boolean
     * @return a set of validation messages if shouldValidateSchema is true.
     */
    func walk(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        shouldValidateSchema: Bool
    ): Set<ValidationMessage>
}
