package jsonschemavalidatorbenchmarks.jobs;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;

import java.util.Map;
import java.util.Set;

import static jsonschemavalidatorbenchmarks.jobs.Utils.getNodes;
import static jsonschemavalidatorbenchmarks.jobs.Utils.loadFileToString;

public class ParseJsonFromFileJob implements BenchmarkJob {

    private ObjectMapper objectMapper;
    private int nodesCount;

    public ParseJsonFromFileJob() {
        objectMapper = new ObjectMapper();
    }

    @Override
    public void runIteration() {
        String jsonAsText = loadFileToString("../resources/perftest.json");
        Set<Map.Entry<String, JsonNode>> nodes = getNodes(jsonAsText, "schemas", objectMapper);
        this.nodesCount = nodes.size();
    }

    public int getLastCount() {
        return nodesCount;
    }
}
