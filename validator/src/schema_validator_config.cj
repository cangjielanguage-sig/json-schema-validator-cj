package jsonschemavalidator

import std.collection.HashMap
import std.collection.ArrayList
import std.collection.List

// cjlint-ignore -start !G.ITF.04 - G.ITF.04: The type of parameter '...' is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
/**
 * Configuration class for JSON Schema validators.
 */
public class SchemaValidatorsConfig {
    public static const ALL_KEYWORD: String = "jsonschemavalidator.AllKeywordWalkListener"
    public static const DEFAULT_PRELOAD_JSON_SCHEMA_REF_MAX_NESTING_DEPTH: Int64 = 40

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
    private let formatAssertionsEnabled: Bool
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
    private let propertyWalkListenerRunner: WalkListenerRunner
    private let propertyWalkListeners: ArrayList<JsonSchemaWalkListener>

    private let keywordWalkListenersMap: HashMap<String, List<JsonSchemaWalkListener>>
    private let keywordWalkListenerRunner: WalkListenerRunner

    private let itemWalkListenerRunner: WalkListenerRunner
    private let itemWalkListeners: ArrayList<JsonSchemaWalkListener>

    // cjlint-ignore -start !G.FUN.01 - The function 'init' is recommended to have no more than 50 lines of code.
    public init(
        errorMessageKeyword: ?String,
        messageSource: MessageSource,
        strictness: HashMap<String, Bool>,
        pathType: PathType,
        failFast: Bool,
        formatAssertionsEnabled: Bool,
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
        applyDefaultsStrategy: ApplyDefaultsStrategy
    ) {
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
        this.itemWalkListenerRunner = DefaultItemWalkListenerRunner(itemWalkListeners)
        this.keywordWalkListenerRunner = DefaultKeywordWalkListenerRunner(keywordWalkListenersMap)
        this.propertyWalkListenerRunner = DefaultPropertyWalkListenerRunner(propertyWalkListeners)
    }
    // cjlint-ignore -end !G.FUN.01

    public func getArrayItemWalkListeners(): List<JsonSchemaWalkListener> {
        itemWalkListeners
    }

    public func getItemWalkListenerRunner(): WalkListenerRunner {
        itemWalkListenerRunner
    }

    public func isNullableKeywordEnabled(): Bool {
        nullableKeywordEnabled
    }

    public func isLosslessNarrowing(): Bool {
        losslessNarrowing
    }

    public func isTypeLoose(): Bool {
        typeLoose
    }

    public func getErrorMessageKeyword(): ?String {
        errorMessageKeyword
    }

    public func getMessageSource(): MessageSource {
        messageSource
    }

    public func isStrict(keyword: String): Bool {
        isStrict(keyword, true)
    }

    public func isStrict(keyword: String, defaultValue: Bool): Bool {
        strictness.get(keyword).getOrDefault {defaultValue}
    }

    public func isFormatAssertionsEnabled(): Bool {
        formatAssertionsEnabled
    }

    public func getPathType(): PathType {
        pathType
    }

    public func isFailFast(): Bool {
        failFast
    }

    public func getFormatAssertionsEnabled(): Bool {
        formatAssertionsEnabled
    }

    public func isOpenApi3DiscriminatorFailFast(): Bool {
        openApi3DiscriminatorFailFast
    }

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

    public operator func !=(other: SchemaValidatorsConfig): Bool {
        !(this == other)
    }

    public static func builder(): SchemaValidatorsConfigBuilder {
        SchemaValidatorsConfigBuilder()
    }

    /**
     * Creates a new builder with all values from an existing configuration.
     *
     * @param config the existing configuration to copy values from
     * @return a new builder with all values from the existing configuration
     */
    public static func builder(config: SchemaValidatorsConfig): SchemaValidatorsConfigBuilder {
        let builder = SchemaValidatorsConfigBuilder()
        builder.errorMessageKeyword(config.getErrorMessageKeyword())
        builder.messageSource(config.getMessageSource())
        builder.pathType(config.getPathType())
        builder.failFast(config.isFailFast())
        builder.formatAssertionsEnabled(config.isFormatAssertionsEnabled())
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
        builder.propertyWalkListenerRunner(config.getPropertyWalkListenerRunner())
        builder.keywordWalkListenerRunner(config.getKeywordWalkListenerRunner())
        // Copy strictness settings
        for ((keyword, strict) in config.getStrictness()) {
            builder.strict(keyword, strict)
        }

        // Copy walk listeners
        for ((keyword, listeners) in config.getWalkListeners()) {
            for (listener in listeners) {
                builder.walkListener(keyword, listener)
            }
        }

        return builder
    }
}

/**
 * Builder class for creating SchemaValidatorsConfig instances with fluent API.
 */
public class SchemaValidatorsConfigBuilder {
    private var errorMessageKeywordField: ?String = "message"
    private var messageSourceField: MessageSource = DefaultMessageSource.getInstance()
    private var strictnessField: HashMap<String, Bool> = HashMap<String, Bool>()
    private var pathTypeField: PathType = PathType.JSON_POINTER
    private var failFastField: Bool = false
    private var formatAssertionsEnabledField: Bool = true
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
    private var propertyWalkListenerRunnerField: WalkListenerRunner = DefaultPropertyWalkListenerRunner(
        ArrayList<JsonSchemaWalkListener>())
    private var keywordWalkListenerRunnerField: WalkListenerRunner = DefaultKeywordWalkListenerRunner(
        HashMap<String, List<JsonSchemaWalkListener>>())

    public func errorMessageKeyword(keyword: ?String): SchemaValidatorsConfigBuilder {
        this.errorMessageKeywordField = keyword
        return this
    }

    public func messageSource(source: MessageSource): SchemaValidatorsConfigBuilder {
        this.messageSourceField = source
        return this
    }

    public func strict(keyword: String, strict: Bool): SchemaValidatorsConfigBuilder {
        this.strictnessField.add(keyword, strict)
        return this
    }

    public func pathType(pathType: PathType): SchemaValidatorsConfigBuilder {
        this.pathTypeField = pathType
        return this
    }

    public func failFast(failFast: Bool): SchemaValidatorsConfigBuilder {
        this.failFastField = failFast
        return this
    }

    public func formatAssertionsEnabled(enabled: Bool): SchemaValidatorsConfigBuilder {
        this.formatAssertionsEnabledField = enabled
        return this
    }

    public func nullableKeywordEnabled(nullableKeywordEnabled: Bool): SchemaValidatorsConfigBuilder {
        this.nullableKeywordEnabledField = nullableKeywordEnabled
        return this
    }

    public func losslessNarrowing(losslessNarrowing: Bool): SchemaValidatorsConfigBuilder {
        this.losslessNarrowingField = losslessNarrowing
        return this
    }

    public func typeLoose(typeLoose: Bool): SchemaValidatorsConfigBuilder {
        this.typeLooseField = typeLoose
        return this
    }

    public func openApi3DiscriminatorFailFast(failFast: Bool): SchemaValidatorsConfigBuilder {
        this.openApi3DiscriminatorFailFastField = failFast
        return this
    }

    public func openApi3DiscriminatorLookupFailFast(failFast: Bool): SchemaValidatorsConfigBuilder {
        this.openApi3DiscriminatorLookupFailFastField = failFast
        return this
    }

    public func openApi3DiscriminatorLookupFailFastStrict(failFast: Bool): SchemaValidatorsConfigBuilder {
        this.openApi3DiscriminatorLookupFailFastStrictField = failFast
        return this
    }

    public func openApi3DiscriminatorLookupFailFastStrictStrict(failFast: Bool): SchemaValidatorsConfigBuilder {
        this.openApi3DiscriminatorLookupFailFastStrictStrictField = failFast
        return this
    }

    public func openApi3DiscriminatorLookupFailFastStrictStrictStrict(failFast: Bool): SchemaValidatorsConfigBuilder {
        this.openApi3DiscriminatorLookupFailFastStrictStrictStrictField = failFast
        return this
    }

    public func preloadJsonSchemas(preload: Bool): SchemaValidatorsConfigBuilder {
        this.preloadJsonSchemasField = preload
        return this
    }

    public func preloadJsonSchemaRefMaxNestingDepth(depth: Int64): SchemaValidatorsConfigBuilder {
        this.preloadJsonSchemaRefMaxNestingDepthField = depth
        return this
    }

    public func readOnly(readOnly: Bool): SchemaValidatorsConfigBuilder {
        this.readOnlyField = readOnly
        return this
    }

    public func writeOnly(writeOnly: Bool): SchemaValidatorsConfigBuilder {
        this.writeOnlyField = writeOnly
        return this
    }

    public func crossDraftValidation(crossDraft: Bool): SchemaValidatorsConfigBuilder {
        this.crossDraftValidationField = crossDraft
        return this
    }

    public func discriminatorKeywordEnabled(enabled: Bool): SchemaValidatorsConfigBuilder {
        this.discriminatorKeywordEnabledField = enabled
        return this
    }

    public func cacheRefs(cacheRefs: Bool): SchemaValidatorsConfigBuilder {
        this.cacheRefsField = cacheRefs
        return this
    }

    public func executionConfig(config: ExecutionConfig): SchemaValidatorsConfigBuilder {
        this.executionConfigField = config
        return this
    }

    public func walkListener(keyword: String, listener: JsonSchemaWalkListener): SchemaValidatorsConfigBuilder {
        let listeners = this.walkListenersField.get(keyword).getOrDefault {ArrayList<JsonSchemaWalkListener>()}
        listeners.add(listener)
        this.walkListenersField.add(keyword, listeners)
        return this
    }

    public func schemaIdValidator(validator: ?JsonSchemaIdValidator): SchemaValidatorsConfigBuilder {
        this.schemaIdValidatorField = validator
        return this
    }

    public func applyDefaultsStrategy(strategy: ApplyDefaultsStrategy): SchemaValidatorsConfigBuilder {
        this.applyDefaultsStrategyField = strategy
        return this
    }

    public func propertyWalkListenerRunner(runner: WalkListenerRunner): SchemaValidatorsConfigBuilder {
        this.propertyWalkListenerRunnerField = runner
        return this
    }

    public func keywordWalkListenerRunner(runner: WalkListenerRunner): SchemaValidatorsConfigBuilder {
        this.keywordWalkListenerRunnerField = runner
        return this
    }

    public func itemWalkListener(listener: JsonSchemaWalkListener): SchemaValidatorsConfigBuilder {
        itemWalkListenersField.add(listener)
        this
    }

    public func propertyWalkListener(listener: JsonSchemaWalkListener): SchemaValidatorsConfigBuilder {
        propertyWalkListenersField.add(listener)
        this
    }

    public func keywordWalkListener(keywordWalkListenersMap: HashMap<String, List<JsonSchemaWalkListener>>): SchemaValidatorsConfigBuilder {
        keywordWalkListenersMapField = keywordWalkListenersMap
        this
    }

    public func keywordWalkListener(listener: JsonSchemaWalkListener): SchemaValidatorsConfigBuilder {
        keywordWalkListener(SchemaValidatorsConfig.ALL_KEYWORD, listener)
        this
    }

    public func keywordWalkListener(keyword: String, listener: JsonSchemaWalkListener): SchemaValidatorsConfigBuilder {
        let listeners = keywordWalkListenersMapField.get(keyword).getOrDefault {ArrayList<JsonSchemaWalkListener>()}
        listeners.add(listener)
        keywordWalkListenersMapField.add(keyword, listeners)
        this
    }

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
            applyDefaultsStrategyField
        )
    }
}
// cjlint-ignore -end !G.ITF.04
