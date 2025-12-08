package jsonschemavalidatorbenchmarks.jobs;

import com.networknt.schema.SpecVersion.VersionFlag;

import java.io.IOException;

public class SchemaValidationInvalidDraft202012Job extends MetaSchemaValidationInvalidJob {
    public SchemaValidationInvalidDraft202012Job() throws IOException {
        super(VersionFlag.V202012, "../resources/schema-draft2020-12.json");
    }
}

