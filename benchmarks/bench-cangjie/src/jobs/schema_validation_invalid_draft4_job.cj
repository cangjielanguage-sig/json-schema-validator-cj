package jsonschemavalidatorbenchmarks.jobs

import jsonschemavalidator.VersionFlag

public class SchemaValidationInvalidDraft4Job <: MetaSchemaValidationInvalidJob {
    public init() {
        super(VersionFlag.V4, "../resources/schema-draft4.json")
    }
}
