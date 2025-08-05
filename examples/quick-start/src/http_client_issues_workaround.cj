package json_schema_validator_quick_start

import std.collection.Set
import std.collection.HashMap
import stdx.encoding.json.JsonValue
import jsonschemavalidator.JsonSchema
import jsonschemavalidator.VersionFlag
import jsonschemavalidator.InputFormat
import jsonschemavalidator.SchemaLoaders
import jsonschemavalidator.SchemaMappers
import jsonschemavalidator.SchemaLocation
import jsonschemavalidator.ExecutionContext
import jsonschemavalidator.JsonSchemaFactory
import jsonschemavalidator.ValidationMessage

/*
 * This test demonstrates a workaround for several Cangjie HTTP client critical issues.
 * The trick is to dowload the scheme to disk and access it locally.
 * See the detailed description of the issue for more details:
 *  - https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/48 - stdx.net.http.Client.send method throws TlsException - sslv3 alert handshake failure (1040)
 *  - https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/62 - stdx.net.http.Client.send method throws HttpException: Unknown HTTP/2 setting
 */
private func createGeoJsonSchema(): JsonSchema {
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

    // By default all schemas are preloaded eagerly but ref resolve failures are not thrown.
    // You check if there are issues with ref resolving using initializeValidators()
    schema.initializeValidators()

    return schema
}

protected func validGeoDocument(): Set<ValidationMessage> {
    let schema = createGeoJsonSchema()

    let document = ###"{
        "type": "Feature",
        "geometry": {
            "type": "Polygon",
            "coordinates": [[[30, 10], [40, 40], [20, 40], [10, 20], [30, 10]]]
        },
        "properties": {}
    }"###

    return schema.validate(document, InputFormat.JSON,
        {
            executionContext: ExecutionContext => executionContext
                .getExecutionConfig()
                .setFormatAssertionsEnabled(true)
        })
}

protected func invalidGeoDocument(): Set<ValidationMessage> {
    let schema = createGeoJsonSchema()

    let document = ###"{
        "type": "Feature",
        "properties": { "id": 1 }
    }"###

    return schema.validate(document, InputFormat.JSON,
        {
            executionContext: ExecutionContext => executionContext
                .getExecutionConfig()
                .setFormatAssertionsEnabled(true)
        })
}
