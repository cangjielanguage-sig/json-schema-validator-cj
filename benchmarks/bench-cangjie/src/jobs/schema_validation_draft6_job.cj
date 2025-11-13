package jsonschemavalidatorbenchmarks.jobs

import jsonschemavalidator.VersionFlag

public class SchemaValidationDraft6Job <: MetaSchemaValidationJob {
    public init() {
        super(VersionFlag.V6, "../resources/schema-draft6.json")
    }
}
