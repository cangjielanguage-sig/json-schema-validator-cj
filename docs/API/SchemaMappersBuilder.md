# SchemaMappersBuilder

`SchemaMappersBuilder` is a builder class for creating SchemaMappers instances.

SchemaMappersBuilder provides a fluent API for constructing SchemaMappers with various schema mapping configurations including prefix mapping, map-based mapping, and conditional mapping functions.

## Constructors

### `init()`

```cangjie
public init()
```

Creates a new empty SchemaMappersBuilder.

### `init(copy: SchemaMappersBuilder)`

```cangjie
public init(copy: SchemaMappersBuilder)
```

Creates a new SchemaMappersBuilder by copying another builder.

**Parameters:**
- `copy: SchemaMappersBuilder` - the SchemaMappersBuilder to copy from

## Builder Configuration

### `withBuilder(builder: SchemaMappersBuilder): SchemaMappersBuilder`

Merges another builder's mappers into this builder.

**Parameters:**
- `builder: SchemaMappersBuilder` - the SchemaMappersBuilder to merge from

**Returns:**
- `SchemaMappersBuilder` - this builder instance for method chaining

### `add(schemaMapper: SchemaMapper): SchemaMappersBuilder`

Adds a schema mapper.

**Parameters:**
- `schemaMapper: SchemaMapper` - the schema mapper

**Returns:**
- `SchemaMappersBuilder` - this builder instance for method chaining

## Mapping Configuration Methods

### `mapPrefix(source: String, replacement: String): SchemaMappersBuilder`

Maps a schema given a source prefix with a replacement.

**Parameters:**
- `source: String` - the source prefix
- `replacement: String` - the replacement prefix

**Returns:**
- `SchemaMappersBuilder` - this builder instance for method chaining

### `mappings(mappings: Map<String, String>): SchemaMappersBuilder`

Sets the mappings using a map.

**Parameters:**
- `mappings: Map<String, String>` - the mappings from source IRI to target IRI

**Returns:**
- `SchemaMappersBuilder` - this builder instance for method chaining

### `mappings(mappings: (String) -> ?String): SchemaMappersBuilder`

Sets the function that maps the IRI to another IRI.

**Parameters:**
- `mappings: (String) -> ?String` - the mapping function

**Returns:**
- `SchemaMappersBuilder` - this builder instance for method chaining

### `mappings(test: (String) -> Bool, mappings: (String) -> ?String): SchemaMappersBuilder`

Sets the function that maps the IRI to another IRI if the predicate is true.

**Parameters:**
- `test: (String) -> Bool` - the predicate function to test if mapping should be applied
- `mappings: (String) -> ?String` - the mapping function

**Returns:**
- `SchemaMappersBuilder` - this builder instance for method chaining

## Build Method

### `build(): SchemaMappers`

Builds a SchemaMappers instance.

**Returns:**
- `SchemaMappers` - the configured SchemaMappers

## Implementation Details

### Fluent API

SchemaMappersBuilder follows the builder pattern with a fluent API, allowing method chaining for convenient configuration.

### Internal State

The builder maintains an internal SchemaMappers instance that accumulates the configuration. The `build()` method returns this accumulated instance.

### Copy Constructor

The copy constructor enables creating a new builder based on an existing one, useful for creating variations of mapper configurations.

### Mapping Types

The builder provides convenient methods for different mapping strategies:
- **Prefix Mapping**: Direct prefix replacement using `mapPrefix()`
- **Map-based Mapping**: Static mapping using `Map<String, String>`
- **Function-based Mapping**: Dynamic mapping using functions
- **Conditional Mapping**: Mapping with predicates for selective application

 ## See Also

- [`SchemaMapper`](SchemaMapper.md) - for the interface implemented by individual mapper instances
- [`SchemaMappers`](SchemaMappers.md) - for the main SchemaMappers class
- [`JsonSchemaFactory`](JsonSchemaFactory.md) - for using SchemaMappers with schema factories
- `PrefixSchemaMapper` - for prefix-based schema mapping
- `MapSchemaMapper` - for map-based schema mapping
