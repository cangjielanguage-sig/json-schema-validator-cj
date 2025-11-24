package jsonschemavalidatorbenchmarks.jobs

import std.collection.ArrayList

public class StringReplaceJob <: BenchmarkJob {
    let testStrings: ArrayList<String> = ArrayList<String>()
    let searchPatterns: ArrayList<String> = ArrayList<String>()
    let replacements: ArrayList<String> = ArrayList<String>()

    public init() {
        // Base strings for replacement operations
        let baseStrings = [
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
        ]

        // Patterns to search for
        let patterns = [
            "quick",
            "ipsum",
            "ABC",
            "example",
            "@",
            "2024",
            "middle",
            "aa",
            "123",
            "Short",
            "brown",
            "dolor",
            "def",
            "www",
            "user",
            "T10",
            "prefix",
            "bb",
            "456",
            "Long",
            "fox",
            "sit",
            "ghi",
            "com",
            "example",
            "30",
            "suffix",
            "cc",
            "789",
            "Very",
            "jumps",
            "amet",
            "jkl",
            "path",
            "email",
            "Z",
            "middle",
            "dd",
            "012",
            "Extremely"
        ]

        // Replacement strings
        let replacementArray = [
            "fast",
            "text",
            "XYZ",
            "sample",
            "#",
            "2025",
            "center",
            "xx",
            "999",
            "Brief",
            "red",
            "pain",
            "abc",
            "site",
            "account",
            "T11",
            "start",
            "yy",
            "111",
            "Short",
            "cat",
            "stand",
            "def",
            "org",
            "mail",
            "31",
            "end",
            "zz",
            "222",
            "Tiny",
            "leaps",
            "feels",
            "ghi",
            "route",
            "address",
            "A",
            "middle",
            "ww",
            "333",
            "Minimal"
        ]

        // Fill test data
        var i = 0
        while (i < baseStrings.size) {
            testStrings.add(baseStrings[i])
            searchPatterns.add(patterns[i])
            replacements.add(replacementArray[i])
            i++
        }

        // Add more variations for better statistical significance
        var j = 0
        while (j < 10) {
            var k = 0
            while (k < baseStrings.size) {
                testStrings.add("${baseStrings[k]}_${j}")
                k++
            }
            j++
        }
    }

    public override func runIteration(): Unit {
        let size = testStrings.size

        // Perform string replace operations
        var i = 0
        while (i < size && i < searchPatterns.size) {
            let original = testStrings[i]
            let pattern = searchPatterns[i]
            let replacement = replacements[i]
            let result = original.replace(pattern, replacement)
            // Consume result to prevent optimization
            if (result.isEmpty() && !original.isEmpty()) {
                throw IllegalStateException("Replace result is empty unexpectedly!")
            }
            // Verify that replacement occurred (if pattern was found)
            if (original.contains(pattern) && !result.contains(replacement)) {
                throw IllegalStateException("Replacement did not occur as expected!")
            }
            i++
        }
    }
}
