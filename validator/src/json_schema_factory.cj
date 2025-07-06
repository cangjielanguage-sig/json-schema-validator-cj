package jsonschemavalidator

import std.collection.HashMap
import stdx.encoding.json.JsonString
import stdx.encoding.json.JsonValue

public class Builder {
}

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

    /**
     * Creates a factory with a default schema dialect. The schema dialect will only
     * be used if the input does not specify a $schema.
     * 
     * @param versionFlag the default dialect
     * @return the factory
     */
    public static func getInstance(versionFlag: VersionFlag): JsonSchemaFactory {
        return getInstance(versionFlag, Option<Consumer<Builder>>.None)
    }

    /**
     * Creates a factory with a default schema dialect. The schema dialect will only
     * be used if the input does not specify a $schema.
     * 
     * @param versionFlag the default dialect
     * @param customizer to customize the factory
     * @return the factory
     */
    public static func getInstance(versionFlag: VersionFlag /* cjlint-ignore !G.FUN.02 */, customizer: ?Consumer<Builder> /* cjlint-ignore !G.FUN.02 */): JsonSchemaFactory {
        throw Exception("TODO: getInstance is not implemented yet") // cjlint-ignore !G.ERR.01
    }
}
