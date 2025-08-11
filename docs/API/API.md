# JSON Schema Validator Public API

## [VersionFlag](VersionFlag.md)
Enumeration of JSON Schema versions (Draft 4, Draft 6, Draft 7, Draft 2019-09, Draft 2020-12). Provides methods for version identification and bit flag operations.

## [JsonSchemaFactory](JsonSchemaFactory.md)
Main entry point for creating JSON schemas. Provides factory methods to create schemas from different sources.

## [JsonSchemaFactoryBuilder](JsonSchemaFactoryBuilder.md)
Builder class for configuring and creating JsonSchemaFactory instances with custom settings.

## [JsonSchema](JsonSchema.md)
Represents a JSON schema for validation. Contains methods to validate JSON data against the schema and walk through the schema structure.

## [ValidationMessage](ValidationMessage.md)
Represents validation error messages returned by the validator. Contains detailed information about validation failures including error codes, locations, and serialization support.

## [ValidationMessageBuilder](ValidationMessageBuilder.md)
Builder classes for creating ValidationMessage instances. Provides fluent API for constructing validation error messages with detailed information.

## [InputFormat](InputFormat.md)
Enumeration of input data formats (JSON, YAML). Defines supported data formats for validation operations.

## [SchemaLocation](SchemaLocation.md)
Represents the location/URI of a schema. Contains methods for schema location resolution, navigation, and IRI handling.

## [SchemaLoader](SchemaLoader.md)
Interface for loading JSON schemas from various sources (classpath, file, URL, etc.). Defines the contract for schema loading implementations.

## [SchemaLoaders](SchemaLoaders.md)
Collection for managing schema loaders from different sources (strings, files, URIs). Provides methods for adding, removing, and accessing schema loaders.

## [SchemaLoadersBuilder](SchemaLoadersBuilder.md)
Builder class for creating SchemaLoaders instances. Provides fluent API for configuring schema loading with map-based and custom loaders.

## [SchemaMapper](SchemaMapper.md)
Interface for mapping a schema URI to another URI. Defines the contract for schema URI remapping implementations.

## [SchemaMappers](SchemaMappers.md)
Collection for managing schema mappers for schema resolution and reference handling. Provides methods for adding, removing, and accessing schema mappers.

## [SchemaMappersBuilder](SchemaMappersBuilder.md)
Builder class for creating SchemaMappers instances. Provides fluent API for configuring schema mapping with prefix, map-based, and conditional mapping.

## [SchemaValidatorsConfig](SchemaValidatorsConfig.md)
Configuration for schema validators. Provides comprehensive options for validation behavior, format assertions, walk listeners, and various validation strategies.

## [SchemaValidatorsConfigBuilder](SchemaValidatorsConfigBuilder.md)
Builder class for creating SchemaValidatorsConfig instances. Provides fluent API for configuring validation options, OpenAPI features, and walk listeners.

## [ExecutionContext](ExecutionContext.md)
Context for validation execution, provides configuration options. Manages validation state, collector context, annotations, and discriminator contexts.

## [OutputFormat](OutputFormat.md)
Generic interface and implementations for formatting validation results. Includes default, boolean, flag, list, hierarchical, and result output formats.
