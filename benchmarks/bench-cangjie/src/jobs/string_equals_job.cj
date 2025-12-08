package jsonschemavalidatorbenchmarks.jobs

import std.collection.ArrayList

public class StringEqualsJob <: BenchmarkJob {
    let testArray: Array<String>

    public init() {
        // Create 50 unique strings with length between 32 and 64 bytes
        let base = "abcdefghijklmnopqrstuvwxyz0123456789"
        let uniqueStrings = ArrayList<String>()

        var i = 0
        while (i < 50) {
            // Generate string length between 32 and 64 bytes
            let length = 32 + (i % 33) // Lengths from 32 to 64
            var str = ""
            // Repeat base pattern to reach desired length
            while (str.size < length) {
                let remaining = length - str.size
                if (remaining >= base.size) {
                    str = str + base
                } else {
                    str = str + base[0..remaining - 1]
                }
            }
            // Make each string unique by adding index suffix
            if (i > 0) {
                // Make unique by modifying last few characters
                let suffix = if (i < 10) {
                    "0${i}"
                } else {
                    "${i}"
                }
                // Replace last 2 characters with suffix to maintain length
                str = str[0..length - 2] + suffix
            }
            uniqueStrings.add(str)
            i++
        }

        // Fill array with 100 elements: 50 unique strings, each appearing twice (50% duplicates)
        let tempArray = ArrayList<String>()
        i = 0
        while (i < 50) {
            tempArray.add(uniqueStrings[i])
            tempArray.add(uniqueStrings[i]) // Duplicate
            i++
        }
        testArray = tempArray.toArray()
    }

    public override func runIteration(): Unit {
        // Compare each string with each other (all pairs comparison)
        var i = 0
        while (i < 100) {
            var j = i + 1
            while (j < 100) {
                let result = testArray[i] == testArray[j]
                // Consume result to prevent optimization
                if (result && i == j) {
                    throw IllegalStateException("Unexpected equality result!")
                }
                j++
            }
            i++
        }
    }
}
