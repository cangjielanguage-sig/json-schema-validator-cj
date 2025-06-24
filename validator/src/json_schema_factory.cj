package jsonschemavalidator

import std.collection.HashMap

public class JsonSchemaFactory {
    // cjlint-ignore -start !G.FUN.02
    public static func normalizeMetaSchemaUri(schemaTagValue: String): String {
        // cjlint-ignore -end !G.FUN.02
        return "STUB normalizeMetaSchemaUri"
    }

    // cjlint-ignore -start !G.FUN.02
    public func getSchema(schemaData: String, config: SchemaValidatorsConfig): JsonSchema {
        // cjlint-ignore -end !G.FUN.02
        let validationContext = ValidationContext(
            JsonMetaSchemaBuilder("IRI").build(),
            this,
            config
        )
        return JsonSchema(
            validationContext,
            SchemaLocation.of("", ""),
            JsonNodePath.root(PathType.JSON_POINTER),
            JsonNode(),
            JsonSchema(
                validationContext,
                SchemaLocation.of("", ""),
                JsonNodePath.root(PathType.JSON_POINTER),
                JsonNode(),
                Option.None,
                false
            ),
            false
        )
    }

    public func create(validationContext: ValidationContext, schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath, schemaNode: JsonNode, parentSchema: JsonSchema): JsonSchema {
        return JsonSchema(
            validationContext,
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            false
        )
    }
}
