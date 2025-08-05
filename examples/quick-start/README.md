# Quick Start

This directory contains examples demonstrating how to use the JSON Schema Validator library in Cangjie programming language.

To use the validator, the `JsonSchema` first needs to be loaded. For performance it is recommended that the `JsonSchema` is cached.

# Cangjie Examples

The following examples demonstrate loading the `JsonSchema` in the following manner.

- `SchemaLocation` with the value of the `$id` of the schema where the content of the schema is supplied using the `SchemaLoader`
    - `src/schema_from_schema_location_content.cj`

- `String` with the content of the schema
    - `src/schema_from_string.cj`

- `JsonNode` with the content of the schema
    - `src/schema_from_json_node.cj`

The preferred method of loading a schema is by using a `SchemaLocation` and by configuring the appropriate `SchemaMapper` and `SchemaLoader` on the `JsonSchemaFactory`. The `SchemaMapper` is use to map the `$id` to the retrieval IRI. The `SchemaLoader` is used to actually load the content of the schema.

Loading a schema from a `String` or `JsonNode` is not recommended as a relative `$ref` will not be properly resolved as there is no base IRI.

# Known Issues

Cangjie HTTP client has several critical issues.
See the detailed description of the issue for more details.
- [stdx.net.http.Client.send method throws TlsException - sslv3 alert handshake failure (1040)](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/48)
- [stdx.net.http.Client.send method throws HttpException: Unknown HTTP/2 setting](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/62)

There is a workaround to download schema and inject it to the schema loader.

- `src/http_client_issues_workaround.cj`

    ```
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
