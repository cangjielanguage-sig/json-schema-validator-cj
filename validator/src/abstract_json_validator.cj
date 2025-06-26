package jsonschemavalidator

import stdx.encoding.json.JsonValue

public abstract class AbstractJsonValidator <: JsonValidator & ToString {
    private let schemaLocation: SchemaLocation
    private let evaluationPath: JsonNodePath
    private let schemaNode: JsonValue
    private let keyword: String

    public init(schemaLocation: SchemaLocation, evaluationPath: JsonNodePath, schemaNode: JsonValue, keyword: Keyword) {
        this.schemaLocation = schemaLocation
        this.evaluationPath = evaluationPath
        this.schemaNode = schemaNode
        this.keyword = keyword.getValue()
    }

    public func getSchemaLocation(): SchemaLocation {
        schemaLocation
    }

    public func getEvaluationPath(): JsonNodePath {
        evaluationPath
    }

    public func getSchemaNode(): JsonValue {
        schemaNode
    }

    public func getKeyword(): String {
        keyword
    }

    public func toString(): String {
        "TODO: getEvaluationPath().getName(-1)"
    }

    protected func collectAnnotations(executionContext: ExecutionContext) {
        collectAnnotations(executionContext, getKeyword())
    }

    protected func collectAnnotations(executionContext: ExecutionContext, keyword: String) {
        executionContext.getExecutionConfig().isAnnotationCollectionEnabled() &&
            executionContext.getExecutionConfig().getAnnotationCollectionFilter()(keyword)
    }
}
