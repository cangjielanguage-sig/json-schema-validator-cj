package jsonschemavalidatorbenchmarks.jobs;

import com.networknt.schema.SpecVersion.VersionFlag;

import java.io.IOException;

public class SchemaValidationDraft202012Job extends MetaSchemaValidationJob {

    public SchemaValidationDraft202012Job() throws IOException {
        super(VersionFlag.V202012, "../resources/schema-draft2020-12.json");
    }
}
