package jsonschemavalidatorbenchmarks.jobs

import std.collection.ArrayList

public class StringEqualsManyDuplicatesJob <: BenchmarkJob {
    let testArray: Array<String>

    public init() {
        // Create test data: 90 the same values and 10 unique values
        // All strings have length between 32 and 64 bytes
        let base = "abcdefghijklmnopqrstuvwxyz0123456789"

        // The repeated value (appears 90 times) - 48 bytes
        var repeatedValue = ""
        while (repeatedValue.size < 48) {
            let remaining = 48 - repeatedValue.size
            if (remaining >= base.size) {
                repeatedValue = repeatedValue + base
            } else {
                repeatedValue = repeatedValue + base[0..remaining - 1]
            }
        }

        // Create 10 unique strings with length between 32 and 64 bytes
        let uniqueStrings = ArrayList<String>()
        var i = 0
        while (i < 10) {
            let length = 32 + (i * 3) // Lengths: 32, 35, 38, 41, 44, 47, 50, 53, 56, 59
            var str = ""
            while (str.size < length) {
                let remaining = length - str.size
                if (remaining >= base.size) {
                    str = str + base
                } else {
                    str = str + base[0..remaining - 1]
                }
            }
            // Make unique by adding index suffix
            let suffix = if (i < 10) {
                "0${i}"
            } else {
                "${i}"
            }
            // Replace last 2 characters with suffix to maintain length
            str = str[0..length - 2] + suffix
            uniqueStrings.add(str)
            i++
        }

        // Fill array: 90 times the same value, then 10 unique values
        let tempArray = ArrayList<String>()
        i = 0
        while (i < 90) {
            tempArray.add(repeatedValue)
            i++
        }
        i = 0
        while (i < 10) {
            tempArray.add(uniqueStrings[i])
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
