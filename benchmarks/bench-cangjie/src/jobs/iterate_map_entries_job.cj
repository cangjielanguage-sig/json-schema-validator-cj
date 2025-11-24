package jsonschemavalidatorbenchmarks.jobs

import std.collection.HashMap

public class IterateMapEntriesJob <: BenchmarkJob {
    let testMap: HashMap<String, String> = HashMap<String, String>()

    public init() {
        // Fill the map with random test data using English names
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
            "Tyler",
            "Aaron",
            "Jose",
            "Adam",
            "Henry",
            "Nathan",
            "Douglas",
            "Zachary",
            "Peter",
            "Kyle",
            "Walter",
            "Ethan",
            "Jeremy",
            "Harold",
            "Keith"
        ]
        let surnames = ["Smith", "Johnson", "Williams", "Brown", "Jones", "Garcia", "Miller", "Davis"]

        var counter = 0
        for (name in names) {
            for (surname in surnames) {
                let key = "${name}_${surname}"
                let value = "value_${counter}_${name}_${surname}"
                testMap.add(key, value)
                counter++
            }
        }
    }

    public override func runIteration(): Unit {
        // Iterate over all key-value pairs using destructuring pattern
        for ((key, value) in testMap) {
            // Consume key and value to prevent optimization
            if (key.isEmpty() && !value.isEmpty()) {
                throw IllegalStateException("Unexpected empty key with non-empty value")
            }
        }
    }
}
