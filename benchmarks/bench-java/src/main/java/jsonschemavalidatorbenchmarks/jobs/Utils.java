package jsonschemavalidatorbenchmarks.jobs;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;

import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.charset.StandardCharsets;
import java.io.IOException;
import java.util.HashMap;
import java.util.Map;
import java.util.Set;

public class Utils {

    public static String loadFileToString(String filePath) {
        Path path = Paths.get(filePath);

        // Check if file exists
        if (!Files.exists(path)) {
            throw new RuntimeException("File does not exist: " + filePath);
        }

        // Check if it's a regular file
        if (!Files.isRegularFile(path)) {
            throw new RuntimeException("Path is not a regular file: " + filePath);
        }

        try {
            return Files.readString(path, StandardCharsets.UTF_8);
        } catch (IOException e) {
            throw new RuntimeException("Error reading file " + filePath, e);
        }
    }

    public static Set<Map.Entry<String, JsonNode>> getNodes(String jsonAsText, String containerName, ObjectMapper objectMapper) {
        try {
            JsonNode rootNode = objectMapper.readTree(jsonAsText);
            return rootNode.get(containerName).properties();
        } catch (Throwable t) {
            throw new RuntimeException("Error parsing text:\n" + jsonAsText, t);
        }
    }

}
