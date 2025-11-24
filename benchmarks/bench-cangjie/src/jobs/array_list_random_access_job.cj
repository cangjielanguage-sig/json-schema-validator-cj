package jsonschemavalidatorbenchmarks.jobs

import std.collection.ArrayList

public class ArrayListRandomAccessJob <: BenchmarkJob {
    let testArrayList: ArrayList<String>
    let accessIndices: Array<Int64>

    public init() {
        // Fill the ArrayList with test data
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

        // Fill ArrayList with 100 elements (repeating base strings)
        let tempList = ArrayList<String>()
        var i = 0
        while (i < 100) {
            tempList.add("${baseStrings[i % baseStrings.size]}_${i}")
            i++
        }
        testArrayList = tempList

        // Generate random access pattern (0-99) using ArrayList first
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
        // Random access to ArrayList elements
        var i = 0
        while (i < 100) {
            let index = accessIndices[i]
            let value = testArrayList.get(index)
            // Consume value to prevent optimization
            if (value.isNone()) {
                throw IllegalStateException("ArrayList element at index ${index} is null!")
            }
            let str = value.getOrThrow()
            if (str.isEmpty()) {
                throw IllegalStateException("Unexpected empty string at index ${index}")
            }
            i++
        }
    }
}
