# JsonSchema

`JsonSchema` represents a JSON schema for validation. This is the core class for JSON constraint implementation. It parses JSON constraint files and generates JsonValidators. The class is thread-safe once constructed and can be used to validate multiple JSON data concurrently.

JsonSchema instances should be cached for performance and are thread-safe provided their configuration is not modified.

## Constructors

### Main Constructor

```cangjie
public init(
    validationContext: ValidationContext,
    schemaLocation: SchemaLocation,
    evaluationPath: JsonNodePath,
    schemaNode: JsonValue,
    parentSchema: ?JsonSchema,
    suppressSubSchemaRetrieval: Bool
)
```

Creates a new JsonSchema instance with the provided validation context and schema configuration. This constructor handles schema ID resolution, resource registration, and anchor processing.

**Parameters:**
- `validationContext: ValidationContext` - the validation context containing meta-schema and configuration
- `schemaLocation: SchemaLocation` - the location of the schema (URI)
- `evaluationPath: JsonNodePath` - the path used for schema evaluation
- `schemaNode: JsonValue` - the JSON node containing the schema definition
- `parentSchema: ?JsonSchema` - the parent schema (None for root schemas)
- `suppressSubSchemaRetrieval: Bool` - whether to suppress retrieval of sub-schemas

### Keyword Constructor

```cangjie
public init(
    schemaLocation: SchemaLocation,
    evaluationPath: JsonNodePath,
    schemaNode: JsonValue,
    parentSchema: ?JsonSchema,
    errorMessageType: ErrorMessageType,
    keyword: Keyword,
    validationContext: ValidationContext
)
```

Creates a JsonSchema instance associated with a specific keyword and error message type. This constructor is typically used for creating schema validators for specific keywords.

**Parameters:**
- `schemaLocation: SchemaLocation` - the location of the schema
- `evaluationPath: JsonNodePath` - the evaluation path for the schema
- `schemaNode: JsonValue` - the JSON node containing the schema definition
- `parentSchema: ?JsonSchema` - the parent schema (None for root schemas)
- `errorMessageType: ErrorMessageType` - the type of error messages to generate
- `keyword: Keyword` - the keyword associated with this schema
- `validationContext: ValidationContext` - the validation context

### Detailed Constructor

```cangjie
public init(
    validators: ArrayList<JsonValidator>,
    validatorsLoaded: Bool,
    recursiveAnchor: Bool,
    typeValidator: ?TypeValidator,
    id: ?String,
    suppressSubSchemaRetrieval: Bool,
    schemaNode: JsonValue,
    validationContext: ValidationContext,
    errorMessageType: ErrorMessageType,
    errorMessageKeyword: ?String,
    keyword: ?Keyword,
    parentSchema: ?JsonSchema,
    schemaLocation: SchemaLocation,
    evaluationPath: JsonNodePath,
    evaluationParentSchema: ?JsonSchema,
    errorMessage: ?Map<String, String>
)
```

Creates a JsonSchema instance with explicit control over all internal state. This constructor is typically used internally for creating schema copies or when precise control over the schema state is required.

**Parameters:**
- `validators: ArrayList<JsonValidator>` - the list of JSON validators for this schema
- `validatorsLoaded: Bool` - whether the validators have been loaded
- `recursiveAnchor: Bool` - whether this schema has a recursive anchor
- `typeValidator: ?TypeValidator` - the type validator for this schema (if any)
- `id: ?String` - the schema ID (if any)
- `suppressSubSchemaRetrieval: Bool` - whether to suppress sub-schema retrieval
- `schemaNode: JsonValue` - the JSON node containing the schema definition
- `validationContext: ValidationContext` - the validation context
- `errorMessageType: ErrorMessageType` - the type of error messages to generate
- `errorMessageKeyword: ?String` - the keyword for error messages (if any)
- `keyword: ?Keyword` - the associated keyword (if any)
- `parentSchema: ?JsonSchema` - the parent schema (if any)
- `schemaLocation: SchemaLocation` - the location of the schema
- `evaluationPath: JsonNodePath` - the evaluation path for the schema
- `evaluationParentSchema: ?JsonSchema` - the parent schema for evaluation context
- `errorMessage: ?Map<String, String>` - custom error message map (if any)

## Validation Methods

### Basic Validation

#### `validate(jsonString: String): Set<ValidationMessage>`

Validates a JSON string against this schema.

**Parameters:**
- `jsonString: String` - the JSON string to validate

**Returns:**
- `Set<ValidationMessage>` - a set of validation messages (empty if validation passes)

#### `validate(jsonValue: JsonValue): Set<ValidationMessage>`

Validates a JsonValue against this schema.

**Parameters:**
- `jsonValue: JsonValue` - the JSON value to validate

**Returns:**
- `Set<ValidationMessage>` - a set of validation messages (empty if validation passes)

### Advanced Validation

#### `validate(executionContext: ExecutionContext, jsonNode: JsonValue, rootNode: JsonValue, instanceLocation: JsonNodePath): Set<ValidationMessage>`

Validates a JSON node against this schema with detailed execution context.

**Parameters:**
- `executionContext: ExecutionContext` - the execution context for validation
- `jsonNode: JsonValue` - the JSON node to validate
- `rootNode: JsonValue` - the root JSON node
- `instanceLocation: JsonNodePath` - the location of the instance being validated

**Returns:**
- `Set<ValidationMessage>` - a set of validation messages (empty if validation passes)

#### `validate<T>(jsonValue: JsonValue, outputFormat: OutputFormat<T>): T`

Validates a JsonValue with specified output format.

**Parameters:**
- `jsonValue: JsonValue` - the JSON value to validate
- `outputFormat: OutputFormat<T>` - the format for validation results

**Returns:**
- `T` - validation result in the specified output format

#### `validate<T>(jsonValue: JsonValue, outputFormat: OutputFormat<T>, executionContextCustomizer: ?((ExecutionContext, ValidationContext) -> Unit)): T`

Validates a JsonValue with output format and optional execution customizer.

**Parameters:**
- `jsonValue: JsonValue` - the JSON value to validate
- `outputFormat: OutputFormat<T>` - the format for validation results
- `executionContextCustomizer: ?((ExecutionContext, ValidationContext) -> Unit)` - optional function to customize execution context

**Returns:**
- `T` - validation result in the specified output format

### Input Format Validation

#### `validate(input: String, inputFormat: InputFormat): Set<ValidationMessage>`

Validates input string with specified format.

**Parameters:**
- `input: String` - the input data as string
- `inputFormat: InputFormat` - the format of the input data

**Returns:**
- `Set<ValidationMessage>` - a set of validation messages (empty if validation passes)

#### `validate<T>(input: String, inputFormat: InputFormat, outputFormat: OutputFormat<T>, executionCustomizer: (ExecutionContext) -> Unit): T`

Validates input string with specified formats and execution customizer.

**Parameters:**
- `input: String` - the input data as string
- `inputFormat: InputFormat` - the format of the input data
- `outputFormat: OutputFormat<T>` - the format for validation results
- `executionCustomizer: (ExecutionContext) -> Unit` - function to customize execution context

**Returns:**
- `T` - validation result in the specified output format

#### `validate<T>(input: String, inputFormat: InputFormat, outputFormat: OutputFormat<T>): T`

Validates input string with specified input and output formats.

**Parameters:**
- `input: String` - the input data as string
- `inputFormat: InputFormat` - the format of the input data
- `outputFormat: OutputFormat<T>` - the format for validation results

**Returns:**
- `T` - validation result in the specified output format

## Schema Information Methods

### `getId(): ?String`

Gets the schema ID.

**Returns:**
- `?String` - the schema ID if present, None otherwise

### `getSchemaLocation(): SchemaLocation`

Gets the schema location.

**Returns:**
- `SchemaLocation` - the schema location

### `getParentSchema(): ?JsonSchema`

Gets the parent schema.

**Returns:**
- `?JsonSchema` - the parent schema if present, None otherwise

### `isSchemaResourceRoot(): Bool`

Determines if this schema resource is a schema resource root. This is either the schema document root or the subschema resource root.

**Returns:**
- `Bool` - if this schema is a schema resource root

### `isRecursiveAnchor(): Bool`

Checks if this schema has a recursive anchor.

**Returns:**
- `Bool` - true if this schema has a recursive anchor, false otherwise

## Schema Operations

### `fromRef(refEvaluationParentSchema: JsonSchema, refEvaluationPath: JsonNodePath): JsonSchema`

Creates a schema using the current one as a template with the parent as the ref. This is typically used if this schema is a schema resource that can be pointed to by various references.

**Parameters:**
- `refEvaluationParentSchema: JsonSchema` - the parent ref
- `refEvaluationPath: JsonNodePath` - the ref evaluation path

**Returns:**
- `JsonSchema` - the schema

### `findSchemaResourceRoot(): JsonSchema`

Finds the root of the schema resource. This is either the schema document root or the subschema resource root.

**Returns:**
- `JsonSchema` - the root of the schema

### `getSubSchema(fragment: JsonNodePath): ?JsonSchema`

Gets the sub schema given the json pointer fragment.

**Parameters:**
- `fragment: JsonNodePath` - the json pointer fragment

**Returns:**
- `?JsonSchema` - the schema

### `getRefSchema(fragment: JsonNodePath): JsonSchema`

Gets a referenced schema by fragment.

**Parameters:**
- `fragment: JsonNodePath` - the JSON pointer or anchor fragment

**Returns:**
- `JsonSchema` - the referenced schema

**Throws:**
- `JsonSchemaException` - if the reference cannot be resolved

### `withConfig(config: SchemaValidatorsConfig): JsonSchema`

Returns a new JsonSchema with the specified configuration.

**Parameters:**
- `config: SchemaValidatorsConfig` - the new configuration

**Returns:**
- `JsonSchema` - a new JsonSchema with the specified configuration

## Walk Methods

The walk methods allow you to traverse the JSON data structure according to the schema, optionally validating as you go.

### Basic Walk

#### `walk(node: JsonValue, validate: Bool): ValidationResult`

Walk the JSON node.

**Parameters:**
- `node: JsonValue` - the input
- `validate: Bool` - true to validate the input against the schema

**Returns:**
- `ValidationResult` - the validation result

#### `walk<T>(node: JsonValue, outputFormat: OutputFormat<T>, validate: Bool): T`

Walk the JSON node with custom output format.

**Parameters:**
- `node: JsonValue` - the input
- `outputFormat: OutputFormat<T>` - the output format
- `validate: Bool` - true to validate the input against the schema

**Returns:**
- `T` - the validation result

### Walk with Execution Context

#### `walk(executionContext: ExecutionContext, node: JsonValue, validate: Bool): ValidationResult`

Walk the JSON node with execution context.

**Parameters:**
- `executionContext: ExecutionContext` - the execution context
- `node: JsonValue` - the input
- `validate: Bool` - true to validate the input against the schema

**Returns:**
- `ValidationResult` - the validation result

#### `walk<T>(executionContext: ExecutionContext, node: JsonValue, outputFormat: OutputFormat<T>, validate: Bool, executionCustomizer: ?((ExecutionContext, ValidationContext) -> Unit)): T`

Walk the JSON node with execution context and customizer.

**Parameters:**
- `executionContext: ExecutionContext` - the execution context
- `node: JsonValue` - the input
- `outputFormat: OutputFormat<T>` - the output format
- `validate: Bool` - true to validate the input against the schema
- `executionCustomizer: ?((ExecutionContext, ValidationContext) -> Unit)` - the customizer

**Returns:**
- `T` - the validation result

### Walk with Input Formats

#### `walk(input: String, inputFormat: InputFormat, validate: Bool): ValidationResult`

Walk the input.

**Parameters:**
- `input: String` - the input
- `inputFormat: InputFormat` - the input format
- `validate: Bool` - true to validate the input against the schema

**Returns:**
- `ValidationResult` - the validation result

#### `walk<T>(executionContext: ExecutionContext, input: String, inputFormat: InputFormat, outputFormat: OutputFormat<T>, validate: Bool): T`

Walk the input with execution context and formats.

**Parameters:**
- `executionContext: ExecutionContext` - the execution context
- `input: String` - the input
- `inputFormat: InputFormat` - the input format
- `outputFormat: OutputFormat<T>` - the output format
- `validate: Bool` - true to validate the input against the schema

**Returns:**
- `T` - the validation result

### Walk at Specific Node

#### `walkAtNode(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue, instanceLocation: JsonNodePath, validate: Bool): ValidationResult`

Walk at the node.

**Parameters:**
- `executionContext: ExecutionContext` - the execution content
- `node: JsonValue` - the current node
- `rootNode: JsonValue` - the root node
- `instanceLocation: JsonNodePath` - the instance location
- `validate: Bool` - true to validate the input against the schema

**Returns:**
- `ValidationResult` - the validation result

## Utility Methods

### `getValidators(): ArrayList<JsonValidator>`

Gets the validators for this schema.

**Returns:**
- `ArrayList<JsonValidator>` - the list of validators

### `getTypeValidator(): Option<TypeValidator>`

Gets the type validator for this schema.

**Returns:**
- `Option<TypeValidator>` - the type validator if present, None otherwise

### `initializeValidators(): Unit`

Initializes the validators' JsonSchema instances.

For avoiding issues with concurrency, in 1.0.49 the JsonSchema instances affiliated with validators were modified to no more preload the schema and lazy loading is used instead. This comes with the issue that this way you cannot rely on validating important schema features, in particular $ref resolution at instantiation from JsonSchemaFactory. By calling initializeValidators you can enforce preloading of the JsonSchema instances of the validators.

**Throws:**
- `Exception` - if remote references cannot be resolved or validation fails

### `createExecutionContext(): ExecutionContext`

Creates an ExecutionContext with configuration copied from the validation context. This method copies execution config defaults from the validation config.

**Returns:**
- `ExecutionContext` - the created ExecutionContext

### `toString(): String`

Returns a string representation of this schema.

**Returns:**
- `String` - string representation

## Implementation Details

JsonSchema instances are immutable once constructed and provide comprehensive JSON validation capabilities. The class supports various input formats, output formats, and execution contexts for flexible validation scenarios. Schema instances can be cached and reused across multiple validation operations.

---

# JsonSchemaRef

Helper class for lazy loading of JsonSchema instances through a supplier function.

## Constructor

### `public init(supplier: JsonSchemaRefSupplier)`

Creates a new JsonSchemaRef with the given supplier function.

**Parameters:**
- `supplier: JsonSchemaRefSupplier` - the function that provides the JsonSchema when needed

## Methods

### `getSchema(): ?JsonSchema`

Gets the schema from the supplier function.

**Returns:**
- `?JsonSchema` - the JsonSchema if available, None otherwise

---

# CachedJsonSchemaRef

Cached version of JsonSchemaRef that stores the loaded schema for subsequent calls.

## Constructors

### `public init(supplier: JsonSchemaRefSupplier)`

Creates a new CachedJsonSchemaRef with the given supplier function.

**Parameters:**
- `supplier: JsonSchemaRefSupplier` - the function that provides the JsonSchema when needed

### `public init(schemaRef: JsonSchemaRef)`

Creates a new CachedJsonSchemaRef from an existing JsonSchemaRef.

**Parameters:**
- `schemaRef: JsonSchemaRef` - the existing JsonSchemaRef to wrap with caching

## Methods

### `getSchema(): ?JsonSchema`

Gets the cached schema, loading it if not already cached.

**Returns:**
- `?JsonSchema` - the JsonSchema if available, None otherwise



## See Also

- [`JsonSchemaFactory`](JsonSchemaFactory.md) - for creating schema instances
- [`JsonSchemaFactoryBuilder`](JsonSchemaFactoryBuilder.md) - for factory configuration
- [`ValidationMessage`](ValidationMessage.md) - for validation error details
- [`ExecutionContext`](ExecutionContext.md) - for validation execution control
- [`SchemaValidatorsConfig`](SchemaValidatorsConfig.md) - for validation configuration
