# JsonSchemaFactory

`JsonSchemaFactory` is the main entry point for creating JSON schemas. This factory provides methods to create `JsonSchema` instances from various sources such as strings, input streams, and schema locations. It manages schema caching, meta-schema resolution, and validation context creation.

## Constructor

### `public init(...)`

Creates a new JsonSchemaFactory with all configuration options.

**Parameters:**
- `jsonNodeReader: JsonNodeReader` - the JSON node reader for parsing JSON content
- `defaultMetaSchemaIri: String` - the default meta-schema IRI to use when no $schema is specified
- `schemaLoadersBuilder: SchemaLoadersBuilder` - builder for configuring schema loaders
- `schemaMappersBuilder: SchemaMappersBuilder` - builder for configuring schema mappers
- `metaSchemas: ConcurrentHashMap<String, JsonMetaSchema>` - map of available meta-schemas indexed by IRI
- `enableSchemaCache: Bool` - whether to enable caching of loaded schemas
- `metaSchemaFactory: JsonMetaSchemaFactory` - factory for creating meta-schema instances

## Static Methods

### `normalizeMetaSchemaUri(id: String): String`

Normalizes the standard JSON schema dialects. This should not normalize any other unrecognized dialects.

**Parameters:**
- `id: String` - the $schema identifier

**Returns:**
- `String` - the normalized uri

### `getInstance(versionFlag: VersionFlag): JsonSchemaFactory`

Creates a factory instance with a default schema dialect. The schema dialect will only be used if the input does not specify a $schema.

**Parameters:**
- `versionFlag: VersionFlag` - the default schema version flag

**Returns:**
- `JsonSchemaFactory` - the configured JsonSchemaFactory instance

### `getInstance(versionFlag: VersionFlag, builderCustomizer: ?(JsonSchemaFactoryBuilder) -> Unit): JsonSchemaFactory`

Creates a factory instance with a default schema dialect and custom builder configuration. The schema dialect will only be used if the input does not specify a $schema.

**Parameters:**
- `versionFlag: VersionFlag` - the default schema version flag
- `builderCustomizer: ?(JsonSchemaFactoryBuilder) -> Unit` - optional function to customize the factory builder

**Returns:**
- `JsonSchemaFactory` - the configured JsonSchemaFactory instance

### `checkVersion(versionFlag: ?VersionFlag): ?JsonSchemaVersion`

Gets the json schema version to get the meta schema. This throws an `IllegalArgumentException` for an unsupported value.

**Parameters:**
- `versionFlag: ?VersionFlag` - the schema dialect

**Returns:**
- `?JsonSchemaVersion` - the version

### `builder(): JsonSchemaFactoryBuilder`

Creates a new JsonSchemaFactoryBuilder instance.

**Returns:**
- `JsonSchemaFactoryBuilder` - a new JsonSchemaFactoryBuilder

### `builder(blueprint: JsonSchemaFactory): JsonSchemaFactoryBuilder`

Builder from an existing `JsonSchemaFactory`.

**Example:**
```cangjie
JsonSchemaFactory.builder(JsonSchemaFactory.getInstance(SpecVersion.VersionFlag.V201909));
```

**Parameters:**
- `blueprint: JsonSchemaFactory` - the existing factory

**Returns:**
- `JsonSchemaFactoryBuilder` - the builder

## Instance Methods

### Schema Creation Methods

#### `create(validationContext: ValidationContext, schemaLocation: SchemaLocation, evaluationPath: JsonNodePath, schemaNode: JsonValue, parentSchema: ?JsonSchema): JsonSchema`

Creates a JSON schema from validation context and schema node.

**Parameters:**
- `validationContext: ValidationContext` - the validation context
- `schemaLocation: SchemaLocation` - the schema location
- `evaluationPath: JsonNodePath` - the evaluation path
- `schemaNode: JsonValue` - the schema node
- `parentSchema: ?JsonSchema` - the parent schema

**Returns:**
- `JsonSchema` - the created JsonSchema instance

### Meta-Schema Methods

#### `getMetaSchema(iri: String, config: SchemaValidatorsConfig): JsonMetaSchema`

Gets the meta-schema that is available to the factory.

**Parameters:**
- `iri: String` - the IRI of the meta-schema
- `config: SchemaValidatorsConfig` - the schema validators config

**Returns:**
- `JsonMetaSchema` - the meta-schema

### Schema from String

#### `getSchema(schema: String): JsonSchema`

Creates a JSON schema from a string representation.

> ⚠️ **Warning**: Using this method is not recommended as there is potentially no base IRI for resolving references to the absolute IRI. Consider using `getSchema(SchemaLocation)` instead.

**Parameters:**
- `schema: String` - the schema data as a string

**Returns:**
- `JsonSchema` - the created JsonSchema instance

#### `getSchema(schema: String, config: SchemaValidatorsConfig): JsonSchema`

Creates a JSON schema from a string with configuration.

> ⚠️ **Warning**: Using this is not recommended as there is potentially no base IRI for resolving references to the absolute IRI.

**Parameters:**
- `schema: String` - the schema data as a string
- `config: SchemaValidatorsConfig` - the config

**Returns:**
- `JsonSchema` - the schema

#### `getSchema(schema: String, inputFormat: InputFormat): JsonSchema`

Creates a JSON schema from a string with specified format.

> ⚠️ **Warning**: Using this is not recommended as there is potentially no base IRI for resolving references to the absolute IRI.

**Parameters:**
- `schema: String` - the schema data as a string
- `inputFormat: InputFormat` - input format

**Returns:**
- `JsonSchema` - the schema

#### `getSchema(schema: String, inputFormat: InputFormat, config: SchemaValidatorsConfig): JsonSchema`

Creates a JSON schema from a string with specified format and configuration.

> ⚠️ **Warning**: Using this is not recommended as there is potentially no base IRI for resolving references to the absolute IRI.

**Parameters:**
- `schema: String` - the schema data as a string
- `inputFormat: InputFormat` - input format
- `config: SchemaValidatorsConfig` - the config

**Returns:**
- `JsonSchema` - the schema

### Schema from InputStream

#### `getSchema(schemaStream: InputStream): JsonSchema`

Creates a JSON schema from an input stream.

> ⚠️ **Warning**: Using this is not recommended as there is potentially no base IRI for resolving references to the absolute IRI.

**Parameters:**
- `schemaStream: InputStream` - the input stream with the schema data

**Returns:**
- `JsonSchema` - the schema

#### `getSchema(schemaStream: InputStream, config: SchemaValidatorsConfig): JsonSchema`

Creates a JSON schema from an input stream with configuration.

> ⚠️ **Warning**: Using this is not recommended as there is potentially no base IRI for resolving references to the absolute IRI.

**Parameters:**
- `schemaStream: InputStream` - the input stream with the schema data
- `config: SchemaValidatorsConfig` - the config

**Returns:**
- `JsonSchema` - the schema

#### `getSchema(schemaStream: InputStream, inputFormat: InputFormat, config: SchemaValidatorsConfig): JsonSchema`

Creates a JSON schema from an input stream with specified format and configuration.

> ⚠️ **Warning**: Using this is not recommended as there is potentially no base IRI for resolving references to the absolute IRI.

**Parameters:**
- `schemaStream: InputStream` - the input stream with the schema data
- `inputFormat: InputFormat` - input format
- `config: SchemaValidatorsConfig` - the config

**Returns:**
- `JsonSchema` - the schema

### Schema from SchemaLocation

#### `getSchema(schemaUri: SchemaLocation): JsonSchema`

Creates a JSON schema from a schema location.

**Parameters:**
- `schemaUri: SchemaLocation` - the absolute IRI of the schema which can map to the retrieval IRI

**Returns:**
- `JsonSchema` - the schema

#### `getSchema(schemaUri: SchemaLocation, config: SchemaValidatorsConfig): JsonSchema`

Creates a JSON schema from a schema location with configuration.

**Parameters:**
- `schemaUri: SchemaLocation` - the absolute IRI of the schema which can map to the retrieval IRI
- `config: SchemaValidatorsConfig` - the config

**Returns:**
- `JsonSchema` - the schema

### Schema from JsonValue

#### `getSchema(jsonNode: JsonValue): JsonSchema`

Creates a JSON schema from a JsonValue node.

> ⚠️ **Warning**: Using this method is not recommended as there is potentially no base IRI for resolving references to the absolute IRI. Consider using `getSchema(SchemaLocation, JsonValue)` instead.

**Parameters:**
- `jsonNode: JsonValue` - the JSON node containing the schema

**Returns:**
- `JsonSchema` - the created JsonSchema instance

#### `getSchema(jsonNode: JsonValue, config: SchemaValidatorsConfig): JsonSchema`

Creates a JSON schema from a JsonValue node with configuration.

> ⚠️ **Warning**: Using this is not recommended as there is potentially no base IRI for resolving references to the absolute IRI. Consider using `getSchema(SchemaLocation, JsonValue, SchemaValidatorsConfig)` instead.

**Parameters:**
- `jsonNode: JsonValue` - the node
- `config: SchemaValidatorsConfig` - the config

**Returns:**
- `JsonSchema` - the schema

### Schema from SchemaLocation and JsonValue

#### `getSchema(schemaUri: SchemaLocation, jsonNode: JsonValue): JsonSchema`

Creates a JSON schema from a schema location and JSON node.

**Parameters:**
- `schemaUri: SchemaLocation` - the absolute IRI of the schema which can map to the retrieval IRI
- `jsonNode: JsonValue` - the node

**Returns:**
- `JsonSchema` - the schema

#### `getSchema(schemaUri: SchemaLocation, jsonNode: JsonValue, config: SchemaValidatorsConfig): JsonSchema`

Creates a JSON schema from a schema location and JSON node with configuration.

**Parameters:**
- `schemaUri: SchemaLocation` - the absolute IRI of the schema which can map to the retrieval IRI
- `jsonNode: JsonValue` - the node
- `config: SchemaValidatorsConfig` - the config

**Returns:**
- `JsonSchema` - the schema

### Utility Methods

#### `getSchemaLoader(): SchemaLoader`

Gets the schema loader associated with this factory.

**Returns:**
- `SchemaLoader` - the schema loader





## See Also

- [`JsonSchemaFactoryBuilder`](JsonSchemaFactoryBuilder.md) - builder class for creating factory instances
- [`JsonSchema`](JsonSchema.md) - for validating JSON data against schemas
- [`SchemaLocation`](SchemaLocation.md) - for schema URI handling
- [`VersionFlag`](VersionFlag.md) - for supported JSON Schema versions
