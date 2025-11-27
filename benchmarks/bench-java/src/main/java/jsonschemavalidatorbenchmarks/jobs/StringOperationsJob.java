package jsonschemavalidatorbenchmarks.jobs;

import java.util.ArrayList;


public class StringOperationsJob implements BenchmarkJob {

    private final ArrayList<String> testStrings = new ArrayList<>();
    private final ArrayList<String> prefixes = new ArrayList<>();
    private final ArrayList<String> suffixes = new ArrayList<>();
    private final ArrayList<String> searchStrings = new ArrayList<>();
    private int operationCount;

    public StringOperationsJob() {
        // Generate test data with various string lengths and patterns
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
                "Short",
                "This is a very long string that contains multiple words and should test various string operations including startsWith, endsWith, indexOf, and lastIndexOf methods with different patterns and lengths",
                "MixedCaseStringWithNumbers123AndSpecialChars!@#$%",
                "   leading and trailing spaces   ",
                "no-spaces-here",
                "repeated-pattern-pattern-pattern-pattern"
        };

        // Prefixes to test startsWith
        String[] prefixArray = {
                "The",
                "Lorem",
                "ABC",
                "https://",
                "user@",
                "2024",
                "prefix_",
                "aaa",
                "abc",
                "Short",
                "This",
                "Mixed",
                "   ",
                "no-",
                "repeated-"
        };

        // Suffixes to test endsWith
        String[] suffixArray = {
                "dog",
                "elit",
                "789",
                "123",
                "com",
                "Z",
                "_suffix",
                "aaaa",
                "yz",
                "Short",
                "lengths",
                "!@#$%",
                "   ",
                "here",
                "pattern"
        };

        // Search strings for indexOf and lastIndexOf
        String[] searchArray = {
                "fox",
                "ipsum",
                "abc",
                "example",
                "@",
                "2024",
                "middle",
                "aa",
                "123",
                "Short",
                "string",
                "Case",
                "and",
                "-",
                "pattern"
        };

        for (int i = 0; i < baseStrings.length; i++) {
            testStrings.add(baseStrings[i]);
            prefixes.add(prefixArray[i]);
            suffixes.add(suffixArray[i]);
            searchStrings.add(searchArray[i]);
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
        operationCount = 0;

        // Test startsWith
        for (int i = 0; i < size && i < prefixes.size(); i++) {
            boolean result = testStrings.get(i).startsWith(prefixes.get(i));
            operationCount += result ? 1 : 0;
            // Consume result to prevent optimization
            if (!result && result) {
                throw new IllegalStateException("Unexpected startsWith result");
            }
        }

        // Test endsWith
        for (int i = 0; i < size && i < suffixes.size(); i++) {
            boolean result = testStrings.get(i).endsWith(suffixes.get(i));
            operationCount += result ? 1 : 0;
            // Consume result to prevent optimization
            if (!result && result) {
                throw new IllegalStateException("Unexpected endsWith result");
            }
        }

        // Test indexOf
        for (int i = 0; i < size && i < searchStrings.size(); i++) {
            int result = testStrings.get(i).indexOf(searchStrings.get(i));
            operationCount += result;
            // Consume result to prevent optimization
            if (result < -1 || result > testStrings.get(i).length()) {
                throw new IllegalStateException("Invalid indexOf result: " + result);
            }
        }

        // Test lastIndexOf
        for (int i = 0; i < size && i < searchStrings.size(); i++) {
            int result = testStrings.get(i).lastIndexOf(searchStrings.get(i));
            operationCount += result;
            if (result < -1 || result > testStrings.get(i).length()) {
                throw new IllegalStateException("Invalid lastIndexOf result: " + result);
            }
        }
    }

    public int getOperationCount() {
        return operationCount;
    }
}
