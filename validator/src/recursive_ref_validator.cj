package jsonschemavalidator

import stdx.encoding.json.JsonValue
import std.collection.Set
import std.collection.HashSet
import std.collection.Map
import std.collection.HashMap
import std.core.StringBuilder

public class RecursiveRefValidator <: BaseJsonValidator & ReferenceValidator {
    private static const RECURSIVE_REF_VALUE = "#"

    public static var validateCounter: Int64 = 0


    private let schema: JsonSchemaRef

    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => RecursiveRefValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.RECURSIVE_REF),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.RECURSIVE_REF,
        NEW_INSTANCE
    )

    /**
     * @throws JsonSchemaException when $recursiveRef value is invalid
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
        if (refValue != RECURSIVE_REF_VALUE) {
            let validationMessage = message()
                .setType(
                    ValidatorTypeCodeValues
                        .getErrorMessageType(ValidatorTypeCodeValues.RECURSIVE_REF)
                        .getErrorCodeValue())
                .setCode("internal.invalidRecursiveRef")
                .setMessage("{0}: The value of a $recursiveRef must be '#' but is '{1}'")
                .setInstanceLocation(schemaLocation.getJsonPointer())
                .setInstanceNode(schemaNode)
                .setEvaluationPath(evaluationPath)
                .setArguments([refValue])
                .build()
            throw JsonSchemaException(validationMessage)
        }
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

    private static func getRefSchemaInternal(parentSchema: JsonSchema, validationContext: ValidationContext,
        refValue: String, evaluationPath: JsonNodePath): JsonSchemaRef {
        return JsonSchemaRef({
            => getSchema(parentSchema, validationContext, refValue, evaluationPath)
        })
    }

    /**
     * @throws Exception when parentSchema is None
     */
    static func getSchema(parentSchema: JsonSchema, _: ValidationContext, _: String, evaluationPath: JsonNodePath): ?JsonSchema {
        let refSchema = parentSchema.findSchemaResourceRoot() // Get the document

        var current = refSchema
        // cjlint-ignore -start !G.VAR.02
        var base = current.getSchemaLocation().getAbsoluteIri().toString()
        var baseCheck: String = String.empty
        // cjlint-ignore -end !G.VAR.02

        if (current.isRecursiveAnchor()) {
            // Check dynamic scope
            while (current.getEvaluationParentSchema().isSome()) {
                current = current
                    .getEvaluationParentSchema()
                    .getOrDefault({=> throw Exception("current.getEvaluationParentSchema() is None")})
                baseCheck = current.getSchemaLocation().getAbsoluteIri().toString()
                if (base != baseCheck) {
                    base = baseCheck
                    // Check if it has a dynamic anchor
                    let check = current.findSchemaResourceRoot()
                    if (check.isRecursiveAnchor()) {
                        return check.fromRef(parentSchema, evaluationPath)
                    }
                }
            }
        }

        refSchema.fromRef(parentSchema, evaluationPath)
    }

    /**
     * @throws InvalidSchemaRefException when $recursiveRef cannot be resolved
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
                        .getErrorMessageType(ValidatorTypeCodeValues.RECURSIVE_REF)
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
     * @throws InvalidSchemaRefException when $recursiveRef cannot be resolved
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
                        .getErrorMessageType(ValidatorTypeCodeValues.RECURSIVE_REF)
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
     * @throws JsonSchemaException when preloading referenced schema fails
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
