package jsonschemavalidator

import stdx.encoding.json.JsonValue
import std.collection.Set
import std.collection.HashSet
import std.collection.Map
import std.collection.HashMap
import stdx.log.Logger
import stdx.log.getGlobalLogger
import std.core.StringBuilder

public class RefValidator <: BaseJsonValidator & ReferenceValidator {
    private static let LOGGER: Logger = getGlobalLogger()
    private static let REF_CURRENT: String = "#"

    private let schema: JsonSchemaRef

    public static let newInstance: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => RefValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.REF),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let validatorKeyword: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.REF,
        newInstance
    )
    // cjlint-ignore -start !G.FUN.02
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
        // The evaluationPath is used to derive the keywordLocation
        let refValueOriginal = refValue
        if (!refValue.startsWith(REF_CURRENT)) {
            // This will be the uri extracted from the refValue (this may be a relative or absolute uri).
            let refUri = PathUtils.extractPath(refValue)

            // This will determine the correct absolute uri for the refUri. This decision will take into
            // account the current uri of the parent schema.
            let schemaUriFinal = resolve(parentSchema, refUri)
            let schemaLocation = SchemaLocation.of(schemaUriFinal)
            // This should retrieve schemas regardless of the protocol that is in the uri.
            return JsonSchemaRef(
                {
                    =>
                    let index = refValue.indexOf(REF_CURRENT) ?? -1
                    var schemaResource = validationContext.getSchemaResources().get(schemaUriFinal)
                    if (schemaResource.isNone()) {
                        let schemaResource = validationContext
                            .getJsonSchemaFactory()
                            .loadSchema(schemaLocation, validationContext.getConfig())
                        copySchemaResources(validationContext, schemaResource)
                        if (index < 0) {
                            return schemaResource.fromRef(parentSchema, evaluationPath)
                        } else {
                            let newRefValue = refValue[index..refValue.size]
                            let find = schemaLocation.getAbsoluteIri().toString() + newRefValue
                            let findSchemaResource = validationContext.getSchemaResources().get(find)
                            if (findSchemaResource.isNone()) {
                                let dynamicSchema = validationContext.getDynamicAnchors().get(find)
                                if (let Some(dynamic) <- dynamicSchema) {
                                    return dynamic.fromRef(parentSchema, evaluationPath)
                                } else {
                                    let resolvedSchema = getJsonSchema(schemaResource, validationContext, newRefValue,
                                        refValueOriginal, evaluationPath)
                                    if (let Some(resolved) <- resolvedSchema) {
                                        return resolved.fromRef(parentSchema, evaluationPath)
                                    } else {
                                        return None
                                    }
                                }
                            } else {
                                return findSchemaResource.getOrThrow().fromRef(parentSchema, evaluationPath)
                            }
                        }
                    } else {
                        if (index < 0) {
                            return schemaResource.getOrThrow().fromRef(parentSchema, evaluationPath)
                        } else {
                            let newRefValue = refValue[index..refValue.size]
                            let find = schemaLocation.getAbsoluteIri().toString() + newRefValue
                            let findSchemaResource = validationContext.getSchemaResources().get(find)
                            if (findSchemaResource.isNone()) {
                                let dynamicSchema = validationContext.getDynamicAnchors().get(find)
                                if (let Some(dynamic) <- dynamicSchema) {
                                    return dynamic.fromRef(parentSchema, evaluationPath)
                                } else {
                                    let resolvedSchema = getJsonSchema(schemaResource.getOrThrow(), validationContext,
                                        newRefValue, refValueOriginal, evaluationPath)
                                    if (let Some(resolved) <- resolvedSchema) {
                                        return resolved.fromRef(parentSchema, evaluationPath)
                                    } else {
                                        return None
                                    }
                                }
                            } else {
                                return findSchemaResource.getOrThrow().fromRef(parentSchema, evaluationPath)
                            }
                        }
                    }
                }
            )
        } else if (PathUtils.isAnchorFragment(refValue)) {
            let absoluteIri = resolve(parentSchema, refValue)
            // Schema resource needs to update the parent and evaluation path
            return JsonSchemaRef(
                {
                    =>
                    let schemaResource = validationContext.getSchemaResources().get(absoluteIri)
                    if (schemaResource.isNone()) {
                        let dynamicSchema = validationContext.getDynamicAnchors().get(absoluteIri)
                        if (dynamicSchema.isNone()) {
                            let resolvedSchema = getJsonSchema(parentSchema, validationContext, refValue,
                                refValueOriginal, evaluationPath)
                            if (let Some(resolved) <- resolvedSchema) {
                                return resolved.fromRef(parentSchema, evaluationPath)
                            } else {
                                return None
                            }
                        } else {
                            return dynamicSchema.getOrThrow().fromRef(parentSchema, evaluationPath)
                        }
                    } else {
                        return schemaResource.getOrThrow().fromRef(parentSchema, evaluationPath)
                    }
                }
            )
        }

        if (refValue == REF_CURRENT) {
            return JsonSchemaRef({
                => parentSchema.findSchemaResourceRoot().fromRef(parentSchema, evaluationPath)
            })
        }

        return JsonSchemaRef(
            {
                =>
                let resolvedSchema = getJsonSchema(parentSchema, validationContext, refValue, refValueOriginal,
                    evaluationPath)
                if (let Some(schema) <- resolvedSchema) {
                    return schema.fromRef(parentSchema, evaluationPath)
                } else {
                    return None
                }
            }
        )
    }

    private static func copySchemaResources(validationContext: ValidationContext, schemaResource: JsonSchema): Unit {
        let resourceContext = schemaResource.getValidationContext()
        if (!resourceContext.getSchemaResources().isEmpty()) {
            let schemaResources = validationContext.getSchemaResources()
            for ((key, value) in resourceContext.getSchemaResources()) {
                schemaResources.add(key, value)
            }
        }
        if (!resourceContext.getSchemaReferences().isEmpty()) {
            let schemaReferences = validationContext.getSchemaReferences()
            for ((key, value) in resourceContext.getSchemaReferences()) {
                schemaReferences.add(key, value)
            }
        }
        if (!resourceContext.getDynamicAnchors().isEmpty()) {
            let dynamicAnchors = validationContext.getDynamicAnchors()
            for ((key, value) in resourceContext.getDynamicAnchors()) {
                dynamicAnchors.add(key, value)
            }
        }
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

    private static func getJsonSchema(parent: JsonSchema, validationContext: ValidationContext, refValue: String,
        refValueOriginal: String, evaluationPath: JsonNodePath): ?JsonSchema {
        // This should be processing json pointer fragments only
        let fragment = JsonNodePath.fromString(refValue)
        let schemaReference = resolve(parent, refValueOriginal)
        // ConcurrentHashMap computeIfAbsent does not allow calls that result in a
        // recursive update to the map.
        // The getSubSchema potentially recurses to call back to getJsonSchema again
        let result = validationContext.getSchemaReferences().get(schemaReference)
        if (result.isNone()) {
            // acquire lock on shared factory object to prevent deadlock
            let factory = validationContext.getJsonSchemaFactory()
            let resolvedResult = validationContext.getSchemaReferences().get(schemaReference)
            if (resolvedResult.isNone()) {
                let subSchema = parent.getSubSchema(fragment)
                if (let Some(schemaObj) <- subSchema) {
                    validationContext.getSchemaReferences().add(schemaReference, schemaObj)
                    return schemaObj
                }
                return None
            } else {
                return resolvedResult
            }
        }
        return result
    }

    public override func validate(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath): Set<ValidationMessage> {
        logDebug(executionContext, node, rootNode, instanceLocation)
        let refSchema = this.schema.getSchema()
        return if (let Some(schemaObj) <- refSchema) {
            schemaObj.validate(executionContext, node, rootNode, instanceLocation)
        } else {
            let validationMessage = message()
                .setType(ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.REF).getErrorCodeValue())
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
                .setType(ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.REF).getErrorCodeValue())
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
