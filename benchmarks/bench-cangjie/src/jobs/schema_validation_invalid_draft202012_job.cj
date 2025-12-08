package jsonschemavalidatorbenchmarks.jobs

import jsonschemavalidator.VersionFlag

public class SchemaValidationInvalidDraft202012Job <: MetaSchemaValidationInvalidJob {
    public init() {
        super(VersionFlag.V202012, "../resources/schema-draft2020-12.json")
    }
}
