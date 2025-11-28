package jsonschemavalidatorbenchmarks.jobs;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.Random;


public class AccessMapByIntKeyJob implements BenchmarkJob {

    private final HashMap<Long, String> testMap = new HashMap<>();
    private final ArrayList<Long> keys = new ArrayList<>();
    private int totalLength;

    public AccessMapByIntKeyJob() {
        // Fill the map with test data using random Long keys with large spread
        int itemCount = 512;
        Random rng = new Random(42L); // Fixed seed for reproducible results

        int counter = 0;
        while (counter < itemCount) {
            // Generate random key with large spread (using full Long range)
            long key = rng.nextLong();

            // Skip if key already exists (handle collisions)
            if (testMap.containsKey(key)) {
                continue;
            }

            String value = "value_" + counter;
            testMap.put(key, value);
            keys.add(key);
            counter++;
        }
    }

    @Override
    public void runIteration() {
        // Access all keys in the map to measure performance
        totalLength = 0;
        for (Long key : keys) {
            String value = testMap.get(key);
            if (value == null) {
                throw new IllegalStateException("Key " + key + " not found in map!");
            }
            totalLength += value.length();
        }
    }

    public int getTotalLength() {
        return totalLength;
    }
}
