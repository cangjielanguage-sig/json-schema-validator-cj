package jsonschemavalidatorbenchmarks.jobs

import std.collection.ArrayList

public class StringEqualsManyDuplicatesLongJob <: BenchmarkJob {
    let testArray: Array<String>

    public init() {
        // Create test data: 90 the same values and 10 unique values
        let names = [
            "James",
            "John",
            "Robert",
            "Michael",
            "William",
            "David",
            "Richard",
            "Joseph",
            "Thomas",
            "Charles"
        ]
        let surnames = ["Smith", "Johnson", "Williams", "Brown", "Jones", "Garcia", "Miller", "Davis"]

        // Create 10 unique strings using name_surname combinations, repeated to get 32-64 chars
        let uniqueStrings = ArrayList<String>()
        var i = 0
        while (i < 10) {
            let base = "${names[i]}_${surnames[i % surnames.size]}"
            // Repeat 3 times to get strings around 33-45 characters
            let longString = "${base}_${base}_${base}"
            uniqueStrings.add(longString)
            i++
        }

        // The repeated value (appears 90 times), repeated 3 times to get long string
        let baseRepeated = "James_Smith"
        let repeatedValue = "${baseRepeated}_${baseRepeated}_${baseRepeated}"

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
