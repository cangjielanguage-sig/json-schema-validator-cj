# ValidationMessageBuilder

Builder classes for creating ValidationMessage instances. These builders provide a fluent API for constructing ValidationMessage objects with various validation error details.

---

## ValidationMessageBuilder

Builder class for creating ValidationMessage instances. Provides a fluent API for constructing ValidationMessage objects with various validation error details. Extends ValidationMessageBuilderSupport for common builder functionality.

### Methods

#### `self(): ValidationMessageBuilder`

Returns this builder instance for method chaining.

**Returns:**
- `ValidationMessageBuilder` - this ValidationMessageBuilder instance

---

## ValidationMessageBuilderSupport

Abstract base class providing common functionality for ValidationMessage builders. This class contains all the setter methods and build logic for creating ValidationMessage instances. It uses a generic type parameter to support method chaining in subclasses.

### Abstract Methods

#### `self(): T`

Returns the concrete builder instance for method chaining.

**Returns:**
- `T` - the concrete builder instance

### Configuration Methods

#### `setType(mType: String): T`

Sets the validation error type.

**Parameters:**
- `mType: String` - the validation error type (e.g., "required", "type", etc.)

**Returns:**
- `T` - this builder instance for method chaining

#### `setCode(code: String): T`

Sets the specific error code for categorization.

**Parameters:**
- `code: String` - the error code

**Returns:**
- `T` - this builder instance for method chaining

#### `setInstanceLocation(instanceLocation: JsonNodePath): T`

Sets the location in the instance data where the error occurred.

**Parameters:**
- `instanceLocation: JsonNodePath` - the instance location

**Returns:**
- `T` - this builder instance for method chaining

#### `setSchemaLocation(schemaLocation: SchemaLocation): T`

Sets the location of the schema that caused the error.

**Parameters:**
- `schemaLocation: SchemaLocation` - the schema location

**Returns:**
- `T` - this builder instance for method chaining

#### `setEvaluationPath(evaluationPath: JsonNodePath): T`

Sets the evaluation path in the schema where the error occurred.

**Parameters:**
- `evaluationPath: JsonNodePath` - the evaluation path

**Returns:**
- `T` - this builder instance for method chaining

#### `setProperty(property: String): T`

Sets the property name associated with the error.

**Parameters:**
- `property: String` - the property name

**Returns:**
- `T` - this builder instance for method chaining

#### `setArguments(arguments: Array<ToString>): T`

Sets additional arguments for message formatting.

**Parameters:**
- `arguments: Array<ToString>` - the arguments array

**Returns:**
- `T` - this builder instance for method chaining

#### `setMessage(message: String): T`

Sets the error message text directly.

**Parameters:**
- `message: String` - the error message text

**Returns:**
- `T` - this builder instance for method chaining

#### `setMessageSupplier(messageSupplier: () -> String): T`

Sets a function to dynamically generate the error message.

**Parameters:**
- `messageSupplier: () -> String` - function that returns the error message

**Returns:**
- `T` - this builder instance for method chaining

#### `setMessageFormatter(messageFormatter: ?MessageFormatter): T`

Sets a message formatter for formatting error messages with arguments.

**Parameters:**
- `messageFormatter: ?MessageFormatter` - the message formatter

**Returns:**
- `T` - this builder instance for method chaining

#### `setMessageKey(messageKey: String): T`

Sets the message key for internationalization.

**Parameters:**
- `messageKey: String` - the message key

**Returns:**
- `T` - this builder instance for method chaining

#### `setInstanceNode(instanceNode: JsonValue): T`

Sets the JSON node from the instance that failed validation.

**Parameters:**
- `instanceNode: JsonValue` - the instance node

**Returns:**
- `T` - this builder instance for method chaining

#### `setSchemaNode(schemaNode: ?JsonValue): T`

Sets the JSON schema node that defined the constraint.

**Parameters:**
- `schemaNode: ?JsonValue` - the schema node

**Returns:**
- `T` - this builder instance for method chaining

### Build Method

#### `build(): ValidationMessage`

Builds a ValidationMessage instance from the configured values.

Creates a ValidationMessage using all the values set on this builder. If no message supplier is set, attempts to use the message formatter with the provided arguments.

**Returns:**
- `ValidationMessage` - the constructed ValidationMessage

**Throws:**
- `IllegalStateException` - if no message or message formatter is set

## Implementation Details

ValidationMessageBuilder classes provide a fluent API for constructing ValidationMessage instances. The builders use the abstract base class ValidationMessageBuilderSupport for common functionality and support method chaining through the generic type parameter.

## See Also

- [`ValidationMessage`](ValidationMessage.md) - for the main ValidationMessage class
- [`JsonSchema`](JsonSchema.md) - for schema validation
- [`JsonSchemaFactory`](JsonSchemaFactory.md) - for creating schemas
- [`ExecutionContext`](ExecutionContext.md) - for validation execution control
- [`SchemaLocation`](SchemaLocation.md) - for schema URI handling
- `JsonNodePath` - for JSON path representation
