# Public API Reference

This document describes the public API of the JSON Schema Validator. It is intended for developers who integrates the validator library in their projects. The document lists the stable classes, interfaces, factories, builders, and enums that are supported across releases.

Anything not referenced here is considered an internal implementation detail and may change without notice. Each entry links to a dedicated page with additional details and usage notes. API stability follows semantic versioning; breaking changes are introduced only in major releases.

## [VersionFlag](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/docs/api-reference/version-flag.md)
Enumeration of JSON Schema versions (Draft 4, Draft 6, Draft 7, Draft 2019-09, Draft 2020-12). Provides methods for version identification and bit flag operations.

## [JsonSchemaFactory](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/docs/api-reference/json-schema-factory.md)
Main entry point for creating JSON schemas. Provides factory methods to create schemas from different sources.

## [JsonSchemaFactoryBuilder](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/docs/api-reference/json-schema-factory-builder.md)
Builder class for configuring and creating JsonSchemaFactory instances with custom settings.

## [JsonSchema](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/docs/api-reference/json-schema.md)
Represents a JSON schema for validation. Contains methods to validate JSON data against the schema and walk through the schema structure.

## [ValidationMessage](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/docs/api-reference/validation-message.md)
Represents validation error messages returned by the validator. Contains detailed information about validation failures including error codes, locations, and serialization support.

## [ValidationMessageBuilder](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/docs/api-reference/validation-message-builder.md)
Builder classes for creating ValidationMessage instances. Provides fluent API for constructing validation error messages with detailed information.

## [InputFormat](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/docs/api-reference/input-format.md)
Enumeration of input data formats (JSON, YAML). Defines supported data formats for validation operations.

## [SchemaLocation](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/docs/api-reference/schema-location.md)
Represents the location/URI of a schema. Contains methods for schema location resolution, navigation, and IRI handling.

## [SchemaLoader](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/docs/api-reference/schema-loader.md)
Interface for loading JSON schemas from various sources (file, URI, in-memory string, etc.). Defines the contract for schema loading implementations.

## [SchemaLoaders](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/docs/api-reference/schema-loaders.md)
Collection for managing schema loaders from different sources (strings, files, URIs). Provides methods for adding, removing, and accessing schema loaders.

## [SchemaLoadersBuilder](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/docs/api-reference/schema-loaders-builder.md)
Builder class for creating SchemaLoaders instances. Provides fluent API for configuring schema loading with map-based and custom loaders.

## [SchemaMapper](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/docs/api-reference/schema-mapper.md)
Interface for mapping a schema URI to another URI. Defines the contract for schema URI remapping implementations.

## [SchemaMappers](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/docs/api-reference/schema-mappers.md)
Collection for managing schema mappers for schema resolution and reference handling. Provides methods for adding, removing, and accessing schema mappers.

## [SchemaMappersBuilder](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/docs/api-reference/schema-mappers-builder.md)
Builder class for creating SchemaMappers instances. Provides fluent API for configuring schema mapping with prefix, map-based, and conditional mapping.

## [SchemaValidatorsConfig](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/docs/api-reference/schema-validators-config.md)
Configuration for schema validators. Provides comprehensive options for validation behavior, format assertions, walk listeners, and various validation strategies.

## [SchemaValidatorsConfigBuilder](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/docs/api-reference/schema-validators-config-builder.md)
Builder class for creating SchemaValidatorsConfig instances. Provides fluent API for configuring validation options, OpenAPI features, and walk listeners.

## [ExecutionContext](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/docs/api-reference/execution-context.md)
Context for validation execution, provides configuration options. Manages validation state, collector context, annotations, and discriminator contexts.

## [OutputFormat](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/docs/api-reference/output-format.md)
Generic interface and implementations for formatting validation results. Includes default, boolean, flag, list, hierarchical, and result output formats.
