# SchemaLoadersBuilder

`SchemaLoadersBuilder` is a builder class for creating SchemaLoaders instances.

SchemaLoadersBuilder provides a fluent API for constructing SchemaLoaders with various schema loading configurations including map-based loaders and custom loader implementations.

## Constructors

### `init()`

```cangjie
public init()
```

Creates a new empty SchemaLoadersBuilder.

### `init(copy: SchemaLoadersBuilder)`

```cangjie
public init(copy: SchemaLoadersBuilder)
```

Creates a new SchemaLoadersBuilder by copying another builder.

**Parameters:**
- `copy: SchemaLoadersBuilder` - the SchemaLoadersBuilder to copy from

## Builder Configuration

### `withBuilder(builder: SchemaLoadersBuilder): SchemaLoadersBuilder`

Merges another builder's loaders into this builder.

**Parameters:**
- `builder: SchemaLoadersBuilder` - the SchemaLoadersBuilder to merge from

**Returns:**
- `SchemaLoadersBuilder` - this builder instance for method chaining

### `add(schemaLoader: SchemaLoader): SchemaLoadersBuilder`

Adds a schema loader.

**Parameters:**
- `schemaLoader: SchemaLoader` - the schema loader

**Returns:**
- `SchemaLoadersBuilder` - this builder instance for method chaining

## Schema Configuration Methods

### `schemas(schemas: Map<String, String>): SchemaLoadersBuilder`

Sets the schema data by absolute IRI using a map.

**Parameters:**
- `schemas: Map<String, String>` - the map of IRI to schema data

**Returns:**
- `SchemaLoadersBuilder` - this builder instance for method chaining

### `schemas(schemas: (String) -> ?String): SchemaLoadersBuilder`

Sets the schema data by absolute IRI using a function.

**Parameters:**
- `schemas: (String) -> ?String` - the function that returns schema data given IRI

**Returns:**
- `SchemaLoadersBuilder` - this builder instance for method chaining

### `schemas<T>(mapIriToObject: (String) -> ?Any, mapObjectToData: (Any) -> String): SchemaLoadersBuilder`

Sets the schema data by using two mapping functions.

Firstly to map the IRI to an object. If the object is null no mapping is performed. Next to map the object to the schema data.

**Parameters:**
- `mapIriToObject: (String) -> ?Any` - the mapping of IRI to object
- `mapObjectToData: (Any) -> String` - the mapping of object to schema data

**Returns:**
- `SchemaLoadersBuilder` - this builder instance for method chaining

## Build Method

### `build(): SchemaLoaders`

Builds a SchemaLoaders instance.

**Returns:**
- `SchemaLoaders` - the configured SchemaLoaders

## Implementation Details

### Fluent API

SchemaLoadersBuilder follows the builder pattern with a fluent API, allowing method chaining for convenient configuration:

```cangjie
let loaders = SchemaLoaders.builder()
    .add(customLoader)
    .schemas(schemaMap)
    .build()
```

### Internal State

The builder maintains an internal SchemaLoaders instance that accumulates the configuration. The `build()` method returns this accumulated instance.

### Copy Constructor

The copy constructor enables creating a new builder based on an existing one, useful for creating variations of loader configurations.

### Map-based Loading

The `schemas()` methods provide convenient ways to configure map-based schema loading:
- **Map-based**: Direct mapping from IRI strings to schema content
- **Function-based**: Dynamic schema resolution using a function
- **Two-stage mapping**: Flexible mapping with intermediate object transformation

 ## See Also

- [`SchemaLoader`](SchemaLoader.md) - for the interface implemented by individual loader instances
- [`SchemaLoaders`](SchemaLoaders.md) - for the main SchemaLoaders class
- [`JsonSchemaFactory`](JsonSchemaFactory.md) - for using SchemaLoaders with schema factories
- `MapSchemaLoader` - for map-based schema loading
