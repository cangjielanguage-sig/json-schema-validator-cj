# SchemaMappers

`SchemaMappers` is a collection for managing schema mappers for schema resolution and reference handling.

SchemaMappers is a list of SchemaMapper implementations that wraps an internal ArrayList<SchemaMapper> and provides convenience methods for managing schema mapping and reference resolution.

## Constructor

```cangjie
public init()
```

Creates a new empty SchemaMappers instance.

## Collection Management

### `add(mapper: SchemaMapper): Unit`

Add a SchemaMapper to the list.

**Parameters:**
- `mapper: SchemaMapper` - the SchemaMapper to add

### `getAt(index: Int): SchemaMapper`

Get a SchemaMapper by index.

**Parameters:**
- `index: Int` - the index of the mapper to retrieve

**Returns:**
- `SchemaMapper` - the SchemaMapper at the specified index

**Throws:**
- `IndexOutOfBoundsException` - if index is out of bounds

### `removeAt(index: Int): SchemaMapper`

Remove a mapper by index.

**Parameters:**
- `index: Int` - the index of the mapper to remove

**Returns:**
- `SchemaMapper` - the removed SchemaMapper

**Throws:**
- `IndexOutOfBoundsException` - if index is out of bounds

### `clear(): Unit`

Clear all mappers from the list.

### `size(): Int`

Get the number of mappers.

**Returns:**
- `Int` - the number of mappers in this collection

### `getMappers(): List<SchemaMapper>`

Get all mappers as a List.

**Returns:**
- `List<SchemaMapper>` - a List containing all SchemaMapper instances

### `isEmpty(): Bool`

Check if the list is empty.

**Returns:**
- `Bool` - true if the list contains no mappers, false otherwise

## Utility Methods

### `toString(): String`

String representation.

**Returns:**
- `String` - a string representation of this SchemaMappers instance

## Factory Methods

### `builder(): SchemaMappersBuilder` (static)

Creates a new SchemaMappersBuilder instance.

**Returns:**
- `SchemaMappersBuilder` - a new SchemaMappersBuilder for configuring SchemaMappers

## Implementation Details

### Internal Storage

SchemaMappers uses an internal `ArrayList<SchemaMapper>` to store the collection of mappers. This provides efficient access and modification operations.

### Collection Operations

SchemaMappers provides efficient collection management operations through its internal ArrayList storage, supporting indexed access, removal, and iteration over schema mappers.

### Mapping Resolution

SchemaMappers typically processes mappers in the order they were added, allowing for:
- **Priority-based resolution**: Earlier mappers take precedence
- **Fallback mechanisms**: Later mappers serve as fallbacks
- **Composite mapping strategies**: Combine multiple mapping approaches

## See Also

- [`SchemaMapper`](SchemaMapper.md) - for the interface implemented by individual mapper instances
- [`SchemaMappersBuilder`](SchemaMappersBuilder.md) - for builder pattern construction
- [`JsonSchemaFactory`](JsonSchemaFactory.md) - for using SchemaMappers with schema factories
- `PrefixSchemaMapper` - for prefix-based schema mapping
- `MapSchemaMapper` - for map-based schema mapping
