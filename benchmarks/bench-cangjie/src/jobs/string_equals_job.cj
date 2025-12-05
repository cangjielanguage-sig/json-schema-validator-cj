package jsonschemavalidatorbenchmarks.jobs

import std.collection.ArrayList

public class StringEqualsJob <: BenchmarkJob {
    let testArray: Array<String>

    public init() {
        // Create 50 unique strings using names and surnames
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
            "Charles",
            "Christopher",
            "Daniel",
            "Matthew",
            "Anthony",
            "Mark",
            "Donald",
            "Steven",
            "Paul",
            "Andrew",
            "Joshua",
            "Kenneth",
            "Kevin",
            "Brian",
            "George",
            "Edward",
            "Ronald",
            "Timothy",
            "Jason",
            "Jeffrey",
            "Ryan",
            "Jacob",
            "Gary",
            "Nicholas",
            "Eric",
            "Jonathan",
            "Stephen",
            "Larry",
            "Justin",
            "Scott",
            "Brandon",
            "Benjamin",
            "Samuel",
            "Raymond",
            "Gregory",
            "Alexander",
            "Patrick",
            "Frank",
            "Dennis",
            "Jerry",
            "Tyler"
        ]
        let surnames = ["Smith", "Johnson", "Williams", "Brown", "Jones", "Garcia", "Miller", "Davis"]

        // Create 50 unique strings using name_surname combinations
        let uniqueStrings = ArrayList<String>()
        var index = 0
        var i = 0
        while (i < names.size && index < 50) {
            var j = 0
            while (j < surnames.size && index < 50) {
                uniqueStrings.add("${names[i]}_${surnames[j]}")
                index++
                j++
            }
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
