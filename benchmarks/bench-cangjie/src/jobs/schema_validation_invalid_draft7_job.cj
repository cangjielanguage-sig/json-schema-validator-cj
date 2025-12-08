package jsonschemavalidatorbenchmarks.jobs

import jsonschemavalidator.VersionFlag

public class SchemaValidationInvalidDraft7Job <: MetaSchemaValidationInvalidJob {
    public init() {
        super(VersionFlag.V7, "../resources/schema-draft7.json")
    }
}
