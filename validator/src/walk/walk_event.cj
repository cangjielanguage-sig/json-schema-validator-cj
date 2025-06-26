package jsonschemavalidator.walk

import stdx.encoding.json.JsonValue
import jsonschemavalidator.ExecutionContext
import jsonschemavalidator.JsonNodePath
import jsonschemavalidator.JsonSchema
import jsonschemavalidator.JsonValidator

/**
 * Represents an event that occurs during schema walking.
 * This class encapsulates all the information about a walking event,
 * including the context, nodes, and metadata.
 */
public class WalkEvent {
    private let executionContext: ExecutionContext
    private let keyword: String
    private let instanceNode: JsonValue
    private let rootNode: JsonValue
    private let instanceLocation: JsonNodePath
    private let schema: JsonSchema
    private let validator: JsonValidator

    /**
     * Creates a new WalkEvent with all the necessary information.
     *
     * @param executionContext the execution context
     * @param keyword the keyword being processed
     * @param instanceNode the instance node being validated
     * @param rootNode the root node of the instance
     * @param instanceLocation the location of the instance node
     * @param schema the schema being walked
     * @param validator the validator being used
     */
    public init(
        executionContext: ExecutionContext,
        keyword: String,
        instanceNode: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        schema: JsonSchema,
        validator: JsonValidator
    ) {
        this.executionContext = executionContext
        this.keyword = keyword
        this.instanceNode = instanceNode
        this.rootNode = rootNode
        this.instanceLocation = instanceLocation
        this.schema = schema
        this.validator = validator
    }

    /**
     * Gets the execution context.
     *
     * @return the execution context
     */
    public func getExecutionContext(): ExecutionContext {
        return executionContext
    }

    /**
     * Gets the keyword being processed.
     *
     * @return the keyword
     */
    public func getKeyword(): String {
        return keyword
    }

    /**
     * Gets the instance node being validated.
     *
     * @return the instance node
     */
    public func getInstanceNode(): JsonValue {
        return instanceNode
    }

    /**
     * Gets the root node of the instance.
     *
     * @return the root node
     */
    public func getRootNode(): JsonValue {
        return rootNode
    }

    /**
     * Gets the location of the instance node.
     *
     * @return the instance location
     */
    public func getInstanceLocation(): JsonNodePath {
        return instanceLocation
    }

    /**
     * Gets the schema being walked.
     *
     * @return the schema
     */
    public func getSchema(): JsonSchema {
        return schema
    }

    /**
     * Gets the validator being used.
     *
     * @return the validator
     */
    public func getValidator(): JsonValidator {
        return validator
    }
}
