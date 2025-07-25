package jsonschemavalidatorbenchmarks.jobs;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;

import java.util.Map;
import java.util.Set;

import static jsonschemavalidatorbenchmarks.jobs.Utils.getNodes;
import static jsonschemavalidatorbenchmarks.jobs.Utils.loadFileToString;

public class ParseJsonFromFileJob implements BenchmarkJob {

    private ObjectMapper objectMapper;

    public ParseJsonFromFileJob() {
        objectMapper = new ObjectMapper();
    }

    public void runIteration() {
        String jsonAsText = loadFileToString("./src/main/resources/perftest.json");
        Set<Map.Entry<String, JsonNode>> nodes = getNodes(jsonAsText, "schemas", objectMapper);
        int nodesCount = nodes.size();
    }
}
