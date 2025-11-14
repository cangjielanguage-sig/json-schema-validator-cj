package jsonschemavalidatorbenchmarks.jobs

import jsonschemavalidator.VersionFlag

public class SchemaValidationDraft4Job <: MetaSchemaValidationJob {
    public init() {
        super(VersionFlag.V4, "../resources/schema-draft4.json")
    }
}
