package json_schema_validator

import std.collection.Set
import std.collection.HashSet
import json_schema_validator.exceptions.ValidationMessage


/**
 * Standard json validator interface, implemented by all validators and JsonSchema.
 */
public interface JsonValidator <: JsonSchemaWalker {
        /**
     * Validate the given JsonNode, the given node is the child node of the root node at given
     * data path.
     * @param executionContext  ExecutionContext
     * @param node     JsonNode
     * @param rootNode JsonNode
     * @param instanceLocation JsonNodePath
     *
     * @return A list of ValidationMessage if there is any validation error, or an empty
     * list if there is no error.
     */
    func validate(executionContext: ExecutionContext, node: JsonNode, rootNode: JsonNode,
            instanceLocation: JsonNodePath): Set<ValidationMessage>

    /**
     * In case the {@link com.networknt.schema.JsonValidator} has a related {@link com.networknt.schema.JsonSchema} or several
     * ones, calling preloadJsonSchema will actually load the schema document(s) eagerly.
     */
    func preloadJsonSchema() {
        // do nothing by default - to be overridden in subclasses
    }

    /**
     *
     * This is default implementation of walk method. Its job is to call the
     * validate method if shouldValidateSchema is enabled.
     */
    func walk(executionContext: ExecutionContext, node: JsonNode, rootNode: JsonNode,
            instanceLocation: JsonNodePath, shouldValidateSchema: Bool): Set<ValidationMessage> {
        return HashSet<ValidationMessage>()
        
        /**
         * !!! STUB
         * TODO: Implement this
         */
    }

    /**
     * The schema location is the canonical URI of the schema object plus a JSON
     * Pointer fragment indicating the subschema that produced a result. In contrast
     * with the evaluation path, the schema location MUST NOT include by-reference
     * applicators such as $ref or $dynamicRef.
     * 
     * @return the schema location
     */
    func getSchemaLocation(): SchemaLocation

    /**
     * The evaluation path is the set of keys, starting from the schema root,
     * through which evaluation passes to reach the schema object that produced a
     * specific result.
     * 
     * @return the evaluation path
     */
    func getEvaluationPath(): JsonNodePath

    /**
     * The keyword of the validator.
     * 
     * @return the keyword
     */
    func getKeyword(): String
}