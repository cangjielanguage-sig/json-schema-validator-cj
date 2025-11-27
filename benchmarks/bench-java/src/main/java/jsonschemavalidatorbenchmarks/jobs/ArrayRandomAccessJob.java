package jsonschemavalidatorbenchmarks.jobs;


public class ArrayRandomAccessJob implements BenchmarkJob {

    private final String[] testArray = new String[100];
    private final int[] accessIndices = new int[100];
    private int checksum;

    public ArrayRandomAccessJob() {
        // Fill the array with test data
        String[] baseStrings = {
                "The quick brown fox jumps over the lazy dog",
                "Lorem ipsum dolor sit amet, consectetur adipiscing elit",
                "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789",
                "https://www.example.com/path/to/resource?param=value&other=123",
                "user@example.com",
                "2024-01-15T10:30:00Z",
                "prefix_middle_suffix",
                "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
                "abc123def456ghi789jkl012mno345pqr678stu901vwx234yz",
                "Short"
        };

        // Fill array with 100 elements (repeating base strings)
        for (int i = 0; i < 100; i++) {
            testArray[i] = baseStrings[i % baseStrings.length] + "_" + i;
        }

        // Generate random access pattern (0-99)
        for (int i = 0; i < 100; i++) {
            accessIndices[i] = i; // Sequential access pattern
        }
        // Shuffle the access pattern for random access
        for (int i = 99; i > 0; i--) {
            int j = (i * 17 + 23) % (i + 1); // Simple pseudo-random shuffle
            int temp = accessIndices[i];
            accessIndices[i] = accessIndices[j];
            accessIndices[j] = temp;
        }
    }

    @Override
    public void runIteration() {
        // Random access to array elements
        checksum = 0;
        for (int i = 0; i < 100; i++) {
            int index = accessIndices[i];
            String value = testArray[index];
            checksum += value.length();
            if (value == null) {
                throw new IllegalStateException("Array element at index " + index + " is null!");
            }
            if (value.isEmpty()) {
                throw new IllegalStateException("Unexpected empty string at index " + index);
            }
        }
    }

    public int getChecksum() {
        return checksum;
    }
}
