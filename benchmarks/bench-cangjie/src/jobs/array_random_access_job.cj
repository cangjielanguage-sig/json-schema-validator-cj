package jsonschemavalidatorbenchmarks.jobs

import std.collection.ArrayList

public class ArrayRandomAccessJob <: BenchmarkJob {
    let testArray: Array<String>
    let accessIndices: Array<Int64>

    public init() {
        // Fill the array with test data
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

        // Build array with 100 elements using ArrayList first
        let tempArray = ArrayList<String>()
        var i = 0
        while (i < 100) {
            tempArray.add("${baseStrings[i % baseStrings.size]}_${i}")
            i++
        }
        testArray = tempArray.toArray()

        // Generate random access pattern (0-99)
        let tempIndices = ArrayList<Int64>()
        i = 0
        while (i < 100) {
            tempIndices.add(i)
            i++
        }
        // Shuffle the access pattern for random access
        i = 99
        while (i > 0) {
            let j = (i * 17 + 23) % (i + 1) // Simple pseudo-random shuffle
            let temp = tempIndices[i]
            tempIndices[i] = tempIndices[j]
            tempIndices[j] = temp
            i--
        }
        accessIndices = tempIndices.toArray()
    }

    public override func runIteration(): Unit {
        // Random access to array elements
        var i = 0
        while (i < 100) {
            let index = accessIndices[i]
            let value = testArray[index]
            // Consume value to prevent optimization
            if (value.isEmpty()) {
                throw IllegalStateException("Unexpected empty string at index ${index}")
            }
            i++
        }
    }
}
