package jsonschemavalidatorbenchmarks.jobs;

import com.networknt.schema.SpecVersion.VersionFlag;

import java.io.IOException;

public class SchemaValidationInvalidDraft4Job extends MetaSchemaValidationInvalidJob {
    public SchemaValidationInvalidDraft4Job() throws IOException {
        super(VersionFlag.V4, "../resources/schema-draft4.json");
    }
}

