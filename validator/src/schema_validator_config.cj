package jsonschemavalidator

import std.collection.HashMap
import std.collection.ArrayList

/**
 * Configuration class for JSON Schema validators.
 */
public class SchemaValidatorsConfig {
    public static const ALL_KEYWORD = "jsonschemavalidator.AllKeywordWalkListener"
    public static const DEFAULT_PRELOAD_JSON_SCHEMA_REF_MAX_NESTING_DEPTH: Int64 = 40
    
    public static const DEFAULT_OPENAPI3_DISCRIMINATOR_FAIL_FAST = true
    public static const DEFAULT_OPENAPI3_DISCRIMINATOR_LOOKUP_FAIL_FAST = true
    public static const DEFAULT_OPENAPI3_DISCRIMINATOR_LOOKUP_FAIL_FAST_STRICT = false
    public static const DEFAULT_OPENAPI3_DISCRIMINATOR_LOOKUP_FAIL_FAST_STRICT_STRICT = false
    public static const DEFAULT_OPENAPI3_DISCRIMINATOR_LOOKUP_FAIL_FAST_STRICT_STRICT_STRICT = false
    
    // Configuration fields
    private let errorMessageKeyword: String = "message"
    private let messageSource = DefaultMessageSource.getInstance()
    private let strictness: HashMap<String, Bool> = HashMap<String, Bool>()
    private let pathType: PathType = PathType.JSON_POINTER
    private let failFast: Bool = false
    private let formatAssertionsEnabled: Bool = true
    private let losslessNarrowing: Bool = false
    private let openApi3DiscriminatorFailFast: Bool = DEFAULT_OPENAPI3_DISCRIMINATOR_FAIL_FAST
    private let openApi3DiscriminatorLookupFailFast: Bool = DEFAULT_OPENAPI3_DISCRIMINATOR_LOOKUP_FAIL_FAST
    private let openApi3DiscriminatorLookupFailFastStrict: Bool = DEFAULT_OPENAPI3_DISCRIMINATOR_LOOKUP_FAIL_FAST_STRICT
    private let openApi3DiscriminatorLookupFailFastStrictStrict: Bool = DEFAULT_OPENAPI3_DISCRIMINATOR_LOOKUP_FAIL_FAST_STRICT_STRICT
    private let openApi3DiscriminatorLookupFailFastStrictStrictStrict: Bool = DEFAULT_OPENAPI3_DISCRIMINATOR_LOOKUP_FAIL_FAST_STRICT_STRICT_STRICT
    private let preloadJsonSchemas: Bool = true
    private let preloadJsonSchemaRefMaxNestingDepth: Int64 = DEFAULT_PRELOAD_JSON_SCHEMA_REF_MAX_NESTING_DEPTH
    private let readOnlyDefault: Bool = false
    private let writeOnlyDefault: Bool = false
    private let crossDraftValidation: Bool = false
    private let executionConfig: ExecutionConfig = ExecutionConfig()
    private let walkListeners: HashMap<String, ArrayList<JsonSchemaWalkListener>> = HashMap<String, ArrayList<JsonSchemaWalkListener>>()
    private let schemaIdValidator: ?JsonSchemaIdValidator = Option.None

    public func isLosslessNarrowing(): Bool {
        losslessNarrowing
    }

    public func getErrorMessageKeyword(): String {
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
    
    public func isReadOnlyDefault(): Bool {
        readOnlyDefault
    }
    
    public func isWriteOnlyDefault(): Bool {
        writeOnlyDefault
    }
    
    public func isCrossDraftValidation(): Bool {
        crossDraftValidation
    }
    
    public func getExecutionConfig(): ExecutionConfig {
        executionConfig
    }
    
    public func getWalkListeners(): HashMap<String, ArrayList<JsonSchemaWalkListener>> {
        walkListeners
    }
    
    public func getWalkListeners(keyword: String): ArrayList<JsonSchemaWalkListener> {
        walkListeners.get(keyword).getOrDefault { ArrayList<JsonSchemaWalkListener>() }
    }

    public func getSchemaIdValidator(): ?JsonSchemaIdValidator {
        schemaIdValidator
    }

    public static func builder(): SchemaValidatorsConfigBuilder {
        SchemaValidatorsConfigBuilder()
    }
}

/*
 * Stub
 */
public class SchemaValidatorsConfigBuilder {
    func build(): SchemaValidatorsConfig {
        SchemaValidatorsConfig()
    }
}