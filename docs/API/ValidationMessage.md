# ValidationMessage

`ValidationMessage` represents validation error messages returned by the validator. This class contains detailed information about validation failures including error codes, locations, and custom messages. It implements serialization for output formatting and provides access to validation context information.

ValidationMessage implements the `ToString`, `Hashable`, `Equatable`, and `Serializable` interfaces, making it suitable for use in collections and JSON output.

## Constructor

```cangjie
public init(
    messageType: ?String,
    code: ?String,
    evaluationPath: ?JsonNodePath,
    schemaLocation: ?SchemaLocation,
    instanceLocation: ?JsonNodePath,
    property: ?String,
    arguments: ?Array<ToString>,
    messageKey: ?String,
    messageSupplier: ?() -> String,
    instanceNode: ?JsonValue,
    schemaNode: ?JsonValue
)
```

Creates a new ValidationMessage with all validation error details.

**Parameters:**
- `messageType: ?String` - the validation error type (e.g., "required", "type", etc.)
- `code: ?String` - the specific error code for categorization
- `evaluationPath: ?JsonNodePath` - the evaluation path in the schema where the error occurred
- `schemaLocation: ?SchemaLocation` - the location of the schema that caused the error
- `instanceLocation: ?JsonNodePath` - the location in the instance data where the error occurred
- `property: ?String` - the property name associated with the error (if applicable)
- `arguments: ?Array<ToString>` - additional arguments for message formatting
- `messageKey: ?String` - the message key for internationalization
- `messageSupplier: ?() -> String` - function to generate the error message text
- `instanceNode: ?JsonValue` - the JSON node from the instance that failed validation
- `schemaNode: ?JsonValue` - the JSON schema node that defined the constraint

## Information Methods

### `getType(): ?String`

Gets the validation message type.

**Returns:**
- `?String` - the validation message type (e.g., "required", "type", etc.)

### `getCode(): ?String`

Gets the specific error code for categorization.

**Returns:**
- `?String` - the error code

### `getEvaluationPath(): ?JsonNodePath`

Gets the evaluation path in the schema where the error occurred.

**Returns:**
- `?JsonNodePath` - the evaluation path

### `getSchemaLocation(): ?SchemaLocation`

Gets the location of the schema that caused the error.

**Returns:**
- `?SchemaLocation` - the schema location

### `getInstanceLocation(): ?JsonNodePath`

Gets the location in the instance data where the error occurred.

**Returns:**
- `?JsonNodePath` - the instance location

### `getProperty(): ?String`

Gets the property name associated with the error.

**Returns:**
- `?String` - the property name if applicable

### `getArguments(): ?Array<ToString>`

Gets additional arguments for message formatting.

**Returns:**
- `?Array<ToString>` - the arguments array

### `getMessageKey(): ?String`

Gets the message key for internationalization.

**Returns:**
- `?String` - the message key

### `getInstanceNode(): ?JsonValue`

Gets the JSON node from the instance that failed validation.

**Returns:**
- `?JsonValue` - the instance node

### `getSchemaNode(): ?JsonValue`

Gets the JSON schema node that defined the constraint.

**Returns:**
- `?JsonValue` - the schema node

## Utility Methods

### `getMessage(): String`

Gets the formatted validation error message.

**Returns:**
- `String` - the error message text, or empty string if no message supplier is set

### `getError(): String`

Gets the error portion of the message, removing any location prefix.

This method extracts the actual error text from the full message, removing the location prefix (text before the first colon).

**Returns:**
- `String` - the error text without location information

### `toString(): String`

Returns the string representation of this validation message.

**Returns:**
- `String` - the formatted error message

### `toJsonString(): String`

Converts this validation message to a JSON string representation.

**Returns:**
- `String` - the validation message serialized as JSON string

## Comparison & Hashing

### `hashCode(): Int64`

Computes the hash code for this validation message.

The hash code is computed based on type, code, evaluation path, instance location, arguments, and message key.

**Returns:**
- `Int64` - the hash code

### `operator ==(other: ValidationMessage): Bool`

Compares this validation message with another for equality.

Two validation messages are considered equal if they have the same type, code, evaluation path, instance location, arguments, and message key.

**Parameters:**
- `other: ValidationMessage` - the other validation message to compare with

**Returns:**
- `Bool` - true if the messages are equal, false otherwise

## Serialization

### `serialize(): DataModel`

Serializes this validation message to a DataModel for JSON output.

Creates a structured representation of the validation message including type, code, message, locations, and other metadata. Only non-null fields are included in the serialized output.

**Returns:**
- `DataModel` - the serialized DataModel representation

### `deserialize(dataModel: DataModel): ValidationMessage` (static)

Deserializes a ValidationMessage from a DataModel.

Creates a ValidationMessage instance from a structured DataModel representation, typically obtained from JSON parsing. Only basic fields are deserialized.

**Parameters:**
- `dataModel: DataModel` - the DataModel to deserialize from

**Returns:**
- `ValidationMessage` - the deserialized ValidationMessage

**Throws:**
- `Exception` - if the dataModel is not a DataModelStruct

## Implementation Details

ValidationMessage instances are immutable and provide structured access to validation error information. The class supports both serialization to JSON format and deserialization from structured data models.

## See Also

- [`ValidationMessageBuilder`](ValidationMessageBuilder.md) - for builder classes to create ValidationMessage instances
- [`JsonSchema`](JsonSchema.md) - for schema validation
- [`JsonSchemaFactory`](JsonSchemaFactory.md) - for creating schemas
- [`ExecutionContext`](ExecutionContext.md) - for validation execution control
- [`SchemaLocation`](SchemaLocation.md) - for schema URI handling
- `JsonNodePath` - for JSON path representation
