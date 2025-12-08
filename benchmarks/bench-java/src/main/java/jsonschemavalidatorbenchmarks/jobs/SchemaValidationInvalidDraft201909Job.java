package jsonschemavalidatorbenchmarks.jobs;

import com.networknt.schema.SpecVersion.VersionFlag;

import java.io.IOException;

public class SchemaValidationInvalidDraft201909Job extends MetaSchemaValidationInvalidJob {
    public SchemaValidationInvalidDraft201909Job() throws IOException {
        super(VersionFlag.V201909, "../resources/schema-draft2019-09.json");
    }
}

