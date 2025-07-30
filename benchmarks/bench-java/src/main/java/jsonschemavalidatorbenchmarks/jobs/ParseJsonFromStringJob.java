package jsonschemavalidatorbenchmarks.jobs;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;

import java.util.Map;
import java.util.Set;

import static jsonschemavalidatorbenchmarks.jobs.Utils.getNodes;
import static jsonschemavalidatorbenchmarks.jobs.Utils.loadFileToString;

public class ParseJsonFromStringJob implements BenchmarkJob {

    private String jsonAsText;
    private ObjectMapper objectMapper;

    public ParseJsonFromStringJob() {
        objectMapper = new ObjectMapper();
        jsonAsText = loadFileToString("./src/main/resources/perftest.json");
    }

    public void runIteration() {
        Set<Map.Entry<String, JsonNode>> nodes = getNodes(jsonAsText, "schemas", objectMapper);
        int nodesCount = nodes.size();
    }
}
