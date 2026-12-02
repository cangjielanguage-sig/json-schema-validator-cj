package jsonschemavalidator

import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonKind
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager
import std.convert.Parsable
import jsonschemavalidator.utils.StringChecker

/**
 * Utility class for JSON node operations.
 * Provides utility methods for working with JsonValue objects.
 */
public class JsonNodeUtil {
    private static let TYPE: FCMPString = StringCacheManager.intern("type")
    private static let ENUM: FCMPString = StringCacheManager.intern("enum")
    private static let REF: FCMPString = StringCacheManager.intern("$ref")
    private static let NULLABLE: FCMPString = StringCacheManager.intern("nullable")

    /**
     * Checks if a JsonValue represents a number (integer or float).
     *
     * @param node the JsonValue to check
     * @param config the schema validators configuration
     * @return true if the node is a number, false otherwise
     */
    public static func isNumber(node: JsonValue, config: SchemaValidatorsConfig): Bool {
        if (node.isJsNumber()) {
            return true
        }
        if (config.isTypeLoose()) {
            return StringChecker.isNumeric(node.tryAsString())
        }
        return false
    }

    /**
     * Checks if the JSON node type equals to the schema type.
     * Includes compatibility rules for type conversion and loose type checking.
     *
     * @param node the JSON node to check
     * @param schemaType the expected schema type
     * @param parentSchema the parent schema (can be null)
     * @param validationContext the validation context
     * @return true if types are compatible, false otherwise
     */
    public static func equalsToSchemaType(node: JsonValue, schemaType: JsonType, parentSchema: ?JsonSchema,
        validationContext: ValidationContext): Bool {
        // cjlint-ignore -start !G.VAR.02
        let config = validationContext.getConfig()
        // cjlint-ignore -end !G.VAR.02
        let nodeType = TypeFactory.getValueNodeType(node)

        // In the case that node type is not the same as schema type, try to convert node to the
        // same type of schema. In REST API, query parameters, path parameters and headers are all
        // string type and we must convert, otherwise, all schema validations will fail.
        if (nodeType == schemaType) {
            return true
        }

        if (schemaType == JsonType.ANY) {
            return true
        }

        if (schemaType == JsonType.NUMBER && nodeType == JsonType.INTEGER) {
            return true
        }

        if (schemaType == JsonType.INTEGER && nodeType == JsonType.NUMBER && node.isNumericIntValue()) {
            if (isV6OrLater(validationContext)) {
                return true
            }
        }

        if (nodeType == JsonType.NULL) {
            if (isNullCompatible(parentSchema, config)) {
                return true
            }
        }

        // Skip the type validation when the schema is an enum object schema. Since the current type
        // of node itself can be used for type validation.
        if (isEnumObjectSchema(parentSchema)) {
            return true
        }

        if (config.isTypeLoose()) {
            if (isLooseTypeCompatible(schemaType, nodeType, node)) {
                return true
            }
        }

        return false
    }

    private static func isNullCompatible(parentSchema: ?JsonSchema, config: SchemaValidatorsConfig): Bool {
        if (!config.isNullableKeywordEnabled()) {
            return false
        }
        if (let Some(parent) <- parentSchema) {
            if (let Some(grandParent) <- parent.getParentSchema()) {
                return isNodeNullable(grandParent.getSchemaNode()) || isNodeNullable(parent.getSchemaNode())
            }
            return isNodeNullable(parent.getSchemaNode())
        }
        return false
    }

    private static func isLooseTypeCompatible(schemaType: JsonType, nodeType: JsonType, node: JsonValue): Bool {
        if (schemaType == JsonType.ARRAY) {
            return true
        }
        if (nodeType == JsonType.STRING) {
            if (let Some(textValue) <- node.tryAsString()) {
                if (schemaType == JsonType.INTEGER) {
                    return StringChecker.isInteger(textValue)
                }
                if (schemaType == JsonType.BOOLEAN) {
                    return StringChecker.isBoolean(textValue)
                }
                if (schemaType == JsonType.NUMBER) {
                    return StringChecker.isNumeric(textValue)
                }
            }
        }
        return false
    }

    /**
     * Checks if the validation context is using JSON Schema V6 or later.
     */
    private static func isV6OrLater(validationContext: ValidationContext): Bool {
        if (let Some(spec) <- validationContext.getMetaSchema().getSpecification()) {
            return spec.getVersionFlagValue() >= VersionFlag.V6.getVersionFlagValue()
        }
        return false
    }

    /**
     * Checks if a schema node is nullable (has nullable: true).
     */
    public static func isNodeNullable(schemaNode: JsonValue): Bool {
        // 对齐上游 JsonNodeUtil.isNodeNullable：字段存在且 asBoolean 为 true 即可，
        // 不能用 tryObjectField（其内部 tryAsObject 只接受对象值，nullable:true 是布尔恒查不到）
        if (schemaNode.kind() == JsonKind.JsObject) {
            if (let Some(nullableValue) <- schemaNode.asObject().get(NULLABLE)) {
                return nullableValue.tryAsBool() ?? false
            }
        }
        return false
    }

    /**
     * Checks if the parent schema is an enum object schema.
     * There are three conditions for enum object schema:
     * 1. The current schema contains key "type", and the value is object
     * 2. The current schema contains key "enum", and the value is an array
     * 3. The parent schema if refer from components, which means the corresponding enum object class would be generated
     */
    private static func isEnumObjectSchema(parentSchema: ?JsonSchema): Bool {
        var typeNode: ?JsonValue = None
        var enumNode: ?JsonValue = None
        var refNode = false

        if (let Some(jsonSchema) <- parentSchema) {
            let schemaNode = jsonSchema.getSchemaNode()
            if (schemaNode.isJsObject()) {
                let schemaObject = schemaNode.asObject()
                typeNode = schemaObject.get(TYPE)
                enumNode = schemaObject.get(ENUM)
            }

            refNode = REF == jsonSchema.getEvaluationPath().last()
        }

        if (let Some(typeNodeValue) <- typeNode && let Some(enumNodeValue) <- enumNode && refNode) {
            return enumNodeValue.isJsArray() && TypeFactory.getSchemaNodeType(typeNodeValue) == JsonType.OBJECT
        }

        return false
    }

    /**
     * Gets the node found at the path.
     *
     * @param node the node
     * @param path the path
     * @return the node found at the path or None if not found
     */
    public static func get(node: JsonValue, path: JsonNodePath): ?JsonValue {
        let nameCount = path.size()
        // cjlint-ignore -start !G.VAR.02
        var current = node
        // cjlint-ignore -end !G.VAR.02

        for (x in 0..nameCount) {
            let segment = path.getElement(x)
            if (let Some(result) <- get(current, segment)) {
                current = result
            } else {
                return None
            }
        }
        return Option.Some(current)
    }

    /**
     * Gets the node given the property or index.
     *
     * @param node the node
     * @param propertyOrIndex the property or index (String or Int64)
     * @return the node given the property or index or None if not found
     */
    public static func get(node: JsonValue, propertyOrIndex: String): ?JsonValue {
        if (node.isJsArray() && let Some(intValue) <- Int64.tryParse(propertyOrIndex)) {
            // It's a numeric index and the node is an array
            let array = node.asArray()
            if (intValue >= 0 && intValue < array.size()) {
                return array.get(intValue)
            }
        } else if (node.isJsObject()) {
            // It's a property name and the node is an object
            let obj = node.asObject()
            return obj.get(StringCacheManager.intern(propertyOrIndex))
        }
        return None
    }

    /**
     * Gets the node given the property or index.
     *
     * @param node the node
     * @param propertyOrIndex the property or index (FCMPString or Int64)
     * @return the node given the property or index or None if not found
     */
    public static func get(node: JsonValue, propertyOrIndex: FCMPString): ?JsonValue {
        if (node.isJsArray() && let Some(intValue) <- Int64.tryParse(propertyOrIndex.value)) {
            // It's a numeric index and the node is an array
            let array = node.asArray()
            if (intValue >= 0 && intValue < array.size()) {
                return array.get(intValue)
            }
        } else if (node.isJsObject()) {
            // It's a property name and the node is an object
            let obj = node.asObject()
            return obj.get(propertyOrIndex)
        }
        return None
    }
}
