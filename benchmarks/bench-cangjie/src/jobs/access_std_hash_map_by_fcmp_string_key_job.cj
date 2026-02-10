package jsonschemavalidatorbenchmarks.jobs

import std.collection.HashMap
import std.collection.ArrayList
import stdx.FCMPString

public class AccessStdHashMapByFCMPStringKeyJob <: BenchmarkJob {
    let testMap: HashMap<FCMPString, String> = HashMap<FCMPString, String>()
    let keys: ArrayList<FCMPString> = ArrayList<FCMPString>()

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
                let keyStr = "${name}_${surname}"
                let key = FCMPString(keyStr)
                let value = "value_${counter}_${name}_${surname}"
                testMap.add(key, value)
                keys.add(key)
                counter++
            }
        }
    }

    public override func runIteration(): Unit {
        // Access all keys in the map to measure performance
        var i = 0
        while (i < keys.size) {
            let key = keys[i]
            let value = testMap.get(key)
            if (value.isNone()) {
                throw IllegalStateException("Key \"${key.value}\" not found in map!")
            }
            i++
        }
    }
}
