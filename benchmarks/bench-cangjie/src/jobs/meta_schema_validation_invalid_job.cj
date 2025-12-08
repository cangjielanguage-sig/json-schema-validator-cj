package jsonschemavalidatorbenchmarks.jobs

import std.collection.HashMap
import stdx.encoding.json.JsonValue
import jsonschemavalidator.JsonSchemaFactory
import jsonschemavalidator.JsonSchema
import jsonschemavalidator.SchemaLoaders
import jsonschemavalidator.VersionFlag
import jsonschemavalidator.utils.FileUtil

public abstract class MetaSchemaValidationInvalidJob <: BenchmarkJob {
    private let schema: JsonSchema
    private let nodes: HashMap<String, JsonValue>
    private let version: VersionFlag

    public init(version: VersionFlag, schemaPath: String) {
        this.version = version
        let schemaFactory = createFactory(version)
        let schemaText = FileUtil.readAllText(schemaPath).getOrThrow()
        schema = schemaFactory.getSchema(schemaText)

        let jsonAsText = FileUtil.readAllText("../resources/perftest-invalid.json").getOrThrow()
        nodes = getNodes(jsonAsText, "schemas")
    }

    public override func runIteration(): Unit {
        for ((_, nodeValue) in nodes) {
            let messages = schema.validate(nodeValue)
            // Note: For invalid schemas, we expect validation errors, so we don't throw
            // This benchmark measures the time to detect invalid schemas
            if (messages.size == 0) {
                println("!!!!!!! ${nodeValue.toString()}")
                throw Exception("ERROR: Expected validation errors for invalid schema in version ${version.toString()}")
            }
        }
    }

    private static func createFactory(version: VersionFlag): JsonSchemaFactory {
        let metaMapping = buildMetaMapping(version)
        if (metaMapping.size > 0) {
            return JsonSchemaFactory.getInstance(version, {
                builder => builder.schemaLoaders(SchemaLoaders.builder().schemas(metaMapping))
            })
        }
        return JsonSchemaFactory.getInstance(version)
    }

    private static func buildMetaMapping(version: VersionFlag): HashMap<String, String> {
        let mapping = HashMap<String, String>()
        match (version) {
            case VersionFlag.V201909 =>
                addMeta(mapping, "https://json-schema.org/draft/2019-09/schema", "../resources/schema-draft2019-09.json")
                addMeta(mapping, "https://json-schema.org/draft/2019-09/meta/core",
                    "../resources/json-schema/draft2019-09/meta/core.json")
                addMeta(mapping, "https://json-schema.org/draft/2019-09/meta/applicator",
                    "../resources/json-schema/draft2019-09/meta/applicator.json")
                addMeta(mapping, "https://json-schema.org/draft/2019-09/meta/validation",
                    "../resources/json-schema/draft2019-09/meta/validation.json")
                addMeta(mapping, "https://json-schema.org/draft/2019-09/meta/meta-data",
                    "../resources/json-schema/draft2019-09/meta/meta-data.json")
                addMeta(mapping, "https://json-schema.org/draft/2019-09/meta/format",
                    "../resources/json-schema/draft2019-09/meta/format.json")
                addMeta(mapping, "https://json-schema.org/draft/2019-09/meta/content",
                    "../resources/json-schema/draft2019-09/meta/content.json")
            case VersionFlag.V202012 =>
                addMeta(mapping, "https://json-schema.org/draft/2020-12/schema", "../resources/schema-draft2020-12.json")
                addMeta(mapping, "https://json-schema.org/draft/2020-12/meta/core",
                    "../resources/json-schema/draft2020-12/meta/core.json")
                addMeta(mapping, "https://json-schema.org/draft/2020-12/meta/applicator",
                    "../resources/json-schema/draft2020-12/meta/applicator.json")
                addMeta(mapping, "https://json-schema.org/draft/2020-12/meta/unevaluated",
                    "../resources/json-schema/draft2020-12/meta/unevaluated.json")
                addMeta(mapping, "https://json-schema.org/draft/2020-12/meta/validation",
                    "../resources/json-schema/draft2020-12/meta/validation.json")
                addMeta(mapping, "https://json-schema.org/draft/2020-12/meta/meta-data",
                    "../resources/json-schema/draft2020-12/meta/meta-data.json")
                addMeta(mapping, "https://json-schema.org/draft/2020-12/meta/format-annotation",
                    "../resources/json-schema/draft2020-12/meta/format-annotation.json")
                addMeta(mapping, "https://json-schema.org/draft/2020-12/meta/format-assertion",
                    "../resources/json-schema/draft2020-12/meta/format-assertion.json")
                addMeta(mapping, "https://json-schema.org/draft/2020-12/meta/content",
                    "../resources/json-schema/draft2020-12/meta/content.json")
            case _ => mapping
        }
        return mapping
    }

    private static func addMeta(mapping: HashMap<String, String>, iri: String, path: String): Unit {
        mapping.add(iri, FileUtil.readAllText(path).getOrThrow())
    }
}
