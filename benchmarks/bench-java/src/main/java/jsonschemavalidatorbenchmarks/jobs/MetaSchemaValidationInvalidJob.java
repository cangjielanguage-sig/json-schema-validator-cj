package jsonschemavalidatorbenchmarks.jobs;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.networknt.schema.JsonSchema;
import com.networknt.schema.JsonSchemaFactory;
import com.networknt.schema.SpecVersion.VersionFlag;
import com.networknt.schema.ValidationMessage;

import java.io.IOException;
import java.util.Map;
import java.util.Set;


import static jsonschemavalidatorbenchmarks.jobs.Utils.loadFileToString;


public abstract class MetaSchemaValidationInvalidJob implements BenchmarkJob {

    private final JsonSchemaFactory factory;
    private final JsonSchema schema;
    private final Map<String, JsonNode> googleSchemas;
    private final VersionFlag version;
    private int validationCount;

    public MetaSchemaValidationInvalidJob(VersionFlag version, String schemaPath) throws IOException {
        this.version = version;
        this.factory = JsonSchemaFactory.getInstance(version);
        this.schema = factory.getSchema(loadFileToString(schemaPath));

        ObjectMapper mapper = new ObjectMapper();
        final JsonNode googleAPI = mapper.readTree(loadFileToString("../resources/perftest-invalid.json"));
        this.googleSchemas = mapper.convertValue(googleAPI.get("schemas"), new TypeReference<Map<String, JsonNode>>() {
        });
    }

    @Override
    public void runIteration() {
        doValidate(googleSchemas);
    }

    private void doValidate(final Map<String, JsonNode> schemas) {
        String name;
        JsonNode value;
        Set<ValidationMessage> errors;
        validationCount = 0;
        for (final Map.Entry<String, JsonNode> entry : schemas.entrySet()) {
            name = entry.getKey();
            value = entry.getValue();
            errors = schema.validate(value);
            validationCount++;
            // Note: For invalid schemas, we expect validation errors, so we don't throw
            // This benchmark measures the time to detect invalid schemas
            if (errors.size() == 0) {
                String errMsg = "ERROR: Expected validation errors for invalid schema " + name + " in version " + version;
                System.err.println(errMsg);
                throw new IllegalStateException(errMsg);
            }
        }
    }

    public int getValidationCount() {
        return validationCount;
    }
}

