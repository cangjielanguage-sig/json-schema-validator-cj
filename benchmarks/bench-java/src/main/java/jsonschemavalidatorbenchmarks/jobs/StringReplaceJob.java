package jsonschemavalidatorbenchmarks.jobs;

import java.util.ArrayList;


public class StringReplaceJob implements BenchmarkJob {

    private final ArrayList<String> testStrings = new ArrayList<>();
    private final ArrayList<String> searchPatterns = new ArrayList<>();
    private final ArrayList<String> replacements = new ArrayList<>();
    private int totalLength;

    public StringReplaceJob() {
        // Base strings for replacement operations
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

        // Patterns to search for
        String[] patterns = {
                "quick", "ipsum", "ABC", "example", "@", "2024", "middle", "aa", "123", "Short",
                "brown", "dolor", "def", "www", "user", "T10", "prefix", "bb", "456", "Long",
                "fox", "sit", "ghi", "com", "example", "30", "suffix", "cc", "789", "Very",
                "jumps", "amet", "jkl", "path", "email", "Z", "middle", "dd", "012", "Extremely"
        };

        // Replacement strings
        String[] replacementArray = {
                "fast", "text", "XYZ", "sample", "#", "2025", "center", "xx", "999", "Brief",
                "red", "pain", "abc", "site", "account", "T11", "start", "yy", "111", "Short",
                "cat", "stand", "def", "org", "mail", "31", "end", "zz", "222", "Tiny",
                "leaps", "feels", "ghi", "route", "address", "A", "middle", "ww", "333", "Minimal"
        };

        // Fill test data
        for (int i = 0; i < baseStrings.length; i++) {
            testStrings.add(baseStrings[i]);
            searchPatterns.add(patterns[i]);
            replacements.add(replacementArray[i]);
        }

        // Add more variations for better statistical significance
        for (int i = 0; i < 10; i++) {
            for (String base : baseStrings) {
                testStrings.add(base + "_" + i);
            }
        }
    }

    @Override
    public void runIteration() {
        int size = testStrings.size();
        totalLength = 0;

        // Perform string replace operations
        for (int i = 0; i < size && i < searchPatterns.size(); i++) {
            String result = testStrings.get(i).replace(searchPatterns.get(i), replacements.get(i));
            totalLength += result.length();
            if (result == null) {
                throw new IllegalStateException("Replace result is null!");
            }
            // Verify that replacement occurred (if pattern was found)
            if (testStrings.get(i).contains(searchPatterns.get(i)) && !result.contains(replacements.get(i))) {
                throw new IllegalStateException("Replacement did not occur as expected!");
            }
        }
    }

    public int getTotalLength() {
        return totalLength;
    }
}
