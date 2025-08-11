# JsonSchemaFactoryBuilder

Builder class for creating [`JsonSchemaFactory`](JsonSchemaFactory.md) instances. This class provides a fluent API for configuring and building JsonSchemaFactory instances with custom settings such as meta-schemas, loaders, mappers, and caching options.

## Constructor

### `public init()`

Default constructor that initializes the builder with default settings.

## Methods

### `jsonNodeReader(jsonNodeReader: JsonNodeReader): JsonSchemaFactoryBuilder`

Sets the json node reader to read the data. If set this takes precedence over the configured json mapper and yaml mapper. A location aware object reader can be created using `JsonNodeReader.builder().locationAware().build()`.

**Parameters:**
- `jsonNodeReader: JsonNodeReader` - the object reader

**Returns:**
- `JsonSchemaFactoryBuilder` - the builder

### `defaultMetaSchemaIri(defaultMetaSchemaIri: String): JsonSchemaFactoryBuilder`

Sets the default meta schema IRI.

**Parameters:**
- `defaultMetaSchemaIri: String` - the default meta schema IRI

**Returns:**
- `JsonSchemaFactoryBuilder` - the builder

### `metaSchemaFactory(jsonMetaSchemaFactory: JsonMetaSchemaFactory): JsonSchemaFactoryBuilder`

Sets the meta schema factory.

**Parameters:**
- `jsonMetaSchemaFactory: JsonMetaSchemaFactory` - the meta schema factory

**Returns:**
- `JsonSchemaFactoryBuilder` - the builder

### `metaSchema(jsonMetaSchema: JsonMetaSchema): JsonSchemaFactoryBuilder`

Adds a meta schema.

**Parameters:**
- `jsonMetaSchema: JsonMetaSchema` - the meta schema

**Returns:**
- `JsonSchemaFactoryBuilder` - the builder

### `metaSchemas(jsonMetaSchemas: Collection<JsonMetaSchema>): JsonSchemaFactoryBuilder`

Adds multiple meta schemas.

**Parameters:**
- `jsonMetaSchemas: Collection<JsonMetaSchema>` - the meta schemas

**Returns:**
- `JsonSchemaFactoryBuilder` - the builder

### `enableSchemaCache(enableSchemaCache: Bool): JsonSchemaFactoryBuilder`

Enables or disables schema caching.

**Parameters:**
- `enableSchemaCache: Bool` - whether to enable schema caching

**Returns:**
- `JsonSchemaFactoryBuilder` - the builder

### `schemaLoaders(builder: SchemaLoadersBuilder): JsonSchemaFactoryBuilder`

Sets the schema loaders builder.

**Parameters:**
- `builder: SchemaLoadersBuilder` - the schema loaders builder

**Returns:**
- `JsonSchemaFactoryBuilder` - the builder

### `schemaMappers(builder: SchemaMappersBuilder): JsonSchemaFactoryBuilder`

Sets the schema mappers builder.

**Parameters:**
- `builder: SchemaMappersBuilder` - the schema mappers builder

**Returns:**
- `JsonSchemaFactoryBuilder` - the builder

### `build(): JsonSchemaFactory`

Builds a JsonSchemaFactory.

**Returns:**
- `JsonSchemaFactory` - the JsonSchemaFactory

## Implementation Details

JsonSchemaFactoryBuilder follows the builder pattern with a fluent API for configuring JsonSchemaFactory instances. The builder supports customization of JSON node readers, meta-schemas, schema loaders, mappers, and caching options.

## See Also

- [`JsonSchemaFactory`](JsonSchemaFactory.md) - the main factory class
- [`SchemaLoadersBuilder`](SchemaLoadersBuilder.md) - for custom schema loading
- [`SchemaMappersBuilder`](SchemaMappersBuilder.md) - for custom schema mapping
- `JsonNodeReader` - for custom JSON parsing
