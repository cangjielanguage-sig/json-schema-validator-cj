package jsonschemavalidator

import stdx.encoding.json.JsonValue
import std.collection.Set
import std.collection.HashSet
import std.collection.Map
import std.collection.HashMap
import std.core.StringBuilder

public class DynamicRefValidator <: BaseJsonValidator & ReferenceValidator {
    public static var validateCounter: Int64 = 0
    private let schema: JsonSchemaRef

    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => DynamicRefValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.DYNAMIC_REF),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.DYNAMIC_REF,
        NEW_INSTANCE
    )

    /**
     * @throws InvalidSchemaRefException when a referenced schema cannot be resolved
     * @throws JsonSchemaException for invalid schema structure or circular references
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

        let refValue = schemaNode.tryAsString() ?? String.empty
        this.schema = getRefSchema(parentSchema.getOrDefault({=> throw Exception("parentSchema is None")}),
            validationContext, refValue, evaluationPath)
    }

    static func getRefSchema(parentSchema: JsonSchema, validationContext: ValidationContext, refValue: String,
        evaluationPath: JsonNodePath): JsonSchemaRef {
        let refSchema = getRefSchemaInternal(parentSchema, validationContext, refValue, evaluationPath)
        return if (validationContext.getConfig().isCacheRefs()) {
            CachedJsonSchemaRef(refSchema)
        } else {
            refSchema
        }
    }

    /**
     * @throws Exception when parentSchema is None
     */
    private static func getRefSchemaInternal(parentSchema: JsonSchema, validationContext: ValidationContext,
        refValue: String, evaluationPath: JsonNodePath): JsonSchemaRef {
        let ref = resolve(parentSchema, refValue) // cjlint-ignore !G.VAR.02 Prefer variable 'ref' to follow the principle of minimizing scope.
        return JsonSchemaRef(
            {
                =>
                    var refSchema = validationContext.getDynamicAnchors().get(ref)
                    if (refSchema.isNone()) { // cjlint-ignore !G.FUN.01 The maximum depth of nested code blocks in a lambda expression is recommended to be no more than 4 levels.
                        // This is a $dynamicRef without a matching $dynamicAnchor
                        // A $dynamicRef without a matching $dynamicAnchor in the same schema resource
                        // behaves like a normal $ref to $anchor
                        // A $dynamicRef without anchor in fragment behaves identical to $ref
                        let refSchemaRef = RefValidator.getRefSchema(parentSchema, validationContext, refValue,
                            evaluationPath)
                        if (let Some(schema) <- refSchemaRef.getSchema()) {
                            refSchema = schema
                        }
                    } else {
                        // Check parents
                        var base = parentSchema
                        // cjlint-ignore -start !G.VAR.02
                        let anchor = "#${PathUtils.extractFragment(ref)}"
                        var absoluteIri = PathUtils.extractPath(ref)
                        // cjlint-ignore -end !G.VAR.02

                        while (base.getEvaluationParentSchema().isSome()) {
                            base = base
                                .getEvaluationParentSchema()
                                .getOrDefault({=> throw Exception("base.getEvaluationParentSchema() is None")})
                            let baseAbsoluteIri = base.getSchemaLocation().getAbsoluteIri().toString()
                            if (absoluteIri != baseAbsoluteIri) {
                                absoluteIri = baseAbsoluteIri
                                let parentRef = SchemaLocation.resolveStatic(base.getSchemaLocation(), anchor)
                                let parentRefSchema = validationContext.getDynamicAnchors().get(parentRef)
                                if (let Some(schema) <- parentRefSchema) {
                                    refSchema = schema
                                }
                            }
                        }
                    }
                    if (let Some(schema) <- refSchema) {
                        refSchema = schema.fromRef(parentSchema, evaluationPath)
                    }
                    return refSchema
            }
        )
    }

    /**
     * @throws Exception when parentSchema is None
     */
    private static func resolve(parentSchema: JsonSchema, refValue: String): String {
        // $ref prevents a sibling $id from changing the base uri
        let base = if (parentSchema.getId().isSome() && parentSchema.getParentSchema().isSome()) {
            parentSchema.getParentSchema().getOrDefault({=> throw Exception("parentSchema.getParentSchema() is None")})
        } else {
            parentSchema
        }
        return SchemaLocation.resolveStatic(base.getSchemaLocation(), refValue)
    }

    /**
     * @throws InvalidSchemaRefException when a referenced schema cannot be resolved
     */
    public override func validate(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath): Unit {
        validateCounter = validateCounter + 1
        logDebug(executionContext, node, rootNode, instanceLocation)
        let refSchema = this.schema.getSchema()
        if (let Some(schemaObj) <- refSchema) {
            schemaObj.validate(executionContext, node, rootNode, instanceLocation)
        } else {
            let validationMessage = message()
                .setType(
                    ValidatorTypeCodeValues
                        .getErrorMessageType(ValidatorTypeCodeValues.DYNAMIC_REF)
                        .getErrorCodeValue())
                .setCode("internal.unresolvedRef")
                .setMessage("{0}: Reference {1} cannot be resolved")
                .setInstanceLocation(instanceLocation)
                .setEvaluationPath(getEvaluationPath())
                .setArguments([schemaNode.tryAsString() ?? String.empty])
                .build()
            throw InvalidSchemaRefException(validationMessage)
        }
    }

    /**
     * @throws InvalidSchemaRefException when a referenced schema cannot be resolved
     */
    public override func walk(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath, shouldValidateSchema: Bool): Unit {
        logDebug(executionContext, node, rootNode, instanceLocation)
        // This is important because if we use same JsonSchemaFactory for creating multiple JSONSchema instances,
        // these schemas will be cached along with config. We have to replace the config for cached $ref references
        // with the latest config. Reset the config.
        if (let Some(refSchema) <- this.schema.getSchema()) {
            if (refEq(node, NULL_NODE)) {
                // Check for circular dependency
                let circularDependency = checkRefValidatorCircularDependency(refSchema)
                if (circularDependency) {
                    return
                }
            }
            refSchema.walk(executionContext, node, rootNode, instanceLocation, shouldValidateSchema)
        } else {
            let validationMessage = message()
                .setType(
                    ValidatorTypeCodeValues
                        .getErrorMessageType(ValidatorTypeCodeValues.DYNAMIC_REF)
                        .getErrorCodeValue())
                .setCode("internal.unresolvedRef")
                .setMessage("{0}: Reference {1} cannot be resolved")
                .setInstanceLocation(instanceLocation)
                .setEvaluationPath(getEvaluationPath())
                .setArguments([schemaNode.tryAsString() ?? String.empty])
                .build()
            throw InvalidSchemaRefException(validationMessage)
        }
    }

    public func getSchemaRef(): JsonSchemaRef {
        return this.schema
    }

    /**
     * @throws JsonSchemaException when preloading referenced schemas fails
     */
    public override func preloadJsonSchema(): Unit {
        try {
            if (let Some(jsonSchema) <- this.schema.getSchema()) {
                // Check for circular dependency
                // Only one cycle is pre-loaded
                // The rest of the cycles will load at execution time depending on the input
                // data
                // cjlint-ignore -start !G.VAR.02
                let schemaLocation = jsonSchema.getSchemaLocation()
                // cjlint-ignore -end !G.VAR.02
                var check = jsonSchema
                var circularDependency = false
                var depth = 0
                while (check.getEvaluationParentSchema().isSome()) {
                    depth++
                    check = check
                        .getEvaluationParentSchema()
                        .getOrDefault({=> throw Exception("check.getEvaluationParentSchema() is None")})
                    if (check.getSchemaLocation() == schemaLocation) {
                        circularDependency = true
                        break
                    }
                }
                if (this.validationContext.getConfig().isCacheRefs() && !circularDependency && depth <
                    this.validationContext.getConfig().getPreloadJsonSchemaRefMaxNestingDepth()) {
                    jsonSchema.initializeValidators()
                }
            }
        } catch (e: Exception) {
            throw if (e is JsonSchemaException) {
                e
            } else {
                JsonSchemaException(e.message)
            }
        }
    }
}
