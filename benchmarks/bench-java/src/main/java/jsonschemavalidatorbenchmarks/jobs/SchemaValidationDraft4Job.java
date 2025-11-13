package jsonschemavalidatorbenchmarks.jobs;

import com.networknt.schema.SpecVersion.VersionFlag;

import java.io.IOException;

public class SchemaValidationDraft4Job extends MetaSchemaValidationJob {

    public SchemaValidationDraft4Job() throws IOException {
        super(VersionFlag.V4, "../resources/schema-draft4.json");
    }
}
