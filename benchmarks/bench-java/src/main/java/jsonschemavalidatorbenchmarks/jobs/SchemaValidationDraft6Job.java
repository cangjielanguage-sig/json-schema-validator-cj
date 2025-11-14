package jsonschemavalidatorbenchmarks.jobs;

import com.networknt.schema.SpecVersion.VersionFlag;

import java.io.IOException;

public class SchemaValidationDraft6Job extends MetaSchemaValidationJob {

    public SchemaValidationDraft6Job() throws IOException {
        super(VersionFlag.V6, "../resources/schema-draft6.json");
    }
}
