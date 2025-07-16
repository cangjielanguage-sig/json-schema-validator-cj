package jsonschemavalidator

import std.collection.Set
import std.collection.HashSet
import std.collection.HashMap
import std.collection.ArrayList
import std.collection.List
import std.collection.Map
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonNull
import stdx.encoding.json.JsonObject

public class PropertiesValidator <: BaseJsonValidator {
    public static let PROPERTY: String = "properties"

    private let schemas: HashMap<String, JsonSchema>
    private var hasUnevaluatedPropertiesValidator: ?Bool = None

    public static let newInstance: ValidatorFactory = {
        schemaLocation: SchemaLocation, evaluationPath: JsonNodePath, schemaNode: JsonValue, parentSchema: ?JsonSchema, 
        validationContext: ValidationContext => PropertiesValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.PROPERTIES),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }

    public static let validatorKeyword: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.PROPERTIES,
        newInstance
    )

    public init(
        errorMessageType: ErrorMessageType,
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: ?JsonSchema,
        validationContext: ValidationContext
    ) {
        super(schemaLocation, evaluationPath, schemaNode, parentSchema, errorMessageType, validatorKeyword,
            validationContext)

        schemas = HashMap<String, JsonSchema>()

        // Parse schema node to extract property schemas
        schemaNode.tryObjectFields {
            pname, pvalue => if (pvalue.isJsObject() || pvalue.isJsBool()) {
                let propertySchema = validationContext.newSchema(
                    schemaLocation.append(pname),
                    evaluationPath.append(pname),
                    pvalue,
                    parentSchema
                )
                schemas.add(pname, propertySchema)
            }
        }
    }

    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Set<ValidationMessage> {
        return validate(executionContext, node, rootNode, instanceLocation, false)
    }

    protected func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        walk: Bool
    ): Set<ValidationMessage> {
        logDebug(executionContext, node, rootNode, instanceLocation)

        var errors: Set<ValidationMessage> = HashSet<ValidationMessage>()
        var matchedInstancePropertyNames: Set<String> = HashSet<String>()
        let collectAnnotations = collectAnnotations() || collectAnnotations(executionContext)
        for ((propertyName, propertySchema) in schemas) {
            if (let Some(propertyNode) <- node.tryNestedField(propertyName)) {
                let path = instanceLocation.append(propertyName)
                if (collectAnnotations) {
                    matchedInstancePropertyNames.add(propertyName)
                }
                if (!walk) {
                    // Validate the child element(s)
                    let result = propertySchema.validate(executionContext, propertyNode, rootNode, path)
                    errors.add(all: result)
                } else {
                    // Check if walker is enabled. If it is enabled it is up to the walker implementation to decide about the validation.
                    walkSchema(executionContext, propertyName, propertySchema, node, rootNode, instanceLocation, true,
                        errors, this.validationContext.getConfig().getPropertyWalkListenerRunner())
                }
            } else {
                if (walk) {
                    // This tries to make the walk listener consistent between when validation is
                    // enabled or disabled as when validation is disabled it will walk where node is
                    // null.
                    // The actual walk needs to be skipped as the validators assume that node is not
                    // null.
                    walkSchema(executionContext, propertyName, propertySchema, node, rootNode, instanceLocation, true,
                        errors, this.validationContext.getConfig().getPropertyWalkListenerRunner())
                }
            }
        }

        if (collectAnnotations) {
            executionContext
                .getAnnotations()
                .add(
                    JsonNodeAnnotationBuilder()
                        .setInstanceLocation(instanceLocation)
                        .setEvaluationPath(evaluationPath)
                        .setSchemaLocation(schemaLocation)
                        .setKeyword(getKeyword())
                        .setValue(JsonNodeAnnotationValue.SetValue(matchedInstancePropertyNames))
                        .build())
        }
        return errors
    }

    public override func walk(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        shouldValidateSchema: Bool
    ): Set<ValidationMessage> {
        var validationMessages = HashSet<ValidationMessage>()

        if (validationContext.getConfig().getApplyDefaultsStrategy().shouldApplyPropertyDefaults() && node.isJsObject()) {
            applyPropertyDefaults(node)
        }

        if (shouldValidateSchema) {
            validationMessages.add(all: validate(executionContext, node, rootNode, instanceLocation, true))
        } else {
            let propertyWalkListenerRunner = this.validationContext.getConfig().getPropertyWalkListenerRunner()
            for ((propertyName, propertySchema) in schemas) {
                walkSchema(executionContext, propertyName, propertySchema, node, rootNode, instanceLocation,
                    shouldValidateSchema, validationMessages, propertyWalkListenerRunner)
            }
        }
        return validationMessages
    }

    private func collectAnnotations(): Bool {
        return getHasUnevaluatedPropertiesValidator()
    }

    private func getHasUnevaluatedPropertiesValidator(): Bool {
        if (hasUnevaluatedPropertiesValidator.isNone()) {
            hasUnevaluatedPropertiesValidator = hasAdjacentKeywordInEvaluationPath("unevaluatedProperties")
        }
        return hasUnevaluatedPropertiesValidator ?? false
    }

    private func applyPropertyDefaults(node: JsonValue): Unit {
        for ((propertyName, propertySchema) in schemas) {
            let propertyNode = node.tryObjectField(propertyName)
            let defaultNode = getDefaultNode(propertySchema)

            if (defaultNode.isNone()) {
                continue
            }

            let applyDefault = propertyNode.isNone() || (node.tryNullField(propertyName).isSome() &&
                validationContext.getConfig().getApplyDefaultsStrategy().shouldApplyPropertyDefaultsIfNull())

            if (applyDefault) {
                (node as JsonObject).getOrThrow().put(propertyName, defaultNode.getOrThrow())
            }
        }
    }

    private static func getDefaultNode(schema: JsonSchema): ?JsonObject {
        let result = schema.getSchemaNode().tryObjectField("default")
        if (result.isNone()) {
            if (let Some(schemaRef) <- JsonSchemaRefs.from(schema)) {
                return getDefaultNode(schemaRef.getSchema().getOrThrow())
            }
        }
        return result
    }

    //cjlint-ignore -start !G.FUN.01 - The function 'walkSchema' is recommended to have no more than 5 parameters.
    private func walkSchema(
        executionContext: ExecutionContext,
        propertyName: String,
        propertySchema: JsonSchema,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        shouldValidateSchema: Bool,
        validationMessages: Set<ValidationMessage>,
        propertyWalkListenerRunner: WalkListenerRunner
    ): Unit {
        let propertyNode = node.tryObjectField(propertyName)
        let path = instanceLocation.append(propertyName)

        let executeWalk = propertyWalkListenerRunner.runPreWalkListeners(
            executionContext,
            ValidatorTypeCodeValues.PROPERTIES,
            propertyNode ?? JsonNull(),
            rootNode,
            path,
            propertySchema
        )

        let updatedPropertyNode = if (propertyNode.isNone() && node.isJsObject()) {
            // Attempt to get the property node again in case the propertyNode was updated
            node.tryObjectField(propertyName)
        } else {
            propertyNode
        }

        if (executeWalk) {
            validationMessages.add(
                all: propertySchema.walk(executionContext, updatedPropertyNode ?? JsonNull(), rootNode, path,
                    shouldValidateSchema))
        }

        propertyWalkListenerRunner.runPostWalkListeners(
            executionContext,
            ValidatorTypeCodeValues.PROPERTIES,
            updatedPropertyNode ?? JsonNull(),
            rootNode,
            path,
            propertySchema,
            validationMessages
        )
    }
    //cjlint-ignore -end !G.FUN.01

    public func getSchemas(): Map<String, JsonSchema> {
        schemas
    }

    public override func preloadJsonSchema(): Unit {
        preloadJsonSchemas(schemas.values())
        collectAnnotations() // cache the flag
    }
}
