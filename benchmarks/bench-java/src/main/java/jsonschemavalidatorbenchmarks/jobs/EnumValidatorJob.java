package jsonschemavalidatorbenchmarks.jobs;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ArrayNode;
import com.fasterxml.jackson.databind.node.ObjectNode;
import com.networknt.schema.JsonSchema;
import com.networknt.schema.JsonSchemaFactory;
import com.networknt.schema.SpecVersion.VersionFlag;
import com.networknt.schema.ValidationMessage;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.Set;


public class EnumValidatorJob implements BenchmarkJob {

    private static final ObjectMapper MAPPER = new ObjectMapper();

    private static final String[] ENUM_VALUES = new String[]{
            "null",
            "true",
            "false",
            "0",
            "1",
            "-7",
            "3.14159",
            "\"alpha\"",
            "\"beta\"",
            "\"delta-value\"",
            "{\"code\":1,\"name\":\"alpha\",\"enabled\":true,\"values\":[1,2,3]}",
            "{\"code\":2,\"name\":\"beta\",\"enabled\":false,\"values\":[4,5,6]}",
            "{\"code\":3,\"name\":\"gamma\",\"enabled\":true,\"values\":[7]}",
            "{\"nested\":{\"items\":[{\"flag\":true},{\"flag\":false}],\"scale\":1.5},\"tags\":[\"core\",\"extended\"]}",
            "[1,2,3,4]",
            "[\"alpha\",\"beta\",\"gamma\"]",
            "[{\"id\":1},{\"id\":2},{\"id\":3}]",
            "{\"matrix\":[[1,0],[0,1]]}",
            "{\"payload\":{\"name\":\"alpha\",\"meta\":{\"revision\":42}}}",
            "{\"payload\":{\"name\":\"beta\",\"meta\":{\"revision\":99}}}"
    };

    private static final String[] INVALID_VALUES = new String[]{
            "2",
            "\"gamma\"",
            "[1,2,3,4,5]",
            "{\"code\":1,\"name\":\"alpha\",\"enabled\":true,\"values\":[1,2,4]}",
            "{\"nested\":{\"items\":[{\"flag\":false},{\"flag\":true}],\"scale\":1.5},\"tags\":[\"core\",\"extended\"]}",
            "{\"payload\":{\"name\":\"alpha\",\"meta\":{\"revision\":43}}}",
            "[{\"id\":1},{\"id\":2}]"
    };

    private final JsonSchema schema;
    private final List<JsonNode> validNodes;
    private final List<JsonNode> invalidNodes;
    private int validationCount;

    public EnumValidatorJob() {
        try {
            this.validNodes = parseNodes(ENUM_VALUES);
            this.invalidNodes = parseNodes(INVALID_VALUES);
            this.schema = JsonSchemaFactory.getInstance(VersionFlag.V202012)
                    .getSchema(buildSchemaJson(validNodes));
        } catch (IOException e) {
            throw new RuntimeException("Failed to initialize EnumValidatorJob", e);
        }
    }

    private static List<JsonNode> parseNodes(String[] rawValues) throws IOException {
        List<JsonNode> nodes = new ArrayList<>(rawValues.length);
        for (String value : rawValues) {
            nodes.add(MAPPER.readTree(value));
        }
        return nodes;
    }

    private static String buildSchemaJson(List<JsonNode> enumNodes) throws JsonProcessingException {
        ObjectNode schemaNode = MAPPER.createObjectNode();
        ArrayNode enumArray = MAPPER.createArrayNode();
        for (JsonNode node : enumNodes) {
            enumArray.add(node.deepCopy());
        }
        schemaNode.set("enum", enumArray);
        return MAPPER.writeValueAsString(schemaNode);
    }

    private static void ensureValid(Set<ValidationMessage> messages, JsonNode node, boolean expectedValid) {
        if (expectedValid && !messages.isEmpty()) {
            throw new IllegalStateException("Expected enum benchmark input to be accepted: " + node.toString());
        }
        if (!expectedValid && messages.isEmpty()) {
            throw new IllegalStateException("Expected enum benchmark input to be rejected: " + node.toString());
        }
    }

    @Override
    public void runIteration() {
        validationCount = 0;
        for (JsonNode node : validNodes) {
            ensureValid(schema.validate(node), node, true);
            validationCount++;
        }
        for (JsonNode node : invalidNodes) {
            ensureValid(schema.validate(node), node, false);
            validationCount++;
        }
    }

    public int getValidationCount() {
        return validationCount;
    }
}
