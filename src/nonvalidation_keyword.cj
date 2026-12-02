package jsonschemavalidator

import stdxlocal.encoding.json.JsonValue
import std.collection.map
import std.collection.forEach
import std.collection.HashSet
import std.collection.Set
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager

public class NonValidationKeyword <: AbstractKeyword {
    public init(value: String) {
        super(value)
    }

    public func newValidator(schemaLocation: SchemaLocation, evaluationPath: JsonNodePath, schemaNode: JsonValue,
        parentSchema: ?JsonSchema, validationContext: ValidationContext): ?JsonValidator {
        NonValidationKeywordValidator(schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext, this)
    }
}

public class NonValidationKeywordValidator <: AbstractJsonValidator {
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
                fieldName: FCMPString, value: JsonValue =>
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

    public func validate(_: ExecutionContext, _: JsonValue, _: JsonValue, _: JsonNodePath): Unit {
        // Non-validation keyword does not validate
    }
}
