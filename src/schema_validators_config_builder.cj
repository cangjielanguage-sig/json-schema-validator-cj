package jsonschemavalidator

import std.collection.HashMap
import std.collection.ArrayList
import std.collection.List

/**
 * @brief Builder class for creating SchemaValidatorsConfig instances with fluent API.
 *
 * SchemaValidatorsConfigBuilder provides a comprehensive fluent API for configuring
 * schema validators with various validation options, walk listeners, strictness
 * settings, and execution parameters.
 *
 * @see SchemaValidatorsConfig
 * @see JsonSchemaFactory
 * @see ExecutionConfig
 */
public class SchemaValidatorsConfigBuilder {
    private var errorMessageKeywordField: ?String = "message"
    private var messageSourceField: MessageSource = DefaultMessageSource.getInstance()
    private var strictnessField: HashMap<String, Bool> = HashMap<String, Bool>()
    private var pathTypeField: PathType = PathType.JsonPointer
    private var failFastField: Bool = false
    private var formatAssertionsEnabledField: ?Bool = None
    private var nullableKeywordEnabledField: Bool = true
    private var itemWalkListenersField: ArrayList<JsonSchemaWalkListener> = ArrayList<JsonSchemaWalkListener>()
    private var propertyWalkListenersField: ArrayList<JsonSchemaWalkListener> = ArrayList<JsonSchemaWalkListener>()
    private var keywordWalkListenersMapField: HashMap<String, List<JsonSchemaWalkListener>> = HashMap<String, List<JsonSchemaWalkListener>>()
    private var losslessNarrowingField: Bool = false
    private var typeLooseField: Bool = false
    private var openApi3DiscriminatorFailFastField: Bool = SchemaValidatorsConfig
        .DEFAULT_OPENAPI3_DISCRIMINATOR_FAIL_FAST
    private var openApi3DiscriminatorLookupFailFastField: Bool = SchemaValidatorsConfig
        .DEFAULT_OPENAPI3_DISCRIMINATOR_LOOKUP_FAIL_FAST
    private var openApi3DiscriminatorLookupFailFastStrictField: Bool = SchemaValidatorsConfig
        .DEFAULT_OPENAPI3_DISCRIMINATOR_LOOKUP_FAIL_FAST_STRICT
    private var openApi3DiscriminatorLookupFailFastStrictStrictField: Bool = SchemaValidatorsConfig
        .DEFAULT_OPENAPI3_DISCRIMINATOR_LOOKUP_FAIL_FAST_STRICT_STRICT
    private var openApi3DiscriminatorLookupFailFastStrictStrictStrictField: Bool = SchemaValidatorsConfig
        .DEFAULT_OPENAPI3_DISCRIMINATOR_LOOKUP_FAIL_FAST_STRICT_STRICT_STRICT
    private var preloadJsonSchemasField: Bool = true
    private var preloadJsonSchemaRefMaxNestingDepthField: Int64 = SchemaValidatorsConfig
        .DEFAULT_PRELOAD_JSON_SCHEMA_REF_MAX_NESTING_DEPTH
    private var readOnlyField: Bool = false
    private var writeOnlyField: Bool = false
    private var crossDraftValidationField: Bool = false
    private var discriminatorKeywordEnabledField: Bool = false
    private var cacheRefsField: Bool = true
    private var executionConfigField: ExecutionConfig = ExecutionConfig()
    private var walkListenersField: HashMap<String, ArrayList<JsonSchemaWalkListener>> = HashMap<String, ArrayList<JsonSchemaWalkListener>>()
    private var schemaIdValidatorField: ?JsonSchemaIdValidator = Option.None
    private var applyDefaultsStrategyField: ApplyDefaultsStrategy = ApplyDefaultsStrategy.EMPTY_APPLY_DEFAULTS_STRATEGY
    private var uniqueItemsMaxElementsField: Int64 = SchemaValidatorsConfig
        .DEFAULT_UNIQUE_ITEMS_MAX_ELEMENTS
    private var refEvaluationDepthLimitField: Int64 = SchemaValidatorsConfig
        .DEFAULT_REF_EVALUATION_DEPTH_LIMIT
    private var propertyWalkListenerRunnerField: WalkListenerRunner = DefaultPropertyWalkListenerRunner(
        ArrayList<JsonSchemaWalkListener>())
    private var keywordWalkListenerRunnerField: WalkListenerRunner = DefaultKeywordWalkListenerRunner(
        HashMap<String, List<JsonSchemaWalkListener>>())

    /**
     * @brief Sets the error message keyword.
     * @param keyword the error message keyword to use, or None to disable
     * @return this builder instance for method chaining
     */
    public func errorMessageKeyword(keyword: ?String): SchemaValidatorsConfigBuilder {
        this.errorMessageKeywordField = keyword
        return this
    }

    /**
     * @brief Sets the message source for validation messages.
     * @param source the message source to use
     * @return this builder instance for method chaining
     */
    public func messageSource(source: MessageSource): SchemaValidatorsConfigBuilder {
        this.messageSourceField = source
        return this
    }

    /**
     * @brief Sets strictness for a specific keyword.
     * @param keyword the keyword to set strictness for
     * @param strict true for strict validation, false for lenient
     * @return this builder instance for method chaining
     */
    public func strict(keyword: String, strict: Bool): SchemaValidatorsConfigBuilder {
        this.strictnessField.add(keyword, strict)
        return this
    }

    /**
     * @brief Sets the path type for validation paths.
     * @param pathType the path type to use
     * @return this builder instance for method chaining
     */
    public func pathType(pathType: PathType): SchemaValidatorsConfigBuilder {
        this.pathTypeField = pathType
        return this
    }

    /**
     * @brief Sets fail-fast behavior.
     * @param failFast true to stop validation on first error, false to collect all errors
     * @return this builder instance for method chaining
     */
    public func failFast(failFast: Bool): SchemaValidatorsConfigBuilder {
        this.failFastField = failFast
        return this
    }

    /**
     * @brief Sets whether format assertions are enabled.
     * @param enabled true to enable format assertions, false to disable
     * @return this builder instance for method chaining
     */
    public func formatAssertionsEnabled(enabled: ?Bool): SchemaValidatorsConfigBuilder {
        this.formatAssertionsEnabledField = enabled
        return this
    }

    /**
     * @brief Sets whether nullable keyword is enabled.
     * @param nullableKeywordEnabled true to enable nullable keyword, false to disable
     * @return this builder instance for method chaining
     */
    public func nullableKeywordEnabled(nullableKeywordEnabled: Bool): SchemaValidatorsConfigBuilder {
        this.nullableKeywordEnabledField = nullableKeywordEnabled
        return this
    }

    /**
     * @brief Sets lossless narrowing behavior.
     * @param losslessNarrowing true to enable lossless narrowing, false to disable
     * @return this builder instance for method chaining
     */
    public func losslessNarrowing(losslessNarrowing: Bool): SchemaValidatorsConfigBuilder {
        this.losslessNarrowingField = losslessNarrowing
        return this
    }

    /**
     * @brief Sets type loose validation behavior.
     * @param typeLoose true to enable loose type validation, false for strict
     * @return this builder instance for method chaining
     */
    public func typeLoose(typeLoose: Bool): SchemaValidatorsConfigBuilder {
        this.typeLooseField = typeLoose
        return this
    }

    /**
     * @brief Sets OpenAPI 3 discriminator fail-fast behavior.
     * @param failFast true to enable fail-fast for discriminator validation
     * @return this builder instance for method chaining
     */
    public func openApi3DiscriminatorFailFast(failFast: Bool): SchemaValidatorsConfigBuilder {
        this.openApi3DiscriminatorFailFastField = failFast
        return this
    }

    /**
     * @brief Sets OpenAPI 3 discriminator lookup fail-fast behavior.
     * @param failFast true to enable fail-fast for discriminator lookup
     * @return this builder instance for method chaining
     */
    public func openApi3DiscriminatorLookupFailFast(failFast: Bool): SchemaValidatorsConfigBuilder {
        this.openApi3DiscriminatorLookupFailFastField = failFast
        return this
    }

    /**
     * @brief Sets OpenAPI 3 discriminator lookup fail-fast strict behavior.
     * @param failFast true to enable strict fail-fast for discriminator lookup
     * @return this builder instance for method chaining
     */
    public func openApi3DiscriminatorLookupFailFastStrict(failFast: Bool): SchemaValidatorsConfigBuilder {
        this.openApi3DiscriminatorLookupFailFastStrictField = failFast
        return this
    }

    /**
     * @brief Sets OpenAPI 3 discriminator lookup fail-fast strict strict behavior.
     * @param failFast true to enable double-strict fail-fast for discriminator lookup
     * @return this builder instance for method chaining
     */
    public func openApi3DiscriminatorLookupFailFastStrictStrict(failFast: Bool): SchemaValidatorsConfigBuilder {
        this.openApi3DiscriminatorLookupFailFastStrictStrictField = failFast
        return this
    }

    /**
     * @brief Sets OpenAPI 3 discriminator lookup fail-fast strict strict strict behavior.
     * @param failFast true to enable triple-strict fail-fast for discriminator lookup
     * @return this builder instance for method chaining
     */
    public func openApi3DiscriminatorLookupFailFastStrictStrictStrict(failFast: Bool): SchemaValidatorsConfigBuilder {
        this.openApi3DiscriminatorLookupFailFastStrictStrictStrictField = failFast
        return this
    }

    /**
     * @brief Sets whether to preload JSON schemas.
     * @param preload true to preload schemas, false to load on demand
     * @return this builder instance for method chaining
     */
    public func preloadJsonSchemas(preload: Bool): SchemaValidatorsConfigBuilder {
        this.preloadJsonSchemasField = preload
        return this
    }

    /**
     * @brief Sets the maximum nesting depth for preloading JSON schema references.
     * @param depth the maximum nesting depth
     * @return this builder instance for method chaining
     */
    public func preloadJsonSchemaRefMaxNestingDepth(depth: Int64): SchemaValidatorsConfigBuilder {
        this.preloadJsonSchemaRefMaxNestingDepthField = depth
        return this
    }

    /**
     * @brief Sets read-only validation mode.
     * @param readOnly true to enable read-only validation, false to disable
     * @return this builder instance for method chaining
     */
    public func readOnly(readOnly: Bool): SchemaValidatorsConfigBuilder {
        this.readOnlyField = readOnly
        return this
    }

    /**
     * @brief Sets write-only validation mode.
     * @param writeOnly true to enable write-only validation, false to disable
     * @return this builder instance for method chaining
     */
    public func writeOnly(writeOnly: Bool): SchemaValidatorsConfigBuilder {
        this.writeOnlyField = writeOnly
        return this
    }

    /**
     * @brief Sets cross-draft validation behavior.
     * @param crossDraft true to enable cross-draft validation, false to disable
     * @return this builder instance for method chaining
     */
    public func crossDraftValidation(crossDraft: Bool): SchemaValidatorsConfigBuilder {
        this.crossDraftValidationField = crossDraft
        return this
    }

    /**
     * @brief Sets whether discriminator keyword is enabled.
     * @param enabled true to enable discriminator keyword, false to disable
     * @return this builder instance for method chaining
     */
    public func discriminatorKeywordEnabled(enabled: Bool): SchemaValidatorsConfigBuilder {
        this.discriminatorKeywordEnabledField = enabled
        return this
    }

    /**
     * @brief Sets whether to cache schema references.
     * @param cacheRefs true to enable reference caching, false to disable
     * @return this builder instance for method chaining
     */
    public func cacheRefs(cacheRefs: Bool): SchemaValidatorsConfigBuilder {
        this.cacheRefsField = cacheRefs
        return this
    }

    /**
     * @brief Sets the execution configuration.
     * @param config the execution configuration to use
     * @return this builder instance for method chaining
     */
    public func executionConfig(config: ExecutionConfig): SchemaValidatorsConfigBuilder {
        this.executionConfigField = config
        return this
    }

    /**
     * @brief Adds a walk listener for a specific keyword.
     * @param keyword the keyword to listen for
     * @param listener the walk listener to add
     * @return this builder instance for method chaining
     */
    public func walkListener(keyword: String, listener: JsonSchemaWalkListener): SchemaValidatorsConfigBuilder {
        let listeners = this.walkListenersField.get(keyword).getOrDefault {ArrayList<JsonSchemaWalkListener>()}
        listeners.add(listener)
        this.walkListenersField.add(keyword, listeners)
        return this
    }

    /**
     * @brief Sets the schema ID validator.
     * @param validator the schema ID validator to use, or None to disable
     * @return this builder instance for method chaining
     */
    public func schemaIdValidator(validator: ?JsonSchemaIdValidator): SchemaValidatorsConfigBuilder {
        this.schemaIdValidatorField = validator
        return this
    }

    /**
     * @brief Sets the apply defaults strategy.
     * @param strategy the strategy for applying default values
     * @return this builder instance for method chaining
     */
    public func applyDefaultsStrategy(strategy: ApplyDefaultsStrategy): SchemaValidatorsConfigBuilder {
        this.applyDefaultsStrategyField = strategy
        return this
    }

    /**
     * @brief Sets the maximum number of elements the uniqueItems keyword will
     *     consider during validation. Arrays larger than this fail with a
     *     JsonSchemaException instead of being scanned.
     * @param max the maximum array element count
     * @return this builder instance for method chaining
     */
    public func uniqueItemsMaxElements(max: Int64): SchemaValidatorsConfigBuilder {
        this.uniqueItemsMaxElementsField = max
        return this
    }

    /**
     * @brief Sets the maximum $ref evaluation chain depth. When the depth of
     *     the active $ref chain exceeds this limit a JsonSchemaException is
     *     thrown; a genuine circular $ref is reported as such before the
     *     limit can be reached.
     * @param limit the maximum $ref evaluation depth
     * @return this builder instance for method chaining
     */
    public func refEvaluationDepthLimit(limit: Int64): SchemaValidatorsConfigBuilder {
        this.refEvaluationDepthLimitField = limit
        return this
    }

    /**
     * @brief Sets the property walk listener runner.
     * @param runner the walk listener runner for properties
     * @return this builder instance for method chaining
     */
    public func propertyWalkListenerRunner(runner: WalkListenerRunner): SchemaValidatorsConfigBuilder {
        this.propertyWalkListenerRunnerField = runner
        return this
    }

    /**
     * @brief Sets the keyword walk listener runner.
     * @param runner the walk listener runner for keywords
     * @return this builder instance for method chaining
     */
    public func keywordWalkListenerRunner(runner: WalkListenerRunner): SchemaValidatorsConfigBuilder {
        this.keywordWalkListenerRunnerField = runner
        return this
    }

    /**
     * @brief Adds an item walk listener.
     * @param listener the walk listener for array items
     * @return this builder instance for method chaining
     */
    public func itemWalkListener(listener: JsonSchemaWalkListener): SchemaValidatorsConfigBuilder {
        itemWalkListenersField.add(listener)
        this
    }

    /**
     * @brief Adds a property walk listener.
     * @param listener the walk listener for object properties
     * @return this builder instance for method chaining
     */
    public func propertyWalkListener(listener: JsonSchemaWalkListener): SchemaValidatorsConfigBuilder {
        propertyWalkListenersField.add(listener)
        this
    }

    /**
     * @brief Sets the keyword walk listeners map.
     * @param keywordWalkListenersMap the map of keyword to walk listeners
     * @return this builder instance for method chaining
     */
    public func keywordWalkListener(keywordWalkListenersMap: HashMap<String, List<JsonSchemaWalkListener>>): SchemaValidatorsConfigBuilder {
        keywordWalkListenersMapField = keywordWalkListenersMap
        this
    }

    /**
     * @brief Adds a walk listener for all keywords.
     * @param listener the walk listener to add for all keywords
     * @return this builder instance for method chaining
     */
    public func keywordWalkListener(listener: JsonSchemaWalkListener): SchemaValidatorsConfigBuilder {
        keywordWalkListener(SchemaValidatorsConfig.ALL_KEYWORD, listener)
        this
    }

    /**
     * @brief Adds a walk listener for a specific keyword.
     * @param keyword the keyword to listen for
     * @param listener the walk listener to add
     * @return this builder instance for method chaining
     */
    public func keywordWalkListener(keyword: String, listener: JsonSchemaWalkListener): SchemaValidatorsConfigBuilder {
        let listeners = keywordWalkListenersMapField.get(keyword).getOrDefault {ArrayList<JsonSchemaWalkListener>()}
        listeners.add(listener)
        keywordWalkListenersMapField.add(keyword, listeners)
        this
    }

    /**
     * @brief Builds a SchemaValidatorsConfig instance with all configured settings.
     * @return the configured SchemaValidatorsConfig instance
     */
    public func build(): SchemaValidatorsConfig {
        return SchemaValidatorsConfig(
            errorMessageKeywordField,
            messageSourceField,
            strictnessField,
            pathTypeField,
            failFastField,
            formatAssertionsEnabledField,
            nullableKeywordEnabledField,
            itemWalkListenersField,
            propertyWalkListenersField,
            keywordWalkListenersMapField,
            losslessNarrowingField,
            typeLooseField,
            openApi3DiscriminatorFailFastField,
            openApi3DiscriminatorLookupFailFastField,
            openApi3DiscriminatorLookupFailFastStrictField,
            openApi3DiscriminatorLookupFailFastStrictStrictField,
            openApi3DiscriminatorLookupFailFastStrictStrictStrictField,
            preloadJsonSchemasField,
            preloadJsonSchemaRefMaxNestingDepthField,
            readOnlyField,
            writeOnlyField,
            crossDraftValidationField,
            discriminatorKeywordEnabledField,
            cacheRefsField,
            executionConfigField,
            walkListenersField,
            schemaIdValidatorField,
            applyDefaultsStrategyField,
            uniqueItemsMaxElementsField,
            refEvaluationDepthLimitField
        )
    }
}
