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
    private int nodesCount;

    public ParseJsonFromStringJob() {
        objectMapper = new ObjectMapper();
        jsonAsText = loadFileToString("../resources/perftest.json");
    }

    @Override
    public void runIteration() {
        Set<Map.Entry<String, JsonNode>> nodes = getNodes(jsonAsText, "schemas", objectMapper);
        // store to a field to prevent DCE elimination
        this.nodesCount = nodes.size();
    }

    public int getLastCount() {
        return nodesCount;
    }
}
