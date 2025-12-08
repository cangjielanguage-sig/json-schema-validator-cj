package jsonschemavalidatorbenchmarks.jobs;


public class StringEqualsManyDuplicatesJob implements BenchmarkJob {

    private final String[] testArray = new String[100];
    private int comparisonCount;

    public StringEqualsManyDuplicatesJob() {
        // Create test data: 90 the same values and 10 unique values
        // All strings have length between 32 and 64 bytes
        
        // The repeated value (appears 90 times) - 48 bytes
        String base = "abcdefghijklmnopqrstuvwxyz0123456789";
        StringBuilder sb = new StringBuilder();
        while (sb.length() < 48) {
            int remaining = 48 - sb.length();
            if (remaining >= base.length()) {
                sb.append(base);
            } else {
                sb.append(base.substring(0, remaining));
            }
        }
        String repeatedValue = sb.toString();

        // Create 10 unique strings with length between 32 and 64 bytes
        String[] uniqueStrings = new String[10];
        for (int i = 0; i < 10; i++) {
            int length = 32 + (i * 3); // Lengths: 32, 35, 38, 41, 44, 47, 50, 53, 56, 59
            sb = new StringBuilder();
            while (sb.length() < length) {
                int remaining = length - sb.length();
                if (remaining >= base.length()) {
                    sb.append(base);
                } else {
                    sb.append(base.substring(0, remaining));
                }
            }
            // Make unique by adding index suffix
            String uniqueStr = sb.toString();
            uniqueStr = uniqueStr.substring(0, length - 2) + String.format("%02d", i);
            uniqueStrings[i] = uniqueStr;
        }

        // Fill array: 90 times the same value, then 10 unique values
        for (int i = 0; i < 90; i++) {
            testArray[i] = repeatedValue;
        }
        for (int i = 0; i < 10; i++) {
            testArray[90 + i] = uniqueStrings[i];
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

