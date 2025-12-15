package jsonschemavalidator

import stdx.encoding.json.JsonValue
import std.collection.Set
import std.collection.HashSet
import std.collection.Map
import std.collection.HashMap
import std.core.StringBuilder

public class RefValidator <: BaseJsonValidator & ReferenceValidator {
    private static const REF_CURRENT = "#"

    public static var validateCounter: Int64 = 0


    private let schema: JsonSchemaRef

    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => RefValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.REF),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.REF,
        NEW_INSTANCE
    )

    /**
     * @throws JsonSchemaException when $ref cannot be resolved or is invalid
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
     * @throws Exception when schema resource is not found
     */
    private static func getRefSchemaInternal( // cjlint-ignore !G.FUN.01 The function is recommended to have no more than 50 lines of code.
        parentSchema: JsonSchema, validationContext: ValidationContext,
        refValue: String, evaluationPath: JsonNodePath): JsonSchemaRef {
        // The evaluationPath is used to derive the keywordLocation
        let refValueOriginal = refValue
        if (!refValue.startsWith(REF_CURRENT)) {
            // This will be the uri extracted from the refValue (this may be a relative or absolute uri).
            let refUri = PathUtils.extractPath(refValue)

            // This will determine the correct absolute uri for the refUri. This decision will take into
            // account the current uri of the parent schema.
            let schemaUriFinal = resolve(parentSchema, refUri)
            // TODO: Remove cjling-ignore after fixing the Cangjie compiler issue
            // https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/88
            // Cangjie: cjlint generates misleading warning for the variable before lambda
            let schemaLocation = SchemaLocation.of(schemaUriFinal) // cjlint-ignore !G.VAR.02 Prefer variable to follow the principle of minimizing scope.

            // This should retrieve schemas regardless of the protocol that is in the uri.
            return JsonSchemaRef({
                => return getRefSchemaInternalLambda(parentSchema, validationContext, refValueOriginal, refValue,
                    evaluationPath, schemaUriFinal, schemaLocation)
            })
        } else if (PathUtils.isAnchorFragment(refValue)) {
            // TODO: Remove cjling-ignore after fixing the Cangjie compiler issue
            // https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/88
            // Cangjie: cjlint generates misleading warning for the variable before lambda
            let absoluteIri = resolve(parentSchema, refValue) // cjlint-ignore !G.VAR.02 Prefer variable to follow the principle of minimizing scope.

            // Schema resource needs to update the parent and evaluation path
            return JsonSchemaRef(
                {
                    =>
                        var schemaResource = validationContext.getSchemaResources().get(absoluteIri)
                        if (schemaResource.isNone()) {
                            schemaResource = validationContext.getDynamicAnchors().get(absoluteIri)
                        }
                        if (schemaResource.isNone()) {
                            schemaResource = getJsonSchema(parentSchema, validationContext, refValue, refValueOriginal,
                                evaluationPath)
                        }
                        if (let Some(schemaResource) <- schemaResource) {
                            return schemaResource.fromRef(parentSchema, evaluationPath)
                        } else {
                            return None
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

    /*
     * @throws Exception if resource is not found.
     */
    private static func getRefSchemaInternalLambda( // cjlint-ignore !G.FUN.01 The function is recommended to have no more than 5 parameters.
        parentSchema: JsonSchema, validationContext: ValidationContext,
        refValueOriginal: String, refValue: String, evaluationPath: JsonNodePath, schemaUriFinal: String,
        schemaLocation: SchemaLocation): ?JsonSchema {
        let index = refValue.indexOf(REF_CURRENT) ?? -1
        var schemaResource = validationContext.getSchemaResources().get(schemaUriFinal)
        if (schemaResource.isNone()) { // cjlint-ignore !G.FUN.01 The maximum depth of nested code blocks in a function is recommended to be no more than 4 levels.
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
                    return findSchemaResource
                        .getOrDefault({=> throw Exception("findSchemaResource is None")})
                        .fromRef(parentSchema, evaluationPath)
                }
            }
        } else {
            if (index < 0) {
                return schemaResource
                    .getOrDefault({=> throw Exception("schemaResource is None")})
                    .fromRef(parentSchema, evaluationPath)
            } else {
                let newRefValue = refValue[index..refValue.size]
                let find = schemaLocation.getAbsoluteIri().toString() + newRefValue
                let findSchemaResource = validationContext.getSchemaResources().get(find)
                if (findSchemaResource.isNone()) {
                    let dynamicSchema = validationContext.getDynamicAnchors().get(find)
                    if (let Some(dynamic) <- dynamicSchema) {
                        return dynamic.fromRef(parentSchema, evaluationPath)
                    } else {
                        let resolvedSchema = getJsonSchema(
                            schemaResource.getOrDefault({=> throw Exception("schemaResource is None")}),
                            validationContext, newRefValue, refValueOriginal, evaluationPath)
                        if (let Some(resolved) <- resolvedSchema) {
                            return resolved.fromRef(parentSchema, evaluationPath)
                        } else {
                            return None
                        }
                    }
                } else {
                    return findSchemaResource
                        .getOrDefault({=> throw Exception("findSchemaResource is None")})
                        .fromRef(parentSchema, evaluationPath)
                }
            }
        }
    }

    private static func copySchemaResources(validationContext: ValidationContext, schemaResource: JsonSchema): Unit {
        let resourceContext = schemaResource.getValidationContext()
        if (!resourceContext.getSchemaResources().isEmpty()) {
            // cjlint-ignore -start !G.VAR.02
            let schemaResources = validationContext.getSchemaResources()
            // cjlint-ignore -end !G.VAR.02
            for ((key, value) in resourceContext.getSchemaResources()) {
                schemaResources.add(key, value)
            }
        }
        if (!resourceContext.getSchemaReferences().isEmpty()) {
            // cjlint-ignore -start !G.VAR.02
            let schemaReferences = validationContext.getSchemaReferences()
            // cjlint-ignore -end !G.VAR.02
            for ((key, value) in resourceContext.getSchemaReferences()) {
                schemaReferences.add(key, value)
            }
        }
        if (!resourceContext.getDynamicAnchors().isEmpty()) {
            // cjlint-ignore -start !G.VAR.02
            let dynamicAnchors = validationContext.getDynamicAnchors()
            // cjlint-ignore -end !G.VAR.02
            for ((key, value) in resourceContext.getDynamicAnchors()) {
                dynamicAnchors.add(key, value)
            }
        }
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

    private static func getJsonSchema(parent: JsonSchema, validationContext: ValidationContext, refValue: String,
        refValueOriginal: String, _: JsonNodePath): ?JsonSchema {
        // This should be processing json pointer fragments only
        // cjlint-ignore -start !G.VAR.02
        let fragment = JsonNodePath.fromString(refValue)
        // cjlint-ignore -end !G.VAR.02
        let schemaReference = resolve(parent, refValueOriginal)
        // ConcurrentHashMap computeIfAbsent does not allow calls that result in a
        // recursive update to the map.
        // The getSubSchema potentially recurses to call back to getJsonSchema again
        let result = validationContext.getSchemaReferences().get(schemaReference)
        if (result.isNone()) {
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

    /**
     * @throws InvalidSchemaRefException when $ref cannot be resolved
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
                .setType(ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.REF).getErrorCodeValue())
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
     * @throws InvalidSchemaRefException when $ref cannot be resolved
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
                .setType(ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.REF).getErrorCodeValue())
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
            let jsonSchema = this.schema.getSchema()
            if (let Some(jsonSchema) <- jsonSchema) {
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
