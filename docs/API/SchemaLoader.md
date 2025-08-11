# SchemaLoader

`SchemaLoader` is an interface for loading JSON Schemas from various sources (file, URL, etc.).

Implementations may support mapping retrieval URIs and custom loader hooks. This interface allows for flexible schema loading strategies including file-based, network-based, and in-memory loading.

## Type Aliases

### `InputStreamSource`

```cangjie
type InputStreamSource = () -> InputStream
```

Type alias for a function that returns an InputStream.

InputStreamSource represents a factory function that can provide an InputStream when called. This is used for deferred loading of schema content, allowing for lazy evaluation and resource management.

## Interface Methods

### `loadSchema(uri: AbsoluteIri): ?InputStreamSource`

Load a schema by URI, returning the schema content as a function that returns a stream of bytes if found.

**Parameters:**
- `uri: AbsoluteIri` - the absolute IRI of the schema to load

**Returns:**
- `?InputStreamSource` - an InputStreamSource function if the schema is found, None if not found

**Description:**
This method attempts to locate and load a schema identified by the given absolute IRI. If the schema is found, it returns a function that can be called to obtain an InputStream containing the schema content. If the schema is not found or cannot be loaded, it returns None.

The deferred loading pattern (returning a function rather than the InputStream directly) allows for:
- **Resource Management**: Streams can be opened only when needed
- **Error Handling**: Loading errors can be handled at the point of use
- **Performance**: Avoids opening multiple streams unnecessarily

## See Also

- [`SchemaLoaders`](SchemaLoaders.md) - for managing collections of SchemaLoader instances
- [`SchemaLoadersBuilder`](SchemaLoadersBuilder.md) - for builder pattern construction
- [`JsonSchemaFactory`](JsonSchemaFactory.md) - for using SchemaLoader with schema factories
- [`AbsoluteIri`](SchemaLocation.md) - for URI handling
- `MapSchemaLoader` - for map-based schema loading implementation
