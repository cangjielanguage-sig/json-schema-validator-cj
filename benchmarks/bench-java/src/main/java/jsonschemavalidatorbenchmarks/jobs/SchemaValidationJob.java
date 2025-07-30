package jsonschemavalidatorbenchmarks.jobs;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.networknt.schema.JsonSchema;
import com.networknt.schema.JsonSchemaFactory;
import com.networknt.schema.SpecVersion.VersionFlag;
import com.networknt.schema.ValidationMessage;
import jsonschemavalidatorbenchmarks.jobs.BenchmarkJob;

import java.io.IOException;
import java.util.Map;
import java.util.Set;


public class SchemaValidationJob implements BenchmarkJob {

    private final JsonSchemaFactory factory = JsonSchemaFactory.getInstance(VersionFlag.V4);
    private final JsonSchema SCHEMA;
    private final Map<String, JsonNode> googleSchemas;

    public SchemaValidationJob() throws IOException {
        SCHEMA = factory.getSchema(SchemaValidationJob.class.getResourceAsStream("/schema-draft4.json"));
        ObjectMapper mapper = new ObjectMapper();
        final JsonNode googleAPI = mapper.readTree(SchemaValidationJob.class.getResourceAsStream("/perftest.json"));
        googleSchemas = mapper.convertValue(googleAPI.get("schemas"), new TypeReference<Map<String, JsonNode>>() { });
    }

    @Override
    public void runIteration() {
        doValidate(googleSchemas);
    }

    private void doValidate(final Map<String, JsonNode> schemas) {
        String name;
        JsonNode value;
        Set<ValidationMessage> errors;
        for (final Map.Entry<String, JsonNode> entry: schemas.entrySet()) {
            name = entry.getKey();
            value = entry.getValue();
            errors = SCHEMA.validate(value);
            if (errors.size() > 0) {
                String errMsg = "ERROR: schema " + name + " did not validate";
                System.err.println(errMsg);
                System.err.println(errors);
                throw new IllegalStateException(errMsg);
            }
        }
    }
}
