package jsonschemavalidatorbenchmarks.jobs;


public class StringEqualsManyDuplicatesLongJob implements BenchmarkJob {

    private final String[] testArray = new String[100];
    private int comparisonCount;

    public StringEqualsManyDuplicatesLongJob() {
        // Create test data: 90 the same values and 10 unique values
        String[] names = {
                "James", "John", "Robert", "Michael", "William", "David", "Richard", "Joseph",
                "Thomas", "Charles"
        };
        String[] surnames = {"Smith", "Johnson", "Williams", "Brown", "Jones", "Garcia", "Miller", "Davis"};

        // Create 10 unique strings using name_surname combinations, repeated to get 32-64 chars
        String[] uniqueStrings = new String[10];
        for (int i = 0; i < 10; i++) {
            String base = names[i] + "_" + surnames[i % surnames.length];
            // Repeat 3 times to get strings around 33-45 characters
            uniqueStrings[i] = base + "_" + base + "_" + base;
        }

        // The repeated value (appears 90 times), repeated 3 times to get long string
        String baseRepeated = "James_Smith";
        String repeatedValue = baseRepeated + "_" + baseRepeated + "_" + baseRepeated;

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

