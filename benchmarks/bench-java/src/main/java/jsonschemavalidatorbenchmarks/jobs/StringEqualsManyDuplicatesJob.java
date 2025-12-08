package jsonschemavalidatorbenchmarks.jobs;


public class StringEqualsManyDuplicatesJob implements BenchmarkJob {

    private final String[] testArray = new String[100];
    private int comparisonCount;

    public StringEqualsManyDuplicatesJob() {
        // Create test data: 90 the same values and 10 unique values
        String[] names = {
                "James", "John", "Robert", "Michael", "William", "David", "Richard", "Joseph",
                "Thomas", "Charles"
        };
        String[] surnames = {"Smith", "Johnson", "Williams", "Brown", "Jones", "Garcia", "Miller", "Davis"};

        // Create 10 unique strings using name_surname combinations
        String[] uniqueStrings = new String[10];
        for (int i = 0; i < 10; i++) {
            uniqueStrings[i] = names[i] + "_" + surnames[i % surnames.length];
        }

        // The repeated value (appears 90 times)
        String repeatedValue = "James_Smith";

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

