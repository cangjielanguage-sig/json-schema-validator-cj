# InputFormat

`InputFormat` is an enumeration of input data formats.

This enum represents the different formats of input data that can be validated by the JSON Schema validator. It defines the supported data formats for validation operations.

## Enum Values

| Value | Description |
|-------|-------------|
| `JSON` | JSON data format. |
| `YAML` | YAML data format. Not supported yet in Cangjie (as of Cangjie SDK 1.0.0). |

## Implementation Details

### Current Support

Currently, only JSON format is fully supported by the validator. YAML support is planned for future releases but is not yet implemented in the Cangjie STDX library.

### Usage Context

The InputFormat enum is used throughout the validation system to specify the expected format of input data. This allows the validator to apply appropriate parsing and validation logic based on the data format.

## See Also

- [`JsonSchema`](JsonSchema.md) - for schema validation operations
- [`JsonSchemaFactory`](JsonSchemaFactory.md) - for creating schema instances
