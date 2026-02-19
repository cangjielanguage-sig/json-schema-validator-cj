package jsonschemavalidator

import std.collection.Set
import std.collection.HashSet
import std.collection.HashMap
import std.collection.Map
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import stdx.encoding.json.JsonString
import stdx.encoding.json.JsonObject
import stdx.encoding.json.JsonNull
import stdx.FCMPString
import stdx.StringCacheManager
import stdx.log.Logger
import stdx.log.LogLevel
import stdx.log.getGlobalLogger

public let NULL_NODE: JsonValue = JsonNull()

abstract class BaseJsonValidator <: ValidationMessageHandler & JsonValidator {
    public static let DISCRIMINATOR_WRAPPER: FCMPString = StringCacheManager.intern("discriminator")
    public static let DISCRIMINATOR_PROPERTY_WRAPPER: FCMPString = StringCacheManager.intern("propertyName")
    public static let SCHEMA_REF_WRAPPER: FCMPString = StringCacheManager.intern("$ref")
    public static let PROPERTIES_WRAPPER: FCMPString = StringCacheManager.intern("properties")
    public static let PATTERN_PROPERTIES_WRAPPER: FCMPString = StringCacheManager.intern("patternProperties")
    public static let UNEVALUATED_ITEMS_WRAPPER: FCMPString = StringCacheManager.intern("unevaluatedItems")
    public static let UNEVALUATED_PROPERTIES_WRAPPER: FCMPString = StringCacheManager.intern("unevaluatedProperties")
    public static let ID_WRAPPER: FCMPString = StringCacheManager.intern("id")
    public static let SCHEMA_WRAPPER: FCMPString = StringCacheManager.intern("$schema")
    public static let TYPE_WRAPPER: FCMPString = StringCacheManager.intern("type")
    public static let MAPPING_WRAPPER: FCMPString = StringCacheManager.intern("mapping")
    public static let CONTENT_ENCODING_WRAPPER: FCMPString = StringCacheManager.intern("contentEncoding")
    public static let DEFAULT_WRAPPER: FCMPString = StringCacheManager.intern("default")
    public static let NULLABLE_WRAPPER: FCMPString = StringCacheManager.intern("nullable")
    public static let PREFIX_ITEMS_WRAPPER: FCMPString = StringCacheManager.intern("prefixItems")
    public static let EXCLUSIVE_MAXIMUM_WRAPPER: FCMPString = StringCacheManager.intern("exclusiveMaximum")
    public static let EXCLUSIVE_MINIMUM_WRAPPER: FCMPString = StringCacheManager.intern("exclusiveMinimum")
    public static let MAX_CONTAINS_WRAPPER: FCMPString = StringCacheManager.intern("maxContains")
    public static let MIN_CONTAINS_WRAPPER: FCMPString = StringCacheManager.intern("minContains")
    public static let ITEMS_WRAPPER: FCMPString = StringCacheManager.intern("items")
    public static let COMPARATOR: (JsonValidator, JsonValidator) -> Ordering = {
        current, other =>
            let lhsName = current.getEvaluationPath().last()
            let rhsName = other.getEvaluationPath().last()

            if (lhsName == rhsName) {
                return Ordering.EQ
            }

            if (lhsName == PROPERTIES_WRAPPER) {
                return Ordering.LT
            }
            if (rhsName == PROPERTIES_WRAPPER) {
                return Ordering.GT
            }
            if (lhsName == PATTERN_PROPERTIES_WRAPPER) {
                return Ordering.LT
            }
            if (rhsName == PATTERN_PROPERTIES_WRAPPER) {
                return Ordering.GT
            }
            if (lhsName == UNEVALUATED_ITEMS_WRAPPER) {
                return Ordering.GT
            }
            if (rhsName == UNEVALUATED_ITEMS_WRAPPER) {
                return Ordering.LT
            }
            if (lhsName == UNEVALUATED_PROPERTIES_WRAPPER) {
                return Ordering.GT
            }
            if (rhsName == UNEVALUATED_PROPERTIES_WRAPPER) {
                return Ordering.LT
            }
            return Ordering.EQ // retain original schema definition order 
    }

    private static let LOGGER: Logger = getGlobalLogger()

    // Static variables for each root type
    private static let JSON_POINTER_ROOT: JsonNodePath = JsonNodePath.root(PathType.JsonPointer)
    private static let JSON_PATH_ROOT: JsonNodePath = JsonNodePath.root(PathType.JsonPath)
    private static let URI_REFERENCE_ROOT: JsonNodePath = JsonNodePath.root(PathType.UriReference)

    protected let suppressSubSchemaRetrieval: Bool
    protected let schemaNode: JsonValue
    protected let validationContext: ValidationContext

    public init(
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: ?JsonSchema,
        errorMessageType: ErrorMessageType,
        keyword: Keyword,
        validationContext: ValidationContext
    ) {
        this(schemaLocation, evaluationPath, schemaNode, parentSchema, errorMessageType, keyword, validationContext,
            false)
    }

    public init(
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: ?JsonSchema,
        errorMessageType: ErrorMessageType,
        keyword: ?Keyword,
        validationContext: ValidationContext,
        suppressSubSchemaRetrieval: Bool
    ) {
        super(
            errorMessageType,
            validationContext.getConfig().getErrorMessageKeyword(),
            keyword,
            parentSchema,
            schemaLocation,
            evaluationPath
        )

        this.validationContext = validationContext
        this.schemaNode = schemaNode
        this.suppressSubSchemaRetrieval = suppressSubSchemaRetrieval
    }

    public init(
        suppressSubSchemaRetrieval: Bool,
        schemaNode: JsonValue,
        validationContext: ValidationContext,
        errorMessageType: ErrorMessageType,
        errorMessageKeyword: ?String,
        keyword: ?Keyword,
        parentSchema: ?JsonSchema,
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        evaluationParentSchema: JsonSchema,
        errorMessage: ?Map<String, String>
    ) {
        super(
            errorMessageType,
            errorMessageKeyword,
            keyword,
            parentSchema,
            schemaLocation,
            evaluationPath,
            evaluationParentSchema,
            errorMessage
        )
        this.suppressSubSchemaRetrieval = suppressSubSchemaRetrieval
        this.schemaNode = schemaNode
        this.validationContext = validationContext
    }

    /**
     * Returns the root JsonNodePath for the specified path type.
     * This method provides convenient access to root paths for different path types.
     *
     * @param pathType the type of path to get the root for
     * @return the root JsonNodePath for the specified path type
     * @throws JsonSchemaException if the path type is not supported
     */
    protected func atRoot(): JsonNodePath {
        match (this.validationContext.getConfig().getPathType()) {
            case PathType.JsonPointer => return JSON_POINTER_ROOT
            case PathType.JsonPath => return JSON_PATH_ROOT
            case PathType.UriReference => return URI_REFERENCE_ROOT
        }
    }

    public open func validate(_: ExecutionContext, _: JsonValue, _: JsonValue, _: JsonNodePath): Unit {
        // Default implementation does nothing
    }

    public open func validate(executionContext: ExecutionContext, jsonNode: JsonValue): Unit {
        validate(executionContext, jsonNode, jsonNode, atRoot())
    }

    /**
     * Walk implementation so subclasses can override it.
     * Default: if not null node and shouldValidateSchema, run validate.
     */
    public open override func walk(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        shouldValidateSchema: Bool
    ): Unit {
        if (refEq(node, NULL_NODE)) {
            return
        }
        if (shouldValidateSchema) {
            validate(executionContext, node, rootNode, instanceLocation)
        }
    }

    /**
     * Preloads multiple JSON schemas from a collection. This method is used to preload schemas
     * that are referenced in the current schema, improving performance by loading them upfront
     * rather than on-demand during validation.
     *
     * @param schemas list of schemas to preload
     */
    public open func preloadJsonSchemas(schemas: Collection<JsonSchema>): Unit {
        if (schemas.isEmpty()) {
            return
        }
        for (schema in schemas) {
            schema.initializeValidators()
        }
    }

    protected open func message(): MessageSourceValidationMessageBuilder {
        super.message().setSchemaNode(this.schemaNode)
    }

    /**
     * Gets the schema node associated with this validator.
     */
    public func getSchemaNode(): JsonValue {
        return schemaNode
    }

    /**
     * Gets the validation context associated with this validator.
     */
    public func getValidationContext(): ValidationContext {
        return validationContext
    }

    /**
     * Gets whether sub-schema retrieval is suppressed.
     */
    public func isSuppressSubSchemaRetrieval(): Bool {
        return suppressSubSchemaRetrieval
    }

    /**
     * Gets the keyword associated with this validator.
     */
    public open func getKeyword(): String {
        if (let Some(keyword) <- keyword) {
            return keyword.getValue()
        }
        return String.empty
    }

    /**
     * Gets the parent schema associated with this validator.
     */
    protected open func getParentSchema(): ?JsonSchema {
        return parentSchema
    }

    /**
     * Static method to obtain a sub-schema node from a parent schema node.
     * This method navigates through the schema structure to find the specified sub-schema.
     *
     * @param schemaNode the parent schema node
     * @param validationContext the validation context
     * @return the sub-schema if found, or None if not found
     */
    public static func obtainSubSchemaNode(schemaNode: JsonValue, validationContext: ValidationContext): ?JsonSchema {
        match (schemaNode.kind()) {
            case JsonKind.JsObject =>
                let schemaObject = schemaNode.asObject()
                if (let Some(subSchema) <- schemaObject.get(ID_WRAPPER)) {
                    if (let Some(schema) <- schemaObject.get(SCHEMA_WRAPPER)) {
                        if (subSchema == schema) {
                            return Option.None
                        }
                    }
                    let text = (subSchema as JsonString)?.getValue()
                    if (let Some(nodeValue) <- text) {
                        // Use the ValidationContext to create a new schema at this location
                        let schemaLocation = SchemaLocation.of(nodeValue)
                        return validationContext
                            .getJsonSchemaFactory()
                            .getSchema(schemaLocation, validationContext.getConfig());
                    } else {
                        return Option.None
                    }
                }
            case _ =>
                // If not an object, return None
                return Option.None
        }
        return Option.None
    }

    /**
     * Fetches a sub-schema node by checking for an "id" field and retrieving the schema.
     * This method is similar to obtainSubSchemaNode but is an instance method that uses
     * the current validator's validation context.
     *
     * @return the sub-schema if found, or None if not found
     */
    public func fetchSubSchemaNode(): ?JsonSchema {
        return if (suppressSubSchemaRetrieval) {
            None
        } else {
            obtainSubSchemaNode(this.schemaNode, this.validationContext)
        }
    }

    /**
     * Gets the evaluation parent schema associated with this validator.
     */
    public open func getEvaluationParentSchema(): ?JsonSchema {
        return if (let Some(schema) <- evaluationParentSchema) {
            schema
        } else {
            getParentSchema()
        }
    }

    /**
     * Gets the type value of a field in a JSON node.
     * This method determines the type of a specific field within a JSON object.
     *
     * @param node the JSON node to check
     * @return the type of the field as a string, or "unknown" if not found
     */
    protected static func getNodeFieldType(node: JsonValue): ?String {
        match (node.kind()) {
            case JsonKind.JsObject =>
                let object = node.asObject()
                if (let Some(fieldValue) <- object.get(TYPE_WRAPPER)) {
                    return (fieldValue as JsonString)?.getValue()
                } else {
                    return None
                }
            case _ => return None
        }
    }

    public open func getEvaluationPath(): JsonNodePath {
        return evaluationPath
    }

    public open func getSchemaLocation(): SchemaLocation {
        return schemaLocation
    }

    /**
     * Rolls up all nested and compatible discriminators to the root discriminator of the type. Detects attempts to redefine
     * the <code>propertyName</code> or mappings.
     *
     * @param currentDiscriminatorContext the currently active {@link DiscriminatorContext}
     * @param discriminator               the discriminator to use for the check
     * @param schema                      the value of the <code>discriminator/propertyName</code> field
     * @param instanceLocation                          the logging prefix
     * @throw JsonSchemaException
     */
    public static func registerAndMergeDiscriminator(currentDiscriminatorContext: DiscriminatorContext,
        discriminator: JsonObject, schema: JsonSchema, instanceLocation: JsonNodePath): Unit {
        if (let Some(discriminatorOnSchema) <- schema.schemaNode.tryObjectField(DISCRIMINATOR_WRAPPER) &&
            currentDiscriminatorContext.getDiscriminatorForSchemaLocation(schema.schemaLocation).isSome()) {
            if (discriminatorOnSchema.get(DISCRIMINATOR_PROPERTY_WRAPPER).isSome()) {
                throw JsonSchemaException(
                    "\"${instanceLocation.toString()}\" schema \"${schema.toString()}\" attempts redefining the discriminator property")
            }

            let mappingOnContextDiscriminatorOpt = discriminator.tryObjectField(MAPPING_WRAPPER)
            let mappingOnCurrentSchemaDiscriminatorOpt = discriminatorOnSchema.tryObjectField(MAPPING_WRAPPER)

            if (mappingOnContextDiscriminatorOpt.isNone() && let Some(mappingOnCurrentSchemaDiscriminator) <- mappingOnCurrentSchemaDiscriminatorOpt) {
                // here we have a mapping on a nested discriminator and none on the root discriminator,
                // so we can simply make it the root's
                discriminator.put(MAPPING_WRAPPER, mappingOnCurrentSchemaDiscriminator)
            } else if (let Some(mappingOnContextDiscriminator) <- mappingOnContextDiscriminatorOpt && let Some(mappingOnCurrentSchemaDiscriminator) <- mappingOnCurrentSchemaDiscriminatorOpt) {
                // here we have to merge. The spec doesn't specify anything on this,
                // but here we don't accept redefinition of mappings that already exist
                mappingOnCurrentSchemaDiscriminator.tryObjectFields(
                    {
                        mappingKeyToAdd, mappingValueToAdd =>
                            let currentMappingValueOpt = mappingOnContextDiscriminator.get(mappingKeyToAdd)
                            if (let Some(currentMappingValue) <- currentMappingValueOpt && currentMappingValue ==
                                mappingValueToAdd) {
                                throw JsonSchemaException(
                                    "${instanceLocation} discriminator mapping redefinition from ${mappingKeyToAdd.value}/${currentMappingValue} to ${mappingValueToAdd}")
                            } else if (currentMappingValueOpt.isNone()) {
                                mappingOnContextDiscriminator.put(mappingKeyToAdd, mappingValueToAdd)
                            }
                    }
                )
            }
        }
        currentDiscriminatorContext.registerDiscriminator(schema.schemaLocation, discriminator)
    }

    /**
     * Checks based on the current {@link DiscriminatorContext} whether the provided {@link JsonSchema} a match against
     * the current discriminator.
     *
     * @param currentDiscriminatorContext the currently active {@link DiscriminatorContext}
     * @param discriminator               the discriminator to use for the check
     * @param discriminatorPropertyValue  the value of the <code>discriminator/propertyName</code> field
     * @param jsonSchema                  the {@link JsonSchema} to check
     */
    // cjlint-ignore -start !G.SEC.01
    protected static func checkDiscriminatorMatch(currentDiscriminatorContext: DiscriminatorContext,
        discriminator: JsonObject, discriminatorPropertyValueOpt: Option<String>, jsonSchema: JsonSchema): Unit {
        if (discriminatorPropertyValueOpt.isNone()) {
            currentDiscriminatorContext.markIgnore()
            return
        }

        let discriminatorMappingOpt = discriminator.get(MAPPING_WRAPPER)
        if (discriminatorMappingOpt.isNone()) {
            checkForImplicitDiscriminatorMappingMatch(currentDiscriminatorContext, discriminatorPropertyValueOpt,
                jsonSchema)
        } else if (let Some(discriminatorMapping) <- discriminatorMappingOpt) {
            checkForExplicitDiscriminatorMappingMatch(currentDiscriminatorContext, discriminatorPropertyValueOpt,
                discriminatorMapping, jsonSchema)

            // cjlint-ignore -start !G.EXP.03 Right operand include side effect.
            if (!currentDiscriminatorContext.isDiscriminatorMatchFound() && noExplicitDiscriminatorKeyOverride(
                discriminatorMapping, jsonSchema)) {
                // cjlint-ignore -end !G.EXP.03 Right operand include side effect.

                checkForImplicitDiscriminatorMappingMatch(currentDiscriminatorContext, discriminatorPropertyValueOpt,
                    jsonSchema)
            }
        }
    }
    // cjlint-ignore -end !G.SEC.01

    // cjlint-ignore -start !G.SEC.01
    static func checkForImplicitDiscriminatorMappingMatch(currentDiscriminatorContext: DiscriminatorContext,
        discriminatorPropertyValueOpt: Option<String>, schema: JsonSchema): Unit {
        // cjlint-ignore -start !G.VAR.02
        if (let Some(discriminatorPropertyValue) <- discriminatorPropertyValueOpt && discriminatorPropertyValue ==
            // cjlint-ignore -end !G.VAR.02
            schema
            .schemaLocation
            .getJsonPointer()
            .last()
            .value) {
            currentDiscriminatorContext.markMatch()
        }
    }
    // cjlint-ignore -end !G.SEC.01

    // cjlint-ignore -start !G.SEC.01
    static func checkForExplicitDiscriminatorMappingMatch(currentDiscriminatorContext: DiscriminatorContext,
        discriminatorPropertyValueOpt: Option<String>, discriminatorMapping: JsonValue, schema: JsonSchema): Unit {
        let discriminatorPropertyValue = discriminatorPropertyValueOpt.getOrDefault {=> String.empty}
        let fragmentWithHash = "#" + schema.schemaLocation.getFragment().toString()

        discriminatorMapping.tryObjectFields {
            fieldName: FCMPString, fieldValue: JsonValue => if (fieldName.value == discriminatorPropertyValue &&
                fragmentWithHash == fieldValue.asString().getValue()) {
                currentDiscriminatorContext.markMatch()
                return
            }
        }
    }
    // cjlint-ignore -end !G.SEC.01

    static func noExplicitDiscriminatorKeyOverride(discriminatorMapping: JsonValue, parentSchema: JsonSchema): Bool {
        match (discriminatorMapping.kind()) {
            case JsonKind.JsObject =>
                let fieldsIterator = discriminatorMapping.asObject().getFields().iterator()
                while (true) {
                    match (fieldsIterator.next()) {
                        case Some(entry: (FCMPString, JsonValue)) =>
                            if (entry[1].asString().getValue() == parentSchema.schemaLocation.getFragment().toString()) {
                                return false
                            }
                        case None => break
                    }
                }
                return true
            case _ => return false
        }
    }

    public func logDebug(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath): Unit {
        if (executionContext.getExecutionConfig().isDebugEnabled()) {
            LOGGER.debug(
                "validate<${getKeyword()}>(${node.toString()}, rootNode=${rootNode.toString()}, instanceLocation=${instanceLocation.toString()})")
        }
    }

    /**
     * Determines if the keyword exists adjacent in the evaluation path.
     * <p>
     * This does not check if the keyword exists in the current meta schema as this
     * can be a cross-draft case where the properties keyword is in a Draft 7 schema
     * and the unevaluatedProperties keyword is in an outer Draft 2020-12 schema.
     * <p>
     * The fact that the validator exists in the evaluation path implies that the
     * keyword was valid in whatever meta schema for that schema it was created for.
     *
     * @param keyword the keyword to check
     * @return true if found
     */
    protected func hasAdjacentKeywordInEvaluationPath(keyword: String): Bool {
        var schemaOpt = getEvaluationParentSchema()
        while (let Some(schema) <- schemaOpt) {
            let validators = schema.getValidators()
            if (!validators.isEmpty()) {
                for (i in 0..validators.size) {
                    if (keyword == validators[i].getKeyword()) {
                        return true
                    }
                }
            }
            let evalPath = schema.getEvaluationPath()
            let element = evalPath.last()
            if (element == PROPERTIES_WRAPPER || element == ITEMS_WRAPPER) {
                // If there is a change in instance location then return false
                return false
            }
            schemaOpt = schema.getEvaluationParentSchema()
        }
        return false
    }

    /**
     * Determine if annotations should be reported.
     *
     * @param executionContext the execution context
     * @return true if annotations should be reported
     */
    protected func collectAnnotations(executionContext: ExecutionContext): Bool {
        return collectAnnotations(executionContext, getKeyword())
    }

    /**
     * Determine if annotations should be reported.
     *
     * @param executionContext the execution context
     * @param keyword the keyword
     * @return true if annotations should be reported
     */
    protected func collectAnnotations(executionContext: ExecutionContext, keyword: String): Bool {
        return executionContext.getExecutionConfig().isAnnotationCollectionEnabled() &&
            executionContext.getExecutionConfig().getAnnotationCollectionFilter()(keyword)
    }

    /**
     * Puts an annotation into the execution context.
     *
     * @param executionContext the execution context
     * @param instanceLocation the location in the instance document
     * @param value the value to annotate
     */
    func putAnnotation(executionContext: ExecutionContext, creator: (JsonNodeAnnotationBuilder) -> Unit): Unit {
        let builder = JsonNodeAnnotationBuilder()
        builder.setEvaluationPath(getEvaluationPath())
        builder.setSchemaLocation(getSchemaLocation())
        builder.setKeyword(getKeyword())
        creator(builder)
        executionContext.getAnnotations().add(builder.build())
    }

    /**
     * Checks for circular dependencies in reference validators by traversing up the evaluation parent schema chain.
     *
     * This method detects circular references by walking up the evaluation parent schema hierarchy and checking
     * if any parent schema has the same schema location as the reference schema. If a circular dependency is
     * detected, it can be used to prevent infinite recursion during validation or to provide appropriate error
     * messages.
     *
     * The method is particularly useful for handling $ref and $dynamicRef validators where circular references
     * could cause stack overflow or infinite loops during validation.
     *
     * @param refSchema the reference schema to check for circular dependencies
     * @return true if a circular dependency is detected, false otherwise
     */
    protected func checkRefValidatorCircularDependency(refSchema: JsonSchema): Bool {
        // cjlint-ignore -start !G.VAR.02
        let schemaLocation = refSchema.getSchemaLocation()
        // cjlint-ignore -end !G.VAR.02
        var parentOpt = refSchema.getEvaluationParentSchema()
        while (let Some(parent) <- parentOpt) {
            if (parent.getSchemaLocation() == schemaLocation) {
                return true
            }
            parentOpt = parent.getEvaluationParentSchema()
        }
        return false
    }
}
