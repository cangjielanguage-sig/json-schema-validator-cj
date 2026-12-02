package jsonschemavalidator

import std.collection.HashMap
import std.collection.ArrayList
import std.collection.List

/**
 * @brief Configuration for schema validators.
 *
 * This class provides comprehensive configuration options for JSON Schema validators
 * including validation behavior, format assertions, walk listeners, and various
 * validation strategies.
 *
 * @see JsonSchema
 * @see JsonSchemaFactory
 * @see ExecutionConfig
 * @see SchemaValidatorsConfigBuilder
 */
public class SchemaValidatorsConfig {
    public static const ALL_KEYWORD: String = "jsonschemavalidator.AllKeywordWalkListener"
    public static const DEFAULT_PRELOAD_JSON_SCHEMA_REF_MAX_NESTING_DEPTH: Int64 = 40
    public static const DEFAULT_UNIQUE_ITEMS_MAX_ELEMENTS: Int64 = 10000
    public static const DEFAULT_REF_EVALUATION_DEPTH_LIMIT: Int64 = 1000

    public static const DEFAULT_OPENAPI3_DISCRIMINATOR_FAIL_FAST: Bool = true
    public static const DEFAULT_OPENAPI3_DISCRIMINATOR_LOOKUP_FAIL_FAST: Bool = true
    public static const DEFAULT_OPENAPI3_DISCRIMINATOR_LOOKUP_FAIL_FAST_STRICT: Bool = false
    public static const DEFAULT_OPENAPI3_DISCRIMINATOR_LOOKUP_FAIL_FAST_STRICT_STRICT: Bool = false
    public static const DEFAULT_OPENAPI3_DISCRIMINATOR_LOOKUP_FAIL_FAST_STRICT_STRICT_STRICT: Bool = false

    // Configuration fields
    private let errorMessageKeyword: ?String
    private let messageSource: MessageSource
    private let strictness: HashMap<String, Bool>
    private let pathType: PathType
    private let failFast: Bool
    private let formatAssertionsEnabled: ?Bool
    private let nullableKeywordEnabled: Bool
    private let losslessNarrowing: Bool
    private let typeLoose: Bool
    private let openApi3DiscriminatorFailFast: Bool
    private let openApi3DiscriminatorLookupFailFast: Bool
    private let openApi3DiscriminatorLookupFailFastStrict: Bool
    private let openApi3DiscriminatorLookupFailFastStrictStrict: Bool
    private let openApi3DiscriminatorLookupFailFastStrictStrictStrict: Bool
    private let preloadJsonSchemas: Bool
    private let preloadJsonSchemaRefMaxNestingDepth: Int64
    private let readOnly: Bool
    private let writeOnly: Bool
    private let crossDraftValidation: Bool
    private let discriminatorKeywordEnabled: Bool
    private let cacheRefs: Bool
    private let executionConfig: ExecutionConfig
    private let walkListeners: HashMap<String, ArrayList<JsonSchemaWalkListener>>
    private let schemaIdValidator: ?JsonSchemaIdValidator
    private let applyDefaultsStrategy: ApplyDefaultsStrategy
    private let uniqueItemsMaxElements: Int64
    private let refEvaluationDepthLimit: Int64
    private let propertyWalkListenerRunner: WalkListenerRunner
    private let propertyWalkListeners: ArrayList<JsonSchemaWalkListener>

    private let keywordWalkListenersMap: HashMap<String, List<JsonSchemaWalkListener>>
    private let keywordWalkListenerRunner: WalkListenerRunner

    private let itemWalkListenerRunner: WalkListenerRunner
    private let itemWalkListeners: ArrayList<JsonSchemaWalkListener>

    /**
     * @brief Creates a new SchemaValidatorsConfig with the specified configuration options.
     * @param errorMessageKeyword the error message keyword to use, or None to disable
     * @param messageSource the message source for validation messages
     * @param strictness map of keyword strictness settings
     * @param pathType the path type for validation paths
     * @param failFast true to stop validation on first error, false to collect all errors
     * @param formatAssertionsEnabled true to enable format assertions, false to disable
     * @param nullableKeywordEnabled true to enable nullable keyword, false to disable
     * @param itemWalkListeners list of walk listeners for array items
     * @param propertyWalkListeners list of walk listeners for object properties
     * @param keywordWalkListenersMap map of keyword to walk listeners
     * @param losslessNarrowing true to enable lossless narrowing, false to disable
     * @param typeLoose true to enable loose type validation, false for strict
     * @param openApi3DiscriminatorFailFast true to enable fail-fast for discriminator validation
     * @param openApi3DiscriminatorLookupFailFast true to enable fail-fast for discriminator lookup
     * @param openApi3DiscriminatorLookupFailFastStrict true to enable strict fail-fast for discriminator lookup
     * @param openApi3DiscriminatorLookupFailFastStrictStrict true to enable double-strict fail-fast for discriminator lookup
     * @param openApi3DiscriminatorLookupFailFastStrictStrictStrict true to enable triple-strict fail-fast for discriminator lookup
     * @param preloadJsonSchemas true to preload schemas, false to load on demand
     * @param preloadJsonSchemaRefMaxNestingDepth the maximum nesting depth for preloading references
     * @param readOnly true to enable read-only validation, false to disable
     * @param writeOnly true to enable write-only validation, false to disable
     * @param crossDraftValidation true to enable cross-draft validation, false to disable
     * @param discriminatorKeywordEnabled true to enable discriminator keyword, false to disable
     * @param cacheRefs true to enable reference caching, false to disable
     * @param executionConfig the execution configuration to use
     * @param walkListeners map of keyword to walk listener lists
     * @param schemaIdValidator the schema ID validator to use, or None to disable
     * @param applyDefaultsStrategy the strategy for applying default values
     * @param uniqueItemsMaxElements the maximum number of elements the uniqueItems keyword validates
     * @param refEvaluationDepthLimit the maximum $ref evaluation chain depth during validation
     * @throws IllegalArgumentException if uniqueItemsMaxElements or refEvaluationDepthLimit is not positive
     */
    public init( // cjlint-ignore !G.FUN.01 The function is recommended to have no more than 50 lines of code.
        errorMessageKeyword: ?String,
        messageSource: MessageSource,
        strictness: HashMap<String, Bool>,
        pathType: PathType,
        failFast: Bool,
        formatAssertionsEnabled: ?Bool,
        nullableKeywordEnabled: Bool,
        itemWalkListeners: ArrayList<JsonSchemaWalkListener>,
        propertyWalkListeners: ArrayList<JsonSchemaWalkListener>,
        keywordWalkListenersMap: HashMap<String, List<JsonSchemaWalkListener>>,
        losslessNarrowing: Bool,
        typeLoose: Bool,
        openApi3DiscriminatorFailFast: Bool,
        openApi3DiscriminatorLookupFailFast: Bool,
        openApi3DiscriminatorLookupFailFastStrict: Bool,
        openApi3DiscriminatorLookupFailFastStrictStrict: Bool,
        openApi3DiscriminatorLookupFailFastStrictStrictStrict: Bool,
        preloadJsonSchemas: Bool,
        preloadJsonSchemaRefMaxNestingDepth: Int64,
        readOnly: Bool,
        writeOnly: Bool,
        crossDraftValidation: Bool,
        discriminatorKeywordEnabled: Bool,
        cacheRefs: Bool,
        executionConfig: ExecutionConfig,
        walkListeners: HashMap<String, ArrayList<JsonSchemaWalkListener>>,
        schemaIdValidator: ?JsonSchemaIdValidator,
        applyDefaultsStrategy: ApplyDefaultsStrategy,
        uniqueItemsMaxElements: Int64,
        refEvaluationDepthLimit: Int64
    ) {
        // 上限必须为正数：builder 与直接构造两条路径都在此拦截非法值
        if (uniqueItemsMaxElements <= 0) {
            throw IllegalArgumentException("uniqueItemsMaxElements must be positive, got ${uniqueItemsMaxElements}")
        }
        if (refEvaluationDepthLimit <= 0) {
            throw IllegalArgumentException("refEvaluationDepthLimit must be positive, got ${refEvaluationDepthLimit}")
        }
        this.errorMessageKeyword = errorMessageKeyword
        this.messageSource = messageSource
        this.strictness = strictness
        this.pathType = pathType
        this.failFast = failFast
        this.formatAssertionsEnabled = formatAssertionsEnabled
        this.nullableKeywordEnabled = nullableKeywordEnabled
        this.itemWalkListeners = itemWalkListeners
        this.propertyWalkListeners = propertyWalkListeners
        this.keywordWalkListenersMap = keywordWalkListenersMap
        this.losslessNarrowing = losslessNarrowing
        this.typeLoose = typeLoose
        this.openApi3DiscriminatorFailFast = openApi3DiscriminatorFailFast
        this.openApi3DiscriminatorLookupFailFast = openApi3DiscriminatorLookupFailFast
        this.openApi3DiscriminatorLookupFailFastStrict = openApi3DiscriminatorLookupFailFastStrict
        this.openApi3DiscriminatorLookupFailFastStrictStrict = openApi3DiscriminatorLookupFailFastStrictStrict
        this.openApi3DiscriminatorLookupFailFastStrictStrictStrict = openApi3DiscriminatorLookupFailFastStrictStrictStrict
        this.preloadJsonSchemas = preloadJsonSchemas
        this.preloadJsonSchemaRefMaxNestingDepth = preloadJsonSchemaRefMaxNestingDepth
        this.readOnly = readOnly
        this.writeOnly = writeOnly
        this.crossDraftValidation = crossDraftValidation
        this.discriminatorKeywordEnabled = discriminatorKeywordEnabled
        this.cacheRefs = cacheRefs
        this.executionConfig = executionConfig
        this.walkListeners = walkListeners
        this.schemaIdValidator = schemaIdValidator
        this.applyDefaultsStrategy = applyDefaultsStrategy
        this.uniqueItemsMaxElements = uniqueItemsMaxElements
        this.refEvaluationDepthLimit = refEvaluationDepthLimit
        this.itemWalkListenerRunner = DefaultItemWalkListenerRunner(itemWalkListeners)
        this.keywordWalkListenerRunner = DefaultKeywordWalkListenerRunner(keywordWalkListenersMap)
        this.propertyWalkListenerRunner = DefaultPropertyWalkListenerRunner(propertyWalkListeners)
    }

    /**
     * @brief Gets the array item walk listeners.
     * @return the list of walk listeners for array items
     */
    public func getArrayItemWalkListeners(): List<JsonSchemaWalkListener> {
        itemWalkListeners
    }

    /**
     * @brief Gets the item walk listener runner.
     * @return the walk listener runner for items
     */
    public func getItemWalkListenerRunner(): WalkListenerRunner {
        itemWalkListenerRunner
    }

    /**
     * @brief Checks if nullable keyword is enabled.
     * @return true if nullable keyword is enabled, false otherwise
     */
    public func isNullableKeywordEnabled(): Bool {
        nullableKeywordEnabled
    }

    /**
     * @brief Checks if lossless narrowing is enabled.
     * @return true if lossless narrowing is enabled, false otherwise
     */
    public func isLosslessNarrowing(): Bool {
        losslessNarrowing
    }

    /**
     * @brief Checks if loose type validation is enabled.
     * @return true if loose type validation is enabled, false otherwise
     */
    public func isTypeLoose(): Bool {
        typeLoose
    }

    /**
     * @brief Gets the error message keyword.
     * @return the error message keyword, or None if disabled
     */
    public func getErrorMessageKeyword(): ?String {
        errorMessageKeyword
    }

    /**
     * @brief Gets the message source for validation messages.
     * @return the message source
     */
    public func getMessageSource(): MessageSource {
        messageSource
    }

    /**
     * @brief Checks if a keyword has strict validation enabled with default value true.
     * @param keyword the keyword to check
     * @return true if the keyword is configured for strict validation, default true if not configured
     */
    public func isStrict(keyword: String): Bool {
        isStrict(keyword, true)
    }

    /**
     * @brief Checks if a keyword has strict validation enabled with a custom default value.
     * @param keyword the keyword to check
     * @param defaultValue the default value to return if the keyword is not configured
     * @return true if the keyword is configured for strict validation, defaultValue if not configured
     */
    public func isStrict(keyword: String, defaultValue: Bool): Bool {
        strictness.get(keyword).getOrDefault {defaultValue}
    }

    /**
     * @brief Checks if format assertions are enabled.
     * @return true if format assertions are enabled, false otherwise
     */
    public func isFormatAssertionsEnabled(): Bool {
        // 未显式配置时回落 true（pre-2019-09 方言默认断言），与上游 Boolean 拆箱语义一致
        formatAssertionsEnabled ?? true
    }

    /**
     * @brief Gets the path type for validation paths.
     * @return the path type
     */
    public func getPathType(): PathType {
        pathType
    }

    /**
     * @brief Checks if fail-fast behavior is enabled.
     * @return true if validation stops on first error, false if all errors are collected
     */
    public func isFailFast(): Bool {
        failFast
    }

    /**
     * @brief Gets whether format assertions are enabled.
     * @return true if format assertions are enabled, false otherwise
     */
    public func getFormatAssertionsEnabled(): ?Bool {
        // 对齐上游：默认 None（null），由方言/词表决定是否断言 format（RC8）
        formatAssertionsEnabled
    }

    /**
     * @brief Checks if OpenAPI 3 discriminator fail-fast is enabled.
     * @return true if discriminator fail-fast is enabled, false otherwise
     */
    public func isOpenApi3DiscriminatorFailFast(): Bool {
        openApi3DiscriminatorFailFast
    }

    /**
     * @brief Checks if OpenAPI 3 discriminator lookup fail-fast is enabled.
     * @return true if discriminator lookup fail-fast is enabled, false otherwise
     */
    public func isOpenApi3DiscriminatorLookupFailFast(): Bool {
        openApi3DiscriminatorLookupFailFast
    }

    public func isOpenApi3DiscriminatorLookupFailFastStrict(): Bool {
        openApi3DiscriminatorLookupFailFastStrict
    }

    public func isOpenApi3DiscriminatorLookupFailFastStrictStrict(): Bool {
        openApi3DiscriminatorLookupFailFastStrictStrict
    }

    public func isOpenApi3DiscriminatorLookupFailFastStrictStrictStrict(): Bool {
        openApi3DiscriminatorLookupFailFastStrictStrictStrict
    }

    public func isPreloadJsonSchemas(): Bool {
        preloadJsonSchemas
    }

    public func getPreloadJsonSchemaRefMaxNestingDepth(): Int64 {
        preloadJsonSchemaRefMaxNestingDepth
    }

    public func isReadOnly(): Bool {
        readOnly
    }

    public func isWriteOnly(): Bool {
        writeOnly
    }

    public func isCrossDraftValidation(): Bool {
        crossDraftValidation
    }

    public func isDiscriminatorKeywordEnabled(): Bool {
        discriminatorKeywordEnabled
    }

    public func isCacheRefs(): Bool {
        cacheRefs
    }

    public func getExecutionConfig(): ExecutionConfig {
        executionConfig
    }

    public func getWalkListeners(): HashMap<String, ArrayList<JsonSchemaWalkListener>> {
        walkListeners
    }

    public func getWalkListeners(keyword: String): ArrayList<JsonSchemaWalkListener> {
        walkListeners.get(keyword).getOrDefault {ArrayList<JsonSchemaWalkListener>()}
    }

    public func getSchemaIdValidator(): ?JsonSchemaIdValidator {
        schemaIdValidator
    }

    public func getApplyDefaultsStrategy(): ApplyDefaultsStrategy {
        applyDefaultsStrategy
    }

    public func getUniqueItemsMaxElements(): Int64 {
        uniqueItemsMaxElements
    }

    /**
     * @brief Gets the maximum $ref evaluation chain depth.
     * @return the maximum $ref evaluation depth
     */
    public func getRefEvaluationDepthLimit(): Int64 {
        refEvaluationDepthLimit
    }

    public func getPropertyWalkListenerRunner(): WalkListenerRunner {
        propertyWalkListenerRunner
    }

    public func getKeywordWalkListenerRunner(): WalkListenerRunner {
        keywordWalkListenerRunner
    }

    public func getKeywordWalkListenersMap(): HashMap<String, List<JsonSchemaWalkListener>> {
        keywordWalkListenersMap
    }

    /**
     * Gets the strictness settings map.
     *
     * @return the map of keyword to strictness boolean values
     */
    public func getStrictness(): HashMap<String, Bool> {
        return strictness
    }

    /**
     * @brief Compares this SchemaValidatorsConfig with another for equality.
     * @param other the other SchemaValidatorsConfig to compare with
     * @return true if all configuration options are equal, false otherwise
     */
    public operator func ==(other: SchemaValidatorsConfig): Bool {
        this.errorMessageKeyword == other.errorMessageKeyword && this.strictness == other.strictness && this.pathType == other
            .pathType && this.failFast == other.failFast && this.formatAssertionsEnabled == other
            .formatAssertionsEnabled && this.nullableKeywordEnabled == other.nullableKeywordEnabled &&
            this.losslessNarrowing == other.losslessNarrowing && this.typeLoose == other.typeLoose &&
            this.openApi3DiscriminatorFailFast == other.openApi3DiscriminatorFailFast &&
            this.openApi3DiscriminatorLookupFailFast == other.openApi3DiscriminatorLookupFailFast &&
            this.openApi3DiscriminatorLookupFailFastStrict == other.openApi3DiscriminatorLookupFailFastStrict &&
            this.openApi3DiscriminatorLookupFailFastStrictStrict == other
            .openApi3DiscriminatorLookupFailFastStrictStrict &&
            this.openApi3DiscriminatorLookupFailFastStrictStrictStrict == other
            .openApi3DiscriminatorLookupFailFastStrictStrictStrict && this.preloadJsonSchemas == other
            .preloadJsonSchemas && this.preloadJsonSchemaRefMaxNestingDepth == other
            .preloadJsonSchemaRefMaxNestingDepth && this.readOnly == other.readOnly && this.writeOnly == other
            .writeOnly && this.crossDraftValidation == other.crossDraftValidation && this.discriminatorKeywordEnabled == other
            .discriminatorKeywordEnabled && this.cacheRefs == other.cacheRefs
    }

    /**
     * @brief Compares this SchemaValidatorsConfig with another for inequality.
     * @param other the other SchemaValidatorsConfig to compare with
     * @return true if any configuration option differs, false if all are equal
     */
    // cjlint-ignore -start !G.OPR.01
    public operator func !=(other: SchemaValidatorsConfig): Bool {
        !(this == other)
    }
    // cjlint-ignore -end !G.OPR.01

    /**
     * @brief Creates a new SchemaValidatorsConfigBuilder with default settings.
     * @return a new SchemaValidatorsConfigBuilder instance
     */
    public static func builder(): SchemaValidatorsConfigBuilder {
        SchemaValidatorsConfigBuilder()
    }

    /**
     * @brief Creates a new builder with all values from an existing configuration.
     * @param config the existing configuration to copy values from
     * @return a new builder with all values from the existing configuration
     */
    public static func builder(config: SchemaValidatorsConfig): SchemaValidatorsConfigBuilder {
        let builder = SchemaValidatorsConfigBuilder()
        builder.errorMessageKeyword(config.getErrorMessageKeyword())
        builder.messageSource(config.getMessageSource())
        builder.pathType(config.getPathType())
        builder.failFast(config.isFailFast())
        builder.formatAssertionsEnabled(config.getFormatAssertionsEnabled())
        builder.nullableKeywordEnabled(config.isNullableKeywordEnabled())
        builder.losslessNarrowing(config.isLosslessNarrowing())
        builder.typeLoose(config.isTypeLoose())
        builder.preloadJsonSchemas(config.isPreloadJsonSchemas())
        builder.preloadJsonSchemaRefMaxNestingDepth(config.getPreloadJsonSchemaRefMaxNestingDepth())
        builder.readOnly(config.isReadOnly())
        builder.writeOnly(config.isWriteOnly())
        builder.crossDraftValidation(config.isCrossDraftValidation())
        builder.discriminatorKeywordEnabled(config.isDiscriminatorKeywordEnabled())
        builder.cacheRefs(config.isCacheRefs())
        builder.executionConfig(config.getExecutionConfig())
        builder.schemaIdValidator(config.getSchemaIdValidator())
        builder.applyDefaultsStrategy(config.getApplyDefaultsStrategy())
        builder.uniqueItemsMaxElements(config.getUniqueItemsMaxElements())
        builder.refEvaluationDepthLimit(config.getRefEvaluationDepthLimit())
        builder.propertyWalkListenerRunner(config.getPropertyWalkListenerRunner())
        builder.keywordWalkListenerRunner(config.getKeywordWalkListenerRunner())
        // Copy strictness settings
        if (!config.getStrictness().isEmpty()) {
            for ((keyword, strict) in config.getStrictness()) {
                builder.strict(keyword, strict)
            }
        }

        // Copy walk listeners
        // cjlint-ignore -start !G.VAR.02
        if (!config.getWalkListeners().isEmpty()) {
            for ((keyword, listeners) in config.getWalkListeners()) {
                // cjlint-ignore -end !G.VAR.02
                if (!listeners.isEmpty()) {
                    for (listener in listeners) {
                        builder.walkListener(keyword, listener)
                    }
                }
            }
        }

        return builder
    }
}
