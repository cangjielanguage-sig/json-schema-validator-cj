package jsonschemavalidatorbenchmarks.jobs;


public class StringEqualsJob implements BenchmarkJob {

    private final String[] testArray = new String[100];
    private int comparisonCount;

    public StringEqualsJob() {
        // Create 50 unique strings with length between 32 and 64 bytes
        String[] uniqueStrings = new String[50];
        String base = "abcdefghijklmnopqrstuvwxyz0123456789";
        
        for (int i = 0; i < 50; i++) {
            // Generate string length between 32 and 64 bytes
            int length = 32 + (i % 33); // Lengths from 32 to 64
            StringBuilder sb = new StringBuilder();
            // Repeat base pattern to reach desired length
            while (sb.length() < length) {
                int remaining = length - sb.length();
                if (remaining >= base.length()) {
                    sb.append(base);
                } else {
                    sb.append(base.substring(0, remaining));
                }
            }
            // Make each string unique by adding index suffix
            String uniqueStr = sb.toString();
            if (i > 0) {
                // Make unique by modifying last few characters
                uniqueStr = uniqueStr.substring(0, length - 2) + String.format("%02d", i);
            }
            uniqueStrings[i] = uniqueStr;
        }

        // Fill array with 100 elements: 50 unique strings, each appearing twice (50% duplicates)
        for (int i = 0; i < 50; i++) {
            testArray[i] = uniqueStrings[i];
            testArray[i + 50] = uniqueStrings[i]; // Duplicate
        }
    }

    @Override
    public void runIteration() {
        // Compare each string with each other (all pairs comparison)
        comparisonCount = 0;
        for (int i = 0; i < 100; i++) {
            for (int j = i + 1; j < 100; j++) {
                boolean result = testArray[i].equals(testArray[j]);
                // Consume result to prevent optimization
                if (result && i == j) {
                    throw new IllegalStateException("Unexpected equality result!");
                }
                comparisonCount++;
            }
        }
    }

    public int getComparisonCount() {
        return comparisonCount;
    }
}

