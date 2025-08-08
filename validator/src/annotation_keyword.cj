package jsonschemavalidator

import std.collection.Set
import std.collection.HashSet
import std.collection.Map
import std.collection.HashMap
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonNull
import std.collection.ArrayList

public class AnnotationKeyword <: AbstractKeyword {
    public init(value: String) {
        super(value)
    }

    // cjlint-ignore -start !G.ITF.04
    public func newValidator(schemaLocation: SchemaLocation, evaluationPath: JsonNodePath, schemaNode: JsonValue,
        parentSchema: ?JsonSchema, validationContext: ValidationContext): ?JsonValidator {
        // cjlint-ignore -end !G.ITF.04
        AnnotationKeywordValidator(schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext, this)
    }
}

public class AnnotationKeywordValidator <: AbstractJsonValidator {
    // cjlint-ignore -start !G.ITF.04
    public init(
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        _: ?JsonSchema,
        _: ValidationContext,
        keyword: Keyword
    ) {
        super(schemaLocation, evaluationPath, schemaNode, keyword)
    }

    public func validate(
        executionContext: ExecutionContext,
        _: JsonValue,
        _: JsonValue,
        instanceLocation: JsonNodePath
    ): Set<ValidationMessage> {
        if (collectAnnotations(executionContext)) {
            let value = getAnnotationValue(getSchemaNode())
            match (value) {
                case JsonNodeAnnotationValue.Null => ()
                case _ => putAnnotation(executionContext,
                    {
                        builder => builder.setInstanceLocation(instanceLocation).setValue(value)
                    })
            }
        }
        return HashSet<ValidationMessage>()
    }
    // cjlint-ignore -end !G.ITF.04

    private func getAnnotationValue(schemaNode: JsonValue): JsonNodeAnnotationValue {
        if (schemaNode.isJsObject() || schemaNode.isJsString() || schemaNode.isJsInt()) {
            JsonNodeAnnotationValue.Value(schemaNode)
        } else {
            JsonNodeAnnotationValue.Null
        }
    }
}
