# SchemaLoaders

`SchemaLoaders` is a collection for managing schema loaders from different sources (strings, files, URIs).

SchemaLoaders is a list of SchemaLoader implementations that wraps an internal ArrayList<SchemaLoader> and provides convenience methods for managing schema loading from various sources.

## Constructor

```cangjie
public init()
```

Creates a new empty SchemaLoaders instance.

## Collection Management

### `add(loader: SchemaLoader): Unit`

Add a SchemaLoader to the list.

**Parameters:**
- `loader: SchemaLoader` - the SchemaLoader to add

### `getAt(index: Int): SchemaLoader`

Get a SchemaLoader by index.

**Parameters:**
- `index: Int` - the index of the loader to retrieve

**Returns:**
- `SchemaLoader` - the SchemaLoader at the specified index

**Throws:**
- `IndexOutOfBoundsException` - if index is out of bounds

### `removeAt(index: Int): SchemaLoader`

Remove a loader by index.

**Parameters:**
- `index: Int` - the index of the loader to remove

**Returns:**
- `SchemaLoader` - the removed SchemaLoader

**Throws:**
- `IndexOutOfBoundsException` - if index is out of bounds

### `clear(): Unit`

Clear all loaders from the list.

### `size(): Int`

Get the number of loaders.

**Returns:**
- `Int` - the number of loaders in this collection

### `getLoaders(): List<SchemaLoader>`

Get all loaders as a List.

**Returns:**
- `List<SchemaLoader>` - a List containing all SchemaLoader instances

## Utility Methods

### `toString(): String`

String representation.

**Returns:**
- `String` - a string representation of this SchemaLoaders instance

## Factory Methods

### `builder(): SchemaLoadersBuilder` (static)

Creates a new SchemaLoadersBuilder instance.

**Returns:**
- `SchemaLoadersBuilder` - a new SchemaLoadersBuilder for configuring SchemaLoaders

## Implementation Details

### Internal Storage

SchemaLoaders uses an internal `ArrayList<SchemaLoader>` to store the collection of loaders. This provides efficient access and modification operations.

### Collection Operations

SchemaLoaders provides efficient collection management operations through its internal ArrayList storage, supporting indexed access, removal, and iteration over schema loaders.

### Usage Pattern

SchemaLoaders is typically used in conjunction with JsonSchemaFactory to provide custom schema loading capabilities:

1. Create a SchemaLoaders instance
2. Add various SchemaLoader implementations
3. Configure JsonSchemaFactory with the SchemaLoaders

## See Also

- [`SchemaLoader`](SchemaLoader.md) - for the interface implemented by individual loader instances
- [`SchemaLoadersBuilder`](SchemaLoadersBuilder.md) - for builder pattern construction
- [`JsonSchemaFactory`](JsonSchemaFactory.md) - for using SchemaLoaders with schema factories
- `MapSchemaLoader` - for map-based schema loading
