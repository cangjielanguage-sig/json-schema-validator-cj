package jsonschemavalidator

import std.collection.ArrayList
import std.collection.HashSet
import std.collection.Set
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonArray
import stdx.encoding.json.JsonObject
import stdx.encoding.json.JsonKind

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
            let nodeType = TypeFactory.getValueNodeType(schemaNode, validationContext.getConfig())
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
    }

    public func validate(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath): Set<ValidationMessage> {
        return validate(executionContext, node, rootNode, instanceLocation, false)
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
    ): Set<ValidationMessage> {
        var childSchemaErrors: ?Set<ValidationMessage> = Option<Set<ValidationMessage>>.None
        if (schemas.isEmpty()) {
            return LazyHashSet<ValidationMessage>()
        }
        for (idx in 0..schemas.size) {
            let schema = schemas[idx]
            var localErrors: ?Set<ValidationMessage> = Option<Set<ValidationMessage>>.None
            if (walk) {
                localErrors = schema.walk(executionContext, node, rootNode, instanceLocation, true)
            } else {
                localErrors = schema.validate(executionContext, node, rootNode, instanceLocation)
            }
            if (let Some(localErrors) <- localErrors && localErrors.size > 0) { // cjlint-ignore !G.VAR.02 Prefer variable to follow the principle of minimizing scope.
                if (childSchemaErrors.isNone()) {
                    childSchemaErrors = LazyHashSet<ValidationMessage>()
                }
                childSchemaErrors?.add(all: localErrors)
            }

            if (this.validationContext.getConfig().isDiscriminatorKeywordEnabled()) {
                for (i in 0..jsonArray.size()) {
                    let jsonValueOpt = jsonArray.get(i)
                    if (let Some(jsonValue) <- jsonValueOpt && jsonValue.isJsObject()) {
                        if (let Some(jsonObject) <- (jsonValue as JsonObject)) {
                            if (let Some(currentDiscriminatorContext) <- executionContext
                                .getCurrentDiscriminatorContext() && let Some(refNode) <- jsonObject.get("$ref")) {
                                let refPath = refNode.asString().getValue()
                                if (let Some(discriminatorObjectNode) <- currentDiscriminatorContext
                                    .getDiscriminatorForPath(refPath) && let Some(parentSchemaNonNull) <- parentSchema) {
                                    BaseJsonValidator.registerAndMergeDiscriminator(currentDiscriminatorContext,
                                        discriminatorObjectNode, parentSchemaNonNull, instanceLocation)
                                    // now we have to check whether we have hit the right target
                                    if (let Some(discriminatorProperty) <- discriminatorObjectNode.get("propertyName") &&
                                        let Some(jsonSchema) <- this.parentSchema) {
                                        let discriminatorPropertyName = discriminatorProperty.asString().getValue()
                                        let discriminatorPropertyValueOpt = node.tryStringField(
                                            discriminatorPropertyName)
                                        BaseJsonValidator.checkDiscriminatorMatch(currentDiscriminatorContext,
                                            discriminatorObjectNode, discriminatorPropertyValueOpt, jsonSchema)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        childSchemaErrors.getOrDefault({=> LazyHashSet<ValidationMessage>()})
    }

    public func walk(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath, shouldValidateSchema: Bool): Set<ValidationMessage> {
        if (shouldValidateSchema && !refEq(node, NULL_NODE)) {
            return validate(executionContext, node, rootNode, instanceLocation, true)
        }
        if (this.schemas.isEmpty()) {
            return LazyHashSet<ValidationMessage>()
        }
        for (idx in 0..this.schemas.size) {
            let schema = this.schemas[idx]
            // Walk through the schema
            schema.walk(executionContext, node, rootNode, instanceLocation, false);
        }
        return LazyHashSet<ValidationMessage>()
    }

    public override func preloadJsonSchema(): Unit {
        preloadJsonSchemas(this.schemas)
    }
}
