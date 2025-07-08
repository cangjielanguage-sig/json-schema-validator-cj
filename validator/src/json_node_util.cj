package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import jsonschemavalidator.utils.StringChecker

/**
 * Utility class for JSON node operations.
 * Provides utility methods for working with JsonValue objects.
 */
public class JsonNodeUtil {
    private static let TYPE = "type"
    private static let ENUM = "enum"
    private static let REF = "$ref"
    private static let NULLABLE = "nullable"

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
        let config = validationContext.getConfig()
        let nodeType = TypeFactory.getValueNodeType(node, config)

        // In the case that node type is not the same as schema type, try to convert node to the
        // same type of schema. In REST API, query parameters, path parameters and headers are all
        // string type and we must convert, otherwise, all schema validations will fail.
        if (nodeType != schemaType) {
            if (schemaType == JsonType.ANY) {
                return true
            }

            if (schemaType == JsonType.NUMBER && nodeType == JsonType.INTEGER) {
                return true
            }

            if (schemaType == JsonType.INTEGER && nodeType == JsonType.NUMBER &&
                //TODO: Check if the number can be converted to an exact integral value
                node.tryAsInt().isSome() &&
                isV6OrLater(validationContext)) {
                return true
            }

            if (nodeType == JsonType.NULL) {
                if (let Some(parent) <- parentSchema && config.isNullableKeywordEnabled()) {
                    if (let Some(grandParent) <- parent.getParentSchema()) {
                        if (isNodeNullable(grandParent.getSchemaNode()) || isNodeNullable(parent.getSchemaNode())) {
                            return true
                        }
                    } else if (isNodeNullable(parent.getSchemaNode())) {
                        return true
                    }
                }
            }

            // Skip the type validation when the schema is an enum object schema. Since the current type
            // of node itself can be used for type validation.
            if (isEnumObjectSchema(parentSchema)) {
                return true
            }

            if (config.isTypeLoose()) {
                // if typeLoose is true, everything can be a size 1 array
                if (schemaType == JsonType.ARRAY) {
                    return true
                }
                if (nodeType == JsonType.STRING) {
                    if (let Some(textValue) <- node.tryAsString()) {
                        if (schemaType == JsonType.INTEGER) {
                            return StringChecker.isInteger(textValue)
                        } else if (schemaType == JsonType.BOOLEAN) {
                            return StringChecker.isBoolean(textValue)
                        } else if (schemaType == JsonType.NUMBER) {
                            return StringChecker.isNumeric(textValue)
                        }
                    }
                }
            }

            return false
        }
        return true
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
        if (let Some(nullableValue) <- schemaNode.tryObjectField(NULLABLE)) {
            return nullableValue.tryAsBool().getOrDefault {=> false}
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

            refNode = REF == jsonSchema.getEvaluationPath().getElement(-1)
        }

        if (let Some(typeNodeValue) <- typeNode && let Some(enumNodeValue) <- enumNode && refNode) {
            return TypeFactory.getSchemaNodeType(typeNodeValue) == JsonType.OBJECT && enumNodeValue.isJsArray()
        }

        return false
    }
}
