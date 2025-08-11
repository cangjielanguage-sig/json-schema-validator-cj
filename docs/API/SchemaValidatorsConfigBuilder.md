# SchemaValidatorsConfigBuilder

`SchemaValidatorsConfigBuilder` is a builder class for creating SchemaValidatorsConfig instances with fluent API.

SchemaValidatorsConfigBuilder provides a comprehensive fluent API for configuring schema validators with various validation options, walk listeners, strictness settings, and execution parameters.

## Basic Configuration Methods

### `errorMessageKeyword(keyword: ?String): SchemaValidatorsConfigBuilder`

Sets the error message keyword.

**Parameters:**
- `keyword: ?String` - the error message keyword to use, or None to disable

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

### `messageSource(source: MessageSource): SchemaValidatorsConfigBuilder`

Sets the message source for validation messages.

**Parameters:**
- `source: MessageSource` - the message source to use

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

### `pathType(pathType: PathType): SchemaValidatorsConfigBuilder`

Sets the path type for validation paths.

**Parameters:**
- `pathType: PathType` - the path type to use

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

### `failFast(failFast: Bool): SchemaValidatorsConfigBuilder`

Sets fail-fast behavior.

**Parameters:**
- `failFast: Bool` - true to stop validation on first error, false to collect all errors

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

## Strictness Configuration

### `strict(keyword: String, strict: Bool): SchemaValidatorsConfigBuilder`

Sets strictness for a specific keyword.

**Parameters:**
- `keyword: String` - the keyword to set strictness for
- `strict: Bool` - true for strict validation, false for lenient

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

## Format and Type Configuration

### `formatAssertionsEnabled(enabled: Bool): SchemaValidatorsConfigBuilder`

Sets whether format assertions are enabled.

**Parameters:**
- `enabled: Bool` - true to enable format assertions, false to disable

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

### `nullableKeywordEnabled(nullableKeywordEnabled: Bool): SchemaValidatorsConfigBuilder`

Sets whether nullable keyword is enabled.

**Parameters:**
- `nullableKeywordEnabled: Bool` - true to enable nullable keyword, false to disable

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

### `losslessNarrowing(losslessNarrowing: Bool): SchemaValidatorsConfigBuilder`

Sets lossless narrowing behavior.

**Parameters:**
- `losslessNarrowing: Bool` - true to enable lossless narrowing, false to disable

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

### `typeLoose(typeLoose: Bool): SchemaValidatorsConfigBuilder`

Sets type loose validation behavior.

**Parameters:**
- `typeLoose: Bool` - true to enable loose type validation, false for strict

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

## OpenAPI 3 Configuration

### `openApi3DiscriminatorFailFast(failFast: Bool): SchemaValidatorsConfigBuilder`

Sets OpenAPI 3 discriminator fail-fast behavior.

**Parameters:**
- `failFast: Bool` - true to enable fail-fast for discriminator validation

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

### `openApi3DiscriminatorLookupFailFast(failFast: Bool): SchemaValidatorsConfigBuilder`

Sets OpenAPI 3 discriminator lookup fail-fast behavior.

**Parameters:**
- `failFast: Bool` - true to enable fail-fast for discriminator lookup

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

### `openApi3DiscriminatorLookupFailFastStrict(failFast: Bool): SchemaValidatorsConfigBuilder`

Sets OpenAPI 3 discriminator lookup fail-fast strict behavior.

**Parameters:**
- `failFast: Bool` - true to enable strict fail-fast for discriminator lookup

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

### `openApi3DiscriminatorLookupFailFastStrictStrict(failFast: Bool): SchemaValidatorsConfigBuilder`

Sets OpenAPI 3 discriminator lookup fail-fast strict strict behavior.

**Parameters:**
- `failFast: Bool` - true to enable double-strict fail-fast for discriminator lookup

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

### `openApi3DiscriminatorLookupFailFastStrictStrictStrict(failFast: Bool): SchemaValidatorsConfigBuilder`

Sets OpenAPI 3 discriminator lookup fail-fast strict strict strict behavior.

**Parameters:**
- `failFast: Bool` - true to enable triple-strict fail-fast for discriminator lookup

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

## Schema Loading Configuration

### `preloadJsonSchemas(preload: Bool): SchemaValidatorsConfigBuilder`

Sets whether to preload JSON schemas.

**Parameters:**
- `preload: Bool` - true to preload schemas, false to load on demand

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

### `preloadJsonSchemaRefMaxNestingDepth(depth: Int64): SchemaValidatorsConfigBuilder`

Sets the maximum nesting depth for preloading JSON schema references.

**Parameters:**
- `depth: Int64` - the maximum nesting depth

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

### `cacheRefs(cacheRefs: Bool): SchemaValidatorsConfigBuilder`

Sets whether to cache schema references.

**Parameters:**
- `cacheRefs: Bool` - true to enable reference caching, false to disable

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

## Access Mode Configuration

### `readOnly(readOnly: Bool): SchemaValidatorsConfigBuilder`

Sets read-only validation mode.

**Parameters:**
- `readOnly: Bool` - true to enable read-only validation, false to disable

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

### `writeOnly(writeOnly: Bool): SchemaValidatorsConfigBuilder`

Sets write-only validation mode.

**Parameters:**
- `writeOnly: Bool` - true to enable write-only validation, false to disable

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

## Validation Features

### `crossDraftValidation(crossDraft: Bool): SchemaValidatorsConfigBuilder`

Sets cross-draft validation behavior.

**Parameters:**
- `crossDraft: Bool` - true to enable cross-draft validation, false to disable

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

### `discriminatorKeywordEnabled(enabled: Bool): SchemaValidatorsConfigBuilder`

Sets whether discriminator keyword is enabled.

**Parameters:**
- `enabled: Bool` - true to enable discriminator keyword, false to disable

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

## Execution Configuration

### `executionConfig(config: ExecutionConfig): SchemaValidatorsConfigBuilder`

Sets the execution configuration.

**Parameters:**
- `config: ExecutionConfig` - the execution configuration to use

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

## Walk Listeners Configuration

### `walkListener(keyword: String, listener: JsonSchemaWalkListener): SchemaValidatorsConfigBuilder`

Adds a walk listener for a specific keyword.

**Parameters:**
- `keyword: String` - the keyword to listen for
- `listener: JsonSchemaWalkListener` - the walk listener to add

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

### `itemWalkListener(listener: JsonSchemaWalkListener): SchemaValidatorsConfigBuilder`

Adds an item walk listener.

**Parameters:**
- `listener: JsonSchemaWalkListener` - the walk listener for array items

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

### `propertyWalkListener(listener: JsonSchemaWalkListener): SchemaValidatorsConfigBuilder`

Adds a property walk listener.

**Parameters:**
- `listener: JsonSchemaWalkListener` - the walk listener for object properties

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

### `keywordWalkListener(keywordWalkListenersMap: HashMap<String, List<JsonSchemaWalkListener>>): SchemaValidatorsConfigBuilder`

Sets the keyword walk listeners map.

**Parameters:**
- `keywordWalkListenersMap: HashMap<String, List<JsonSchemaWalkListener>>` - the map of keyword to walk listeners

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

### `keywordWalkListener(listener: JsonSchemaWalkListener): SchemaValidatorsConfigBuilder`

Adds a walk listener for all keywords.

**Parameters:**
- `listener: JsonSchemaWalkListener` - the walk listener to add for all keywords

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

### `keywordWalkListener(keyword: String, listener: JsonSchemaWalkListener): SchemaValidatorsConfigBuilder`

Adds a walk listener for a specific keyword.

**Parameters:**
- `keyword: String` - the keyword to listen for
- `listener: JsonSchemaWalkListener` - the walk listener to add

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

## Listener Runner Configuration

### `propertyWalkListenerRunner(runner: WalkListenerRunner): SchemaValidatorsConfigBuilder`

Sets the property walk listener runner.

**Parameters:**
- `runner: WalkListenerRunner` - the walk listener runner for properties

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

### `keywordWalkListenerRunner(runner: WalkListenerRunner): SchemaValidatorsConfigBuilder`

Sets the keyword walk listener runner.

**Parameters:**
- `runner: WalkListenerRunner` - the walk listener runner for keywords

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

## Validation and Strategy Configuration

### `schemaIdValidator(validator: ?JsonSchemaIdValidator): SchemaValidatorsConfigBuilder`

Sets the schema ID validator.

**Parameters:**
- `validator: ?JsonSchemaIdValidator` - the schema ID validator to use, or None to disable

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

### `applyDefaultsStrategy(strategy: ApplyDefaultsStrategy): SchemaValidatorsConfigBuilder`

Sets the apply defaults strategy.

**Parameters:**
- `strategy: ApplyDefaultsStrategy` - the strategy for applying default values

**Returns:**
- `SchemaValidatorsConfigBuilder` - this builder instance for method chaining

## Build Method

### `build(): SchemaValidatorsConfig`

Builds a SchemaValidatorsConfig instance with all configured settings.

**Returns:**
- `SchemaValidatorsConfig` - the configured SchemaValidatorsConfig instance

## Implementation Details

### Fluent API

SchemaValidatorsConfigBuilder follows the builder pattern with a fluent API, allowing method chaining for convenient configuration.

### Builder Configuration

The builder initializes with default values for all configuration options and allows selective customization through method chaining.

### Configuration Validation

The builder allows extensive configuration of validation behavior including:
- Basic validation options (fail-fast, strictness, format assertions)
- OpenAPI 3 specific discriminator behavior with multiple strictness levels
- Schema loading and caching strategies
- Walk listeners for validation lifecycle events
- Type validation modes (loose vs strict)
- Access modes (read-only, write-only)

### Builder Features

SchemaValidatorsConfigBuilder provides comprehensive configuration options for all aspects of JSON Schema validation including basic validation behavior, OpenAPI 3 specific features, schema loading strategies, and validation event handling.

## See Also

- [`SchemaValidatorsConfig`](SchemaValidatorsConfig.md) - for the main configuration class
- [`JsonSchemaFactory`](JsonSchemaFactory.md) - for using configuration with schema factories
- [`ExecutionContext`](ExecutionContext.md) - for execution-specific configuration
- `MessageSource` - for validation message sources
- `JsonSchemaWalkListener` - for validation event handling
