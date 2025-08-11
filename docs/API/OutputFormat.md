# OutputFormat

`OutputFormat<T>` is a generic interface for formatting validation results into different output types. Implementations can customize execution context and format validation messages according to specific needs.

## Interface Methods

### `customize(executionContext: ExecutionContext, validationContext: ValidationContext): Unit`

Customize the execution context before validation.

The validation context should only be used for reference as it is shared.

**Parameters:**
- `executionContext: ExecutionContext` - the execution context to customize
- `validationContext: ValidationContext` - the validation context for reference

### `format(jsonSchema: JsonSchema, validationMessages: Set<ValidationMessage>, executionContext: ExecutionContext, validationContext: ValidationContext): T`

Formats the validation results.

**Parameters:**
- `jsonSchema: JsonSchema` - the schema used for validation
- `validationMessages: Set<ValidationMessage>` - the validation messages from validation
- `executionContext: ExecutionContext` - the execution context
- `validationContext: ValidationContext` - the validation context

**Returns:**
- `T` - the formatted result of type T

---

# DefaultOutputFormat

The Default output format.

DefaultOutputFormat returns validation messages as-is without any transformation. It disables annotation collection for performance.

## Type

Implements `OutputFormat<Set<ValidationMessage>>`

## Behavior

- **Output Type**: `Set<ValidationMessage>`
- **Customization**: Disables annotation collection
- **Transformation**: None - returns messages as-is

---

# BooleanOutputFormat

The Boolean output format.

BooleanOutputFormat returns a boolean indicating whether validation passed (true) or failed (false). It enables fail-fast mode and disables annotation collection for optimal performance.

## Type

Implements `OutputFormat<Bool>`

## Behavior

- **Output Type**: `Bool`
- **Customization**: Disables annotation collection and enables fail-fast mode
- **Transformation**: Returns `true` if validation messages are empty, `false` otherwise

---

# FlagOutputFormat

The Flag output format.

FlagOutputFormat returns an `OutputFlag` indicating whether validation passed. It enables fail-fast mode and disables annotation collection for optimal performance.

## Type

Implements `OutputFormat<OutputFlag>`

## Behavior

- **Output Type**: `OutputFlag`
- **Customization**: Disables annotation collection and enables fail-fast mode
- **Transformation**: Wraps the boolean pass/fail state in `OutputFlag`

---

# ListOutputFormat

The List output format.

ListOutputFormat formats validation results as a list-based OutputUnit. It uses an assertion mapper to transform validation messages into assertion error values.

## Type

Implements `OutputFormat<OutputUnit>`

## Constructors

### `init()`

Creates a ListOutputFormat with default assertion mapper.

### `init(assertionMapper: (ValidationMessage) -> AssertionErrorValue)`

Creates a ListOutputFormat with custom assertion mapper.

**Parameters:**
- `assertionMapper: (ValidationMessage) -> AssertionErrorValue` - function to map validation messages to assertion error values

## Behavior

- **Output Type**: `OutputUnit`
- **Customization**: No execution context changes
- **Transformation**: Uses ListOutputUnitFormatter with assertion mapper

---

# HierarchicalOutputFormat

The Hierarchical output format.

HierarchicalOutputFormat formats validation results as a hierarchical OutputUnit structure. It uses an assertion mapper to transform validation messages and organizes them in a tree-like structure.

## Type

Implements `OutputFormat<OutputUnit>`

## Constructors

### `init()`

Creates a HierarchicalOutputFormat with default assertion mapper.

### `init(assertionMapper: (ValidationMessage) -> AssertionErrorValue)`

Creates a HierarchicalOutputFormat with custom assertion mapper.

**Parameters:**
- `assertionMapper: (ValidationMessage) -> AssertionErrorValue` - function to map validation messages to assertion error values

## Behavior

- **Output Type**: `OutputUnit`
- **Customization**: No execution context changes
- **Transformation**: Uses HierarchicalOutputUnitFormatter with assertion mapper

---

# ResultOutputFormat

The Result output format. Wraps validation messages and execution context into a ValidationResult object. Primarily intended for internal use.

## Type

Implements `OutputFormat<ValidationResult>`

## Behavior

- **Output Type**: `ValidationResult`
- **Customization**: No execution context changes
- **Transformation**: Wraps messages and context into ValidationResult
- **Availability**: Internal use only, not exposed to consumers

---

# OutputFormats

Formats for validation output.

This class provides static instances of different output formats for validation results including default, boolean, flag, list, hierarchical, and result formats.

## Static Constants

### `DEFAULT: DefaultOutputFormat`

The Default output format instance.

Returns validation messages as-is without transformation.

### `BOOLEAN: BooleanOutputFormat`

The Boolean output format instance.

Returns true if validation passed, false if validation failed.

### `FLAG: FlagOutputFormat`

The Flag output format instance.

Represents validation success/failure as an `OutputFlag` value.

### `LIST: ListOutputFormat`

The List output format instance.

Formats validation results as a list-based OutputUnit structure.

### `HIERARCHICAL: HierarchicalOutputFormat`

The Hierarchical output format instance.

Formats validation results as a hierarchical OutputUnit structure.

### `RESULT: ResultOutputFormat`

The Result output format instance.

Wraps validation messages and execution context into ValidationResult. Primarily intended for internal use.

## Implementation Details

### Format Selection

Different output formats serve different use cases:
- **DEFAULT**: When you need the raw validation messages
- **BOOLEAN**: When you only need to know if validation passed/failed
- **LIST**: When you need structured output in list format
- **HIERARCHICAL**: When you need structured output in tree format
- **FLAG**: When you need a compact success/failure flag object
- **RESULT**: Primarily for internal framework use

### Format Characteristics

Different output formats provide specific behaviors: Boolean format enables fail-fast execution, Default format returns raw messages, and List/Hierarchical formats provide structured output through specialized formatters.

### Assertion Mapping

List and Hierarchical formats support custom assertion mappers for transforming validation messages into specific error value formats.

## See Also

- [`ValidationMessage`](ValidationMessage.md) - for validation error details
- [`JsonSchema`](JsonSchema.md) - for schema validation
- [`ExecutionContext`](ExecutionContext.md) - for validation execution control
- `ValidationContext` - for validation state
- `OutputUnit` - for structured output representation
- `ValidationResult` - for result wrapping
