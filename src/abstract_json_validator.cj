package jsonschemavalidator

import std.collection.HashMap
import std.collection.Map
import std.collection.Set
import std.collection.HashSet
import stdxlocal.encoding.json.JsonValue

/**
 * Abstract base class for JSON schema validators.
 * Provides keyword, error message, and schema location handling, as well as utility methods.
 */
public abstract class AbstractJsonValidator <: JsonValidator {
    protected let keyword: String
    protected let schemaLocation: SchemaLocation
    protected let schemaNode: JsonValue
    protected let evaluationPath: JsonNodePath

    public init(
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        keyword: Keyword
    ) {
        this.schemaLocation = schemaLocation
        this.schemaNode = schemaNode
        this.evaluationPath = evaluationPath
        this.keyword = keyword.getValue()
    }

    public func getSchemaLocation(): SchemaLocation {
        schemaLocation
    }

    public func getEvaluationPath(): JsonNodePath {
        return this.evaluationPath
    }

    public func getKeyword(): String {
        return this.keyword
    }

    public func getSchemaNode(): JsonValue {
        return this.schemaNode
    }

    public open override func walk(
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
            validate(executionContext, node, rootNode, instanceLocation)
        }
    }

    /**
     * Collects annotations if annotation collection is enabled in the execution context.
     * This method should be called by validators when they want to collect annotations.
     *
     * @param executionContext the execution context
     * @param keyword the keyword to filter annotations
     * @return true if annotation collection is enabled and the keyword matches the filter, false otherwise
     */
    protected func collectAnnotations(executionContext: ExecutionContext, keyword: String): Bool {
        return executionContext.getExecutionConfig().isAnnotationCollectionEnabled() &&
            executionContext.getExecutionConfig().getAnnotationCollectionFilter()(keyword)
    }

    /**
     * Convenience method: collects annotations using the validator's evaluationPath and schemaNode.
     */
    protected func collectAnnotations(executionContext: ExecutionContext): Bool {
        return collectAnnotations(executionContext, getKeyword())
    }

    /**
     * Puts an annotation into the execution context.
     *
     * @param executionContext the execution context
     * @param instanceLocation the location in the instance document
     * @param value the value to annotate
     */
    func putAnnotation(executionContext: ExecutionContext, creator: (JsonNodeAnnotationBuilder) -> Unit): Unit {
        let builder = JsonNodeAnnotationBuilder()
        builder.setEvaluationPath(getEvaluationPath())
        builder.setSchemaLocation(getSchemaLocation())
        builder.setKeyword(getKeyword())
        creator(builder)
        executionContext.getAnnotations().add(builder.build())
    }
}
