# VersionFlag

`VersionFlag` is an enumeration of JSON Schema versions.

This enum represents the different versions of JSON Schema specification that are supported by the validator. Each version corresponds to a specific draft of the JSON Schema specification.

## Enum Values

| Value | Description |
|-------|-------------|
| `V4` | JSON Schema Draft 4 |
| `V6` | JSON Schema Draft 6 |
| `V7` | JSON Schema Draft 7 |
| `V201909` | JSON Schema Draft 2019-09 |
| `V202012` | JSON Schema Draft 2020-12 |

## Methods

### `getId(): String`

Gets the schema ID string for this version.

**Returns:**
- `String` - the schema ID corresponding to this version

---

### `getVersionFlagValue(): Int64`

Gets the numeric flag value for this version.

**Returns:**
- `Int64` - the bit flag value for this version

---

### `fromId(id: String): Option<VersionFlag>` (static)

Creates a VersionFlag from a schema ID string.

**Parameters:**
- `id: String` - the schema ID string to convert

**Returns:**
- `Option<VersionFlag>` - the corresponding VersionFlag, or None if the ID is not recognized

## Implementation Details

VersionFlag enum provides version identification and comparison capabilities for JSON Schema draft specifications. Each version maps to its corresponding specification URI and provides a unique bit flag value for efficient version operations.

## See Also

- [JsonSchemaFactory](JsonSchemaFactory.md) - Uses VersionFlag for schema creation

