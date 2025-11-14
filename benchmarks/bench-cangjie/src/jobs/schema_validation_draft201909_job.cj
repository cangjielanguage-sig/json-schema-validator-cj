package jsonschemavalidatorbenchmarks.jobs

import jsonschemavalidator.VersionFlag

public class SchemaValidationDraft201909Job <: MetaSchemaValidationJob {
    public init() {
        super(VersionFlag.V201909, "../resources/schema-draft2019-09.json")
    }
}
