package jsonschemavalidator

import std.collection.HashMap
import stdx.encoding.json.JsonString
import stdx.encoding.json.JsonValue

public class JsonSchemaFactory {
    // cjlint-ignore -start !G.FUN.02
    public static func normalizeMetaSchemaUri(schemaTagValue: String): String {
        // cjlint-ignore -end !G.FUN.02
        return "STUB normalizeMetaSchemaUri"
    }

    // cjlint-ignore -start !G.FUN.02
    public func getSchema(schemaLocation: SchemaLocation, config: SchemaValidatorsConfig): JsonSchema {
        // cjlint-ignore -end !G.FUN.02
        let validationContext = ValidationContext(
            JsonMetaSchemaBuilder("IRI").build(),
            this,
            config
        )
        return JsonSchema(
            validationContext,
            schemaLocation,
            JsonNodePath.root(PathType.JSON_POINTER),
            JsonString(String.empty),
            JsonSchema(
                validationContext,
                SchemaLocation.of(String.empty, String.empty),
                JsonNodePath.root(PathType.JSON_POINTER),
                JsonString(String.empty),
                Option.None,
                false
            ),
            false
        )
    }

    public func create(validationContext: ValidationContext, schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath, schemaNode: JsonValue, parentSchema: ?JsonSchema): JsonSchema {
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
