# SchemaValidatorsConfig

`SchemaValidatorsConfig` provides comprehensive configuration options for JSON Schema validators.

This class provides comprehensive configuration options for JSON Schema validators including validation behavior, format assertions, walk listeners, and various validation strategies.

## Constants

### `ALL_KEYWORD: String`

```cangjie
public static const ALL_KEYWORD: String = "jsonschemavalidator.AllKeywordWalkListener"
```

Constant used to register walk listeners for all keywords.

### `DEFAULT_PRELOAD_JSON_SCHEMA_REF_MAX_NESTING_DEPTH: Int64`

```cangjie
public static const DEFAULT_PRELOAD_JSON_SCHEMA_REF_MAX_NESTING_DEPTH: Int64 = 40
```

Default maximum nesting depth for preloading JSON schema references.

### OpenAPI 3 Discriminator Defaults

Various default values for OpenAPI 3 discriminator behavior:
- `DEFAULT_OPENAPI3_DISCRIMINATOR_FAIL_FAST: Bool = true`
- `DEFAULT_OPENAPI3_DISCRIMINATOR_LOOKUP_FAIL_FAST: Bool = true`
- `DEFAULT_OPENAPI3_DISCRIMINATOR_LOOKUP_FAIL_FAST_STRICT: Bool = false`
- `DEFAULT_OPENAPI3_DISCRIMINATOR_LOOKUP_FAIL_FAST_STRICT_STRICT: Bool = false`
- `DEFAULT_OPENAPI3_DISCRIMINATOR_LOOKUP_FAIL_FAST_STRICT_STRICT_STRICT: Bool = false`

## Constructor

```cangjie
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
)
```

Creates a new SchemaValidatorsConfig with the specified configuration options.

**Parameters:**
- `errorMessageKeyword: ?String` - the error message keyword to use, or None to disable
- `messageSource: MessageSource` - the message source for validation messages
- `strictness: HashMap<String, Bool>` - map of keyword strictness settings
- `pathType: PathType` - the path type for validation paths
- `failFast: Bool` - true to stop validation on first error, false to collect all errors
- `formatAssertionsEnabled: Bool` - true to enable format assertions, false to disable
- `nullableKeywordEnabled: Bool` - true to enable nullable keyword, false to disable
- `itemWalkListeners: ArrayList<JsonSchemaWalkListener>` - list of walk listeners for array items
- `propertyWalkListeners: ArrayList<JsonSchemaWalkListener>` - list of walk listeners for object properties
- `keywordWalkListenersMap: HashMap<String, List<JsonSchemaWalkListener>>` - map of keyword to walk listeners
- `losslessNarrowing: Bool` - true to enable lossless narrowing, false to disable
- `typeLoose: Bool` - true to enable loose type validation, false for strict
- `openApi3DiscriminatorFailFast: Bool` - true to enable fail-fast for discriminator validation
- `openApi3DiscriminatorLookupFailFast: Bool` - true to enable fail-fast for discriminator lookup
- `openApi3DiscriminatorLookupFailFastStrict: Bool` - true to enable strict fail-fast for discriminator lookup
- `openApi3DiscriminatorLookupFailFastStrictStrict: Bool` - true to enable double-strict fail-fast for discriminator lookup
- `openApi3DiscriminatorLookupFailFastStrictStrictStrict: Bool` - true to enable triple-strict fail-fast for discriminator lookup
- `preloadJsonSchemas: Bool` - true to preload schemas, false to load on demand
- `preloadJsonSchemaRefMaxNestingDepth: Int64` - the maximum nesting depth for preloading references
- `readOnly: Bool` - true to enable read-only validation, false to disable
- `writeOnly: Bool` - true to enable write-only validation, false to disable
- `crossDraftValidation: Bool` - true to enable cross-draft validation, false to disable
- `discriminatorKeywordEnabled: Bool` - true to enable discriminator keyword, false to disable
- `cacheRefs: Bool` - true to enable reference caching, false to disable
- `executionConfig: ExecutionConfig` - the execution configuration to use
- `walkListeners: HashMap<String, ArrayList<JsonSchemaWalkListener>>` - map of keyword to walk listener lists
- `schemaIdValidator: ?JsonSchemaIdValidator` - the schema ID validator to use, or None to disable
- `applyDefaultsStrategy: ApplyDefaultsStrategy` - the strategy for applying default values

## Basic Configuration Methods

### `getErrorMessageKeyword(): ?String`

Gets the error message keyword.

**Returns:**
- `?String` - the error message keyword, or None if disabled

### `getMessageSource(): MessageSource`

Gets the message source for validation messages.

**Returns:**
- `MessageSource` - the message source

### `getPathType(): PathType`

Gets the path type for validation paths.

**Returns:**
- `PathType` - the path type

### `isFailFast(): Bool`

Checks if fail-fast behavior is enabled.

**Returns:**
- `Bool` - true if validation stops on first error, false if all errors are collected

## Strictness Configuration

### `isStrict(keyword: String): Bool`

Checks if a keyword has strict validation enabled with default value true.

**Parameters:**
- `keyword: String` - the keyword to check

**Returns:**
- `Bool` - true if the keyword is configured for strict validation, default true if not configured

### `isStrict(keyword: String, defaultValue: Bool): Bool`

Checks if a keyword has strict validation enabled with a custom default value.

**Parameters:**
- `keyword: String` - the keyword to check
- `defaultValue: Bool` - the default value to return if the keyword is not configured

**Returns:**
- `Bool` - true if the keyword is configured for strict validation, defaultValue if not configured

### `getStrictness(): HashMap<String, Bool>`

Gets the strictness settings map.

**Returns:**
- `HashMap<String, Bool>` - the map of keyword to strictness boolean values

## Format and Type Configuration

### `isFormatAssertionsEnabled(): Bool`

Checks if format assertions are enabled.

**Returns:**
- `Bool` - true if format assertions are enabled, false otherwise

### `getFormatAssertionsEnabled(): Bool`

Gets whether format assertions are enabled.

**Returns:**
- `Bool` - true if format assertions are enabled, false otherwise

### `isNullableKeywordEnabled(): Bool`

Checks if nullable keyword is enabled.

**Returns:**
- `Bool` - true if nullable keyword is enabled, false otherwise

### `isLosslessNarrowing(): Bool`

Checks if lossless narrowing is enabled.

**Returns:**
- `Bool` - true if lossless narrowing is enabled, false otherwise

### `isTypeLoose(): Bool`

Checks if loose type validation is enabled.

**Returns:**
- `Bool` - true if loose type validation is enabled, false otherwise

## OpenAPI 3 Configuration

### `isOpenApi3DiscriminatorFailFast(): Bool`

Checks if OpenAPI 3 discriminator fail-fast is enabled.

**Returns:**
- `Bool` - true if discriminator fail-fast is enabled, false otherwise

### `isOpenApi3DiscriminatorLookupFailFast(): Bool`

Checks if OpenAPI 3 discriminator lookup fail-fast is enabled.

**Returns:**
- `Bool` - true if discriminator lookup fail-fast is enabled, false otherwise

### Additional OpenAPI Methods

- `isOpenApi3DiscriminatorLookupFailFastStrict(): Bool`
- `isOpenApi3DiscriminatorLookupFailFastStrictStrict(): Bool`
- `isOpenApi3DiscriminatorLookupFailFastStrictStrictStrict(): Bool`

These methods check various levels of strict fail-fast behavior for OpenAPI 3 discriminator lookup.

## Schema Loading Configuration

### `isPreloadJsonSchemas(): Bool`

Checks if JSON schema preloading is enabled.

**Returns:**
- `Bool` - true if schemas are preloaded, false if loaded on demand

### `getPreloadJsonSchemaRefMaxNestingDepth(): Int64`

Gets the maximum nesting depth for preloading JSON schema references.

**Returns:**
- `Int64` - the maximum nesting depth

### `isCacheRefs(): Bool`

Checks if reference caching is enabled.

**Returns:**
- `Bool` - true if reference caching is enabled, false otherwise

## Access Mode Configuration

### `isReadOnly(): Bool`

Checks if read-only validation mode is enabled.

**Returns:**
- `Bool` - true if read-only validation is enabled, false otherwise

### `isWriteOnly(): Bool`

Checks if write-only validation mode is enabled.

**Returns:**
- `Bool` - true if write-only validation is enabled, false otherwise

## Validation Features

### `isCrossDraftValidation(): Bool`

Checks if cross-draft validation is enabled.

**Returns:**
- `Bool` - true if cross-draft validation is enabled, false otherwise

### `isDiscriminatorKeywordEnabled(): Bool`

Checks if discriminator keyword is enabled.

**Returns:**
- `Bool` - true if discriminator keyword is enabled, false otherwise

## Execution and Walk Listeners

### `getExecutionConfig(): ExecutionConfig`

Gets the execution configuration.

**Returns:**
- `ExecutionConfig` - the execution configuration

### `getArrayItemWalkListeners(): List<JsonSchemaWalkListener>`

Gets the array item walk listeners.

**Returns:**
- `List<JsonSchemaWalkListener>` - the list of walk listeners for array items

### `getItemWalkListenerRunner(): WalkListenerRunner`

Gets the item walk listener runner.

**Returns:**
- `WalkListenerRunner` - the walk listener runner for items

### `getPropertyWalkListenerRunner(): WalkListenerRunner`

Gets the property walk listener runner.

**Returns:**
- `WalkListenerRunner` - the walk listener runner for properties

### `getKeywordWalkListenerRunner(): WalkListenerRunner`

Gets the keyword walk listener runner.

**Returns:**
- `WalkListenerRunner` - the walk listener runner for keywords

### `getKeywordWalkListenersMap(): HashMap<String, List<JsonSchemaWalkListener>>`

Gets the keyword walk listeners map.

**Returns:**
- `HashMap<String, List<JsonSchemaWalkListener>>` - the map of keyword to walk listeners

### `getWalkListeners(): HashMap<String, ArrayList<JsonSchemaWalkListener>>`

Gets all walk listeners.

**Returns:**
- `HashMap<String, ArrayList<JsonSchemaWalkListener>>` - the map of keyword to walk listener lists

### `getWalkListeners(keyword: String): ArrayList<JsonSchemaWalkListener>`

Gets walk listeners for a specific keyword.

**Parameters:**
- `keyword: String` - the keyword to get listeners for

**Returns:**
- `ArrayList<JsonSchemaWalkListener>` - the walk listeners for the keyword

## Validation and Strategy Configuration

### `getSchemaIdValidator(): ?JsonSchemaIdValidator`

Gets the schema ID validator.

**Returns:**
- `?JsonSchemaIdValidator` - the schema ID validator, or None if disabled

### `getApplyDefaultsStrategy(): ApplyDefaultsStrategy`

Gets the apply defaults strategy.

**Returns:**
- `ApplyDefaultsStrategy` - the strategy for applying default values

## Comparison Methods

### `operator ==(other: SchemaValidatorsConfig): Bool`

Compares this SchemaValidatorsConfig with another for equality.

**Parameters:**
- `other: SchemaValidatorsConfig` - the other SchemaValidatorsConfig to compare with

**Returns:**
- `Bool` - true if all configuration options are equal, false otherwise

### `operator !=(other: SchemaValidatorsConfig): Bool`

Compares this SchemaValidatorsConfig with another for inequality.

**Parameters:**
- `other: SchemaValidatorsConfig` - the other SchemaValidatorsConfig to compare with

**Returns:**
- `Bool` - true if any configuration option differs, false if all are equal

## Factory Methods

### `builder(): SchemaValidatorsConfigBuilder` (static)

Creates a new SchemaValidatorsConfigBuilder with default settings.

**Returns:**
- `SchemaValidatorsConfigBuilder` - a new SchemaValidatorsConfigBuilder instance

### `builder(config: SchemaValidatorsConfig): SchemaValidatorsConfigBuilder` (static)

Creates a new builder with all values from an existing configuration.

**Parameters:**
- `config: SchemaValidatorsConfig` - the existing configuration to copy values from

**Returns:**
- `SchemaValidatorsConfigBuilder` - a new builder with all values from the existing configuration

## Implementation Details

### Configuration Management

SchemaValidatorsConfig instances are immutable once created. All configuration values are set during construction through the builder pattern and provide comprehensive control over validation behavior.

### Builder Pattern

The recommended way to create SchemaValidatorsConfig instances is through the builder pattern using `SchemaValidatorsConfig.builder()` or `SchemaValidatorsConfig.builder(existingConfig)`.

### Configuration Options

The configuration class provides comprehensive customization for JSON Schema validation including validation behavior control, format handling, OpenAPI 3 features, event listeners, and schema loading strategies.

## See Also

- [`SchemaValidatorsConfigBuilder`](SchemaValidatorsConfigBuilder.md) - for builder pattern construction
- [`JsonSchemaFactory`](JsonSchemaFactory.md) - for using configuration with schema factories
- [`ExecutionContext`](ExecutionContext.md) - for execution-specific configuration
- `MessageSource` - for validation message sources
- `JsonSchemaWalkListener` - for validation event handling
