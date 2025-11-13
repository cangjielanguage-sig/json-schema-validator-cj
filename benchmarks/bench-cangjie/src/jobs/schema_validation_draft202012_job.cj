package jsonschemavalidatorbenchmarks.jobs

import jsonschemavalidator.VersionFlag

public class SchemaValidationDraft202012Job <: MetaSchemaValidationJob {
    public init() {
        super(VersionFlag.V202012, "../resources/schema-draft2020-12.json")
    }
}
