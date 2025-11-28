package jsonschemavalidatorbenchmarks.jobs;

import java.util.ArrayList;
import java.util.HashMap;


public class AccessMapByStringKeyJob implements BenchmarkJob {

    private final HashMap<String, String> testMap = new HashMap<>();
    private final ArrayList<String> keys = new ArrayList<>();
    private int totalLength;

    public AccessMapByStringKeyJob() {
        // Fill the map with random test data using English names
        String[] names = {
                "James", "John", "Robert", "Michael", "William", "David", "Richard", "Joseph",
                "Thomas", "Charles", "Christopher", "Daniel", "Matthew", "Anthony", "Mark", "Donald",
                "Steven", "Paul", "Andrew", "Joshua", "Kenneth", "Kevin", "Brian", "George",
                "Edward", "Ronald", "Timothy", "Jason", "Jeffrey", "Ryan", "Jacob", "Gary",
                "Nicholas", "Eric", "Jonathan", "Stephen", "Larry", "Justin", "Scott", "Brandon",
                "Benjamin", "Samuel", "Raymond", "Gregory", "Alexander", "Patrick", "Frank", "Dennis",
                "Jerry", "Tyler", "Aaron", "Jose", "Adam", "Henry", "Nathan", "Douglas",
                "Zachary", "Peter", "Kyle", "Walter", "Ethan", "Jeremy", "Harold", "Keith"
        };
        String[] surnames = {"Smith", "Johnson", "Williams", "Brown", "Jones", "Garcia", "Miller", "Davis"};

        int counter = 0;
        for (String name : names) {
            for (String surname : surnames) {
                String key = name + "_" + surname;
                String value = "value_" + counter + "_" + name + "_" + surname;
                testMap.put(key, value);
                keys.add(key);
                counter++;
            }
        }
    }

    @Override
    public void runIteration() {
        // Access all keys in the map to measure performance
        totalLength = 0;
        for (String key : keys) {
            String value = testMap.get(key);
            if (value == null) {
                throw new IllegalStateException("Key \"" + key + "\" not found in map!");
            }
            totalLength += value.length();
        }
    }

    public int getTotalLength() {
        return totalLength;
    }
}
