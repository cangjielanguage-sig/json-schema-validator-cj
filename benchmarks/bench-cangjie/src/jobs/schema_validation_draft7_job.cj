package jsonschemavalidatorbenchmarks.jobs

import jsonschemavalidator.VersionFlag

public class SchemaValidationDraft7Job <: MetaSchemaValidationJob {
    public init() {
        super(VersionFlag.V7, "../resources/schema-draft7.json")
    }
}
