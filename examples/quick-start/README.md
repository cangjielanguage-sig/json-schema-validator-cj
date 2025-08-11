# JSON Schema Validator Quick Start

This directory contains several examples that demonstrate how to use the JSON Schema Validator library in the Cangjie programming language. These quick-start examples are more advanced than the Hello World example. Newcomers should start with the Hello World example first.

# Cangjie Examples

To validate data, you first need to load a `JsonSchema`. For performance, it is recommended to cache the `JsonSchema` instance.

This directory shows several ways to load a schema:

- `SchemaLocation` whose value equals the schema's `$id`, with the schema content supplied via a `SchemaLoader`  
  - `src/schema_from_schema_location_content.cj`

- `String` containing the schema JSON  
  - `src/schema_from_string.cj`

- `JsonValue` containing the schema JSON  
  - `src/schema_from_json_node.cj`

The preferred approach is to use a `SchemaLocation` and configure the appropriate `SchemaMapper` and `SchemaLoader` on the `JsonSchemaFactory`. The `SchemaMapper` is used to map the `$id` to a retrieval IRI, and the `SchemaLoader` is used to load the schema content.

Loading a schema from a `String` or `JsonValue` is not recommended because relative `$ref`s will not be resolved correctly without a base IRI.

# Known Issues

The Cangjie HTTP client has several critical issues. See the issue tracker for details:
- [Cangjie: HTTP Client throws TlsException - sslv3 alert handshake failure](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/48)
- [Cangjie: HTTP Client throws HttpException: Unknown HTTP/2 setting](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/62)

Workaround: download the schema to disk and inject it into the schema loader.

- `src/http_client_issues_workaround.cj`

```Cangjie
// The file "resources/geojson.org/schema/Feature.json"
// is downloaded from https://geojson.org/schema/Feature.json
let schemaUrl = "https://geojson.org/schema/Feature.json"
let schemaAsString = readAllTextFromFile("resources/geojson.org/schema/Feature.json")

let factory = JsonSchemaFactory
    .builder(JsonSchemaFactory.getInstance(VersionFlag.V202012))
    .schemaLoaders(SchemaLoaders.builder().schemas(HashMap<String, String>([(schemaUrl, schemaAsString)])))
    .build()

// This should be cached for performance.
let schema = factory.getSchema(SchemaLocation.of(schemaUrl))
```
