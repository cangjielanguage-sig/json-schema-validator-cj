package jsonschemavalidator

import std.collection.Set
import std.collection.HashSet
import std.collection.Map
import std.collection.HashMap
import stdx.encoding.json.JsonValue
import std.collection.ArrayList

public class AnnotationKeyword <: AbstractKeyword {
    public init(value: String) {
        super(value)
    }

    // cjlint-ignore -start !G.ITF.04
    public func newValidator(schemaLocation: SchemaLocation, evaluationPath: JsonNodePath, schemaNode: JsonValue,
        parentSchema: JsonSchema, validationContext: ValidationContext): JsonValidator {
        // cjlint-ignore -end !G.ITF.04
        AnnotationKeywordValidator(schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext, this)
    }
}

public class AnnotationKeywordValidator <: AbstractJsonValidator {
    public init(schemaLocation: SchemaLocation, evaluationPath: JsonNodePath, schemaNode: JsonValue, _: JsonSchema,
        _: ValidationContext,
            // cjlint-ignore -start !G.ITF.04
            keyword: Keyword) {
        // cjlint-ignore -end !G.ITF.04
        super(schemaLocation, evaluationPath, schemaNode, keyword)
    }

    // cjlint-ignore -start !G.ITF.04
    public func validate(executionContext: ExecutionContext, _: JsonValue, _: JsonValue,
        instanceLocation: JsonNodePath): Set<ValidationMessage> {
        // cjlint-ignore -end !G.ITF.04
        if (collectAnnotations(executionContext)) {
            if (let Some(annotationValue) <- getAnnotationValue(getSchemaNode())) {
                let builder = JsonNodeAnnotationBuilder()
                    .setKeyword(getKeyword())
                    .setSchemaLocation(getSchemaLocation())
                    .setEvaluationPath(getEvaluationPath())
                    .setInstanceLocation(instanceLocation)
                    .setValue(annotationValue)
                executionContext.getAnnotations().add(builder.build())
            }
        }
        return HashSet<ValidationMessage>()
    }

    private func getAnnotationValue(schemaNode: JsonValue): Option<JsonValue> {
        if (schemaNode.isJsObject() || schemaNode.isJsString() || schemaNode.isJsInt()) {
            return schemaNode
        }
        return Option.None
    }
}
