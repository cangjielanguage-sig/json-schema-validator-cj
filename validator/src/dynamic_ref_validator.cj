package jsonschemavalidator

import stdx.encoding.json.JsonValue
import std.collection.Set
import std.collection.HashSet
import std.collection.Map
import std.collection.HashMap
import stdx.log.Logger
import stdx.log.getGlobalLogger
import std.core.StringBuilder

public class DynamicRefValidator <: BaseJsonValidator & ReferenceValidator {
    private static let LOGGER: Logger = getGlobalLogger()

    private let schema: JsonSchemaRef

    public static let newInstance: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => DynamicRefValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.DYNAMIC_REF),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let validatorKeyword: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.DYNAMIC_REF,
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

        let refValue = schemaNode.tryAsString() ?? ""
        this.schema = getRefSchema(parentSchema.getOrThrow(), validationContext, refValue, evaluationPath)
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
        let ref = resolve(parentSchema, refValue)
        return JsonSchemaRef(
            {
                =>
                let refSchema = validationContext.getDynamicAnchors().get(ref)
                if (refSchema.isNone()) {
                    // This is a $dynamicRef without a matching $dynamicAnchor
                    // A $dynamicRef without a matching $dynamicAnchor in the same schema resource
                    // behaves like a normal $ref to $anchor
                    // A $dynamicRef without anchor in fragment behaves identical to $ref
                    let refSchema = RefValidator.getRefSchema(parentSchema, validationContext, refValue, evaluationPath)
                    if (let Some(schema) <- refSchema.getSchema()) {
                        return schema
                    } else {
                        return None
                    }
                } else {
                    // Check parents
                    var base = parentSchema
                    let anchor = PathUtils.extractFragment(ref)
                    var absoluteIri = PathUtils.extractPath(ref)

                    while (base.getEvaluationParentSchema().isSome()) {
                        base = base.getEvaluationParentSchema().getOrThrow()
                        let baseAbsoluteIri = base.getSchemaLocation().getAbsoluteIri().toString()
                        if (baseAbsoluteIri != absoluteIri) {
                            absoluteIri = baseAbsoluteIri
                            let parentRef = SchemaLocation.resolveStatic(base.getSchemaLocation(), anchor)
                            let parentRefSchema = validationContext.getDynamicAnchors().get(parentRef)
                            if (let Some(schema) <- parentRefSchema) {
                                return schema
                            }
                        }
                    }

                    return refSchema
                }
            }
        )
    }

    private static func resolve(parentSchema: JsonSchema, refValue: String): String {
        // $ref prevents a sibling $id from changing the base uri
        let base = if (parentSchema.getId().isSome() && parentSchema.getParentSchema().isSome()) {
            parentSchema.getParentSchema().getOrThrow()
        } else {
            parentSchema
        }
        return SchemaLocation.resolveStatic(base.getSchemaLocation(), refValue)
    }

    public override func validate(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath): Set<ValidationMessage> {
        logDebug(executionContext, node, rootNode, instanceLocation)
        let refSchema = this.schema.getSchema()
        return if (let Some(schemaObj) <- refSchema) {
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
                .setArguments([schemaNode.tryAsString() ?? ""])
                .build()
            throw InvalidSchemaRefException(validationMessage)
        }
    }

    public override func walk(executionContext: ExecutionContext, node: JsonValue, rootNode: ?JsonValue,
        instanceLocation: JsonNodePath, shouldValidateSchema: Bool): Set<ValidationMessage> {
        logDebug(executionContext, node, rootNode, instanceLocation)
        // This is important because if we use same JsonSchemaFactory for creating multiple JSONSchema instances,
        // these schemas will be cached along with config. We have to replace the config for cached $ref references
        // with the latest config. Reset the config.
        let refSchema = this.schema.getSchema()
        if (refSchema.isNone()) {
            let validationMessage = message()
                .setType(
                    ValidatorTypeCodeValues
                        .getErrorMessageType(ValidatorTypeCodeValues.DYNAMIC_REF)
                        .getErrorCodeValue())
                .setCode("internal.unresolvedRef")
                .setMessage("{0}: Reference {1} cannot be resolved")
                .setInstanceLocation(instanceLocation)
                .setEvaluationPath(getEvaluationPath())
                .setArguments([schemaNode.tryAsString() ?? ""])
                .build()
            throw InvalidSchemaRefException(validationMessage)
        }
        // TODO node is always non none. Probably we will use a constant null node
        // if (node.isNone()) {
        //     // Check for circular dependency
        //     let schemaLocation = refSchema.getOrThrow().getSchemaLocation()
        //     var check = refSchema.getOrThrow()
        //     var circularDependency = false
        //     while (check.getEvaluationParentSchema().isSome()) {
        //         check = check.getEvaluationParentSchema().getOrThrow()
        //         if (check.getSchemaLocation() == schemaLocation) {
        //             circularDependency = true
        //             break
        //         }
        //     }
        //     if (circularDependency) {
        //         return HashSet<ValidationMessage>()
        //     }
        // }
        return refSchema.getOrThrow().walk(executionContext, node, rootNode, instanceLocation, shouldValidateSchema)
    }

    public func getSchemaRef(): JsonSchemaRef {
        return this.schema
    }

    public override func preloadJsonSchema(): Unit {
        let jsonSchema = try {
            this.schema.getSchema()
        } catch (e: JsonSchemaException) {
            throw e
        } catch (e: Exception) {
            throw JsonSchemaException(e.message)
        }
        // Check for circular dependency
        // Only one cycle is pre-loaded
        // The rest of the cycles will load at execution time depending on the input
        // data
        let schemaLocation = jsonSchema.getOrThrow().getSchemaLocation()
        var check = jsonSchema.getOrThrow()
        var circularDependency = false
        var depth = 0
        while (check.getEvaluationParentSchema().isSome()) {
            depth++
            check = check.getEvaluationParentSchema().getOrThrow()
            if (check.getSchemaLocation() == schemaLocation) {
                circularDependency = true
                break
            }
        }
        if (this.validationContext.getConfig().isCacheRefs() && !circularDependency
            && depth < this.validationContext.getConfig().getPreloadJsonSchemaRefMaxNestingDepth()) {
            jsonSchema.getOrThrow().initializeValidators()
        }
    }
}
