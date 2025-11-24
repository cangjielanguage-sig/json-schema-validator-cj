package jsonschemavalidatorbenchmarks.jobs

import std.collection.ArrayList

public class StringOperationsJob <: BenchmarkJob {
    let testStrings: ArrayList<String> = ArrayList<String>()
    let prefixes: ArrayList<String> = ArrayList<String>()
    let suffixes: ArrayList<String> = ArrayList<String>()
    let searchStrings: ArrayList<String> = ArrayList<String>()

    public init() {
        // Generate test data with various string lengths and patterns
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
            "Short",
            "This is a very long string that contains multiple words and should test various string operations including startsWith, endsWith, indexOf, and lastIndexOf methods with different patterns and lengths",
            "MixedCaseStringWithNumbers123AndSpecialChars!@#$%",
            "   leading and trailing spaces   ",
            "no-spaces-here",
            "repeated-pattern-pattern-pattern-pattern"
        ]

        // Prefixes to test startsWith
        let prefixArray = [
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
        ]

        // Suffixes to test endsWith
        let suffixArray = [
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
        ]

        // Search strings for indexOf and lastIndexOf
        let searchArray = [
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
        ]

        var i = 0
        while (i < baseStrings.size) {
            testStrings.add(baseStrings[i])
            prefixes.add(prefixArray[i])
            suffixes.add(suffixArray[i])
            searchStrings.add(searchArray[i])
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

        // Test startsWith
        var i = 0
        while (i < size && i < prefixes.size) {
            let result = testStrings[i].startsWith(prefixes[i])
            // Consume result to prevent optimization
            if (!result && result) {
                throw IllegalStateException("Unexpected startsWith result")
            }
            i++
        }

        // Test endsWith
        i = 0
        while (i < size && i < suffixes.size) {
            let result = testStrings[i].endsWith(suffixes[i])
            // Consume result to prevent optimization
            if (!result && result) {
                throw IllegalStateException("Unexpected endsWith result")
            }
            i++
        }

        // Test indexOf
        i = 0
        while (i < size && i < searchStrings.size) {
            let result = testStrings[i].indexOf(searchStrings[i])
            // Consume result to prevent optimization - convert Option to Int64 with default -1
            let index = result ?? -1
            if (index < -1 || index >= testStrings[i].size) {
                throw IllegalStateException("Invalid indexOf result: ${index}")
            }
            i++
        }

        // Test lastIndexOf
        i = 0
        while (i < size && i < searchStrings.size) {
            let result = testStrings[i].lastIndexOf(searchStrings[i])
            // Consume result to prevent optimization - convert Option to Int64 with default -1
            let index = result ?? -1
            if (index < -1 || index >= testStrings[i].size) {
                throw IllegalStateException("Invalid lastIndexOf result: ${index}")
            }
            i++
        }
    }
}
