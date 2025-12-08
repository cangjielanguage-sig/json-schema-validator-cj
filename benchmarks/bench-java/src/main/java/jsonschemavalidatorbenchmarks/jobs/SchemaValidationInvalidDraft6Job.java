package jsonschemavalidatorbenchmarks.jobs;

import com.networknt.schema.SpecVersion.VersionFlag;

import java.io.IOException;

public class SchemaValidationInvalidDraft6Job extends MetaSchemaValidationInvalidJob {
    public SchemaValidationInvalidDraft6Job() throws IOException {
        super(VersionFlag.V6, "../resources/schema-draft6.json");
    }
}

