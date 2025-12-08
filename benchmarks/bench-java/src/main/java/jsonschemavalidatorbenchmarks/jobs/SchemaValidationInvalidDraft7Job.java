package jsonschemavalidatorbenchmarks.jobs;

import com.networknt.schema.SpecVersion.VersionFlag;

import java.io.IOException;

public class SchemaValidationInvalidDraft7Job extends MetaSchemaValidationInvalidJob {
    public SchemaValidationInvalidDraft7Job() throws IOException {
        super(VersionFlag.V7, "../resources/schema-draft7.json");
    }
}

