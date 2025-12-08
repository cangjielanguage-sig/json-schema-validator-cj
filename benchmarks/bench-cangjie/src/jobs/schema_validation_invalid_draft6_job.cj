package jsonschemavalidatorbenchmarks.jobs

import jsonschemavalidator.VersionFlag

public class SchemaValidationInvalidDraft6Job <: MetaSchemaValidationInvalidJob {
    public init() {
        super(VersionFlag.V6, "../resources/schema-draft6.json")
    }
}
