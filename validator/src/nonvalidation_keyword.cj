package jsonschemavalidator

import stdx.encoding.json.JsonValue
import std.collection.map
import std.collection.forEach
import std.collection.HashSet
import std.collection.Set

public class NonValidationKeyword <: AbstractKeyword {
    public init(value: String) {
        super(value)
    }

    // cjlint-ignore -start !G.ITF.04
    public func newValidator(schemaLocation: SchemaLocation, evaluationPath: JsonNodePath, schemaNode: JsonValue,
        parentSchema: ?JsonSchema, validationContext: ValidationContext): ?JsonValidator {
        // cjlint-ignore -end !G.ITF.04
        NonValidationKeywordValidator(schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext, this)
    }
}

public class NonValidationKeywordValidator <: AbstractJsonValidator {
    // cjlint-ignore -start !G.ITF.04
    public init(schemaLocation: SchemaLocation, evaluationPath: JsonNodePath, schemaNode: JsonValue,
        parentSchema: ?JsonSchema, validationContext: ValidationContext, keyword: Keyword) {
        super(schemaLocation, evaluationPath, schemaNode, keyword)

        let id = validationContext.resolveSchemaId(schemaNode)
        let anchor = validationContext.getMetaSchema().readAnchor(schemaNode)
        let dynamicAnchor = validationContext.getMetaSchema().readDynamicAnchor(schemaNode)

        if (id.isSome() || anchor.isSome() || dynamicAnchor.isSome()) {
            validationContext.newSchema(schemaLocation, evaluationPath, schemaNode, parentSchema)
        }
        if ("$defs" == keyword.getValue() || "definitions" == keyword.getValue()) {
            schemaNode.tryObjectFields {
                fieldName: String, value: JsonValue =>
                let location = schemaLocation.append(fieldName)
                let schema = validationContext.newSchema(
                    location,
                    evaluationPath.append(fieldName),
                    value,
                    parentSchema
                )
                validationContext.getSchemaReferences().add(location.toString(), schema)
            }
        }
    }

    // cjlint-ignore -start !G.FUN.02
    public func validate(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath): Set<ValidationMessage> {
        return HashSet<ValidationMessage>()
    }
    // cjlint-ignore -end !G.FUN.02
    // cjlint-ignore -end !G.ITF.04
}
