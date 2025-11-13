package jsonschemavalidatorbenchmarks.jobs;

import com.networknt.schema.SpecVersion.VersionFlag;

import java.io.IOException;

public class SchemaValidationDraft201909Job extends MetaSchemaValidationJob {

    public SchemaValidationDraft201909Job() throws IOException {
        super(VersionFlag.V201909, "../resources/schema-draft2019-09.json");
    }
}
