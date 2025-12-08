package jsonschemavalidatorbenchmarks.jobs

import jsonschemavalidator.VersionFlag

public class SchemaValidationInvalidDraft201909Job <: MetaSchemaValidationInvalidJob {
    public init() {
        super(VersionFlag.V201909, "../resources/schema-draft2019-09.json")
    }
}
