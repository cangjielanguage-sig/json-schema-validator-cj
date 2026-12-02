package jsonschemavalidator

import std.collection.ArrayList
import std.collection.HashSet
import std.collection.Set
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonArray
import stdxlocal.encoding.json.JsonObject
import stdxlocal.encoding.json.JsonKind
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager

public class AllOfValidator <: BaseJsonValidator {
    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => AllOfValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.ALL_OF),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.ALL_OF,
        NEW_INSTANCE
    )

    private let schemas: ArrayList<JsonSchema>
    private let jsonArray: JsonArray
    private let discriminatorKeywordEnabled: Bool

    /**
     * @throw JsonSchemaException
     */
    public init(
        errorMessageType: ErrorMessageType,
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: ?JsonSchema,
        validationContext: ValidationContext
    ) {
        super(schemaLocation, evaluationPath, schemaNode, parentSchema, errorMessageType, VALIDATOR_KEYWORD,
            validationContext)
        if (!schemaNode.isJsArray()) {
            let nodeType = TypeFactory.getValueNodeType(schemaNode)
            throw JsonSchemaException(
                ValidationMessageBuilder()
                    .setInstanceNode(schemaNode)
                    .setInstanceLocation(schemaLocation.getJsonPointer())
                    .setMessageKey("type")
                    .setArguments([nodeType.toString(), "array"])
                    .build())
        }
        jsonArray = schemaNode.asArray()
        let size = jsonArray.size()
        schemas = ArrayList<JsonSchema>(size)
        for (i in 0..size) {
            let jsonValueOpt = jsonArray.get(i)
            match (jsonValueOpt) {
                case Option<JsonValue>.None => throw JsonSchemaException(
                    "Required JsonValue for index ${i} does not exits")
                case Option<JsonValue>.Some(jv: JsonValue) => schemas.add(
                    validationContext.newSchema(schemaLocation.append(i), evaluationPath.append(i), jv, parentSchema))
            }
        }
        discriminatorKeywordEnabled = validationContext.getConfig().isDiscriminatorKeywordEnabled()
    }

    public func validate(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath): Unit {
        validate(executionContext, node, rootNode, instanceLocation, false)
    }

    /**
     * @throw JsonSchemaException
     */
    protected func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        walk: Bool
    ): Unit {
        let schemasSize = schemas.size
        if (schemasSize == 0) {
            return
        }
        for (idx in 0..schemasSize) {
            let schema = schemas[idx]
            if (walk) {
                schema.walk(executionContext, node, rootNode, instanceLocation, true)
            } else {
                schema.validate(executionContext, node, rootNode, instanceLocation)
            }
            // Errors are automatically added to executionContext.getValidationErrors()

            if (discriminatorKeywordEnabled) {
                processDiscriminator(executionContext, node, instanceLocation)
            }
        }
    }

    private func processDiscriminator(
        executionContext: ExecutionContext,
        node: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        let currentDiscriminatorContextOpt = executionContext.getCurrentDiscriminatorContext()
        if (currentDiscriminatorContextOpt.isNone()) {
            return
        }
        let currentDiscriminatorContext = currentDiscriminatorContextOpt.getOrThrow()

        let arraySize = jsonArray.size()
        for (i in 0..arraySize) {
            let jsonValueOpt = jsonArray.get(i)
            if (let Some(jsonValue) <- jsonValueOpt && jsonValue.isJsObject()) {
                if (let Some(jsonObject) <- (jsonValue as JsonObject)) {
                    if (let Some(refNode) <- jsonObject.get(SCHEMA_REF_WRAPPER)) {
                        let refPath = refNode.asString().getValue()
                        if (let Some(discriminatorObjectNode) <- currentDiscriminatorContext.getDiscriminatorForPath(
                            refPath) && let Some(parentSchemaNonNull) <- parentSchema) {
                            BaseJsonValidator.registerAndMergeDiscriminator(currentDiscriminatorContext,
                                discriminatorObjectNode, parentSchemaNonNull, instanceLocation)
                            // now we have to check whether we have hit the right target
                            if (let Some(discriminatorProperty) <- discriminatorObjectNode.get(
                                DISCRIMINATOR_PROPERTY_WRAPPER) && let Some(jsonSchema) <- this.parentSchema) {
                                let discriminatorPropertyName = discriminatorProperty.asString().getValue()
                                let discriminatorPropertyValueOpt = node.tryStringField(
                                    StringCacheManager.intern(discriminatorPropertyName))
                                BaseJsonValidator.checkDiscriminatorMatch(currentDiscriminatorContext,
                                    discriminatorObjectNode, discriminatorPropertyValueOpt, jsonSchema)
                            }
                        }
                    }
                }
            }
        }
    }

    public func walk(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath, shouldValidateSchema: Bool): Unit {
        if (shouldValidateSchema && !refEq(node, NULL_NODE)) {
            validate(executionContext, node, rootNode, instanceLocation, true)
        } else {
            let schemasSize = schemas.size
            if (schemasSize == 0) {
                return
            }
            for (idx in 0..schemasSize) {
                // Walk through the schema
                schemas[idx].walk(executionContext, node, rootNode, instanceLocation, false)
            }
        }
    }

    public override func preloadJsonSchema(): Unit {
        preloadJsonSchemas(this.schemas)
    }
}
