package jsonschemavalidatorbenchmarks.jobs;

import java.util.HashMap;
import java.util.Map;


public class IterateMapEntriesJob implements BenchmarkJob {

    private final HashMap<String, String> testMap = new HashMap<>();
    private int entryCount;

    public IterateMapEntriesJob() {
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
                counter++;
            }
        }
    }

    @Override
    public void runIteration() {
        // Iterate over all key-value pairs using entrySet
        entryCount = 0;
        for (Map.Entry<String, String> entry : testMap.entrySet()) {
            String key = entry.getKey();
            String value = entry.getValue();
            entryCount += key.length() + value.length();
            if (key.isEmpty() && !value.isEmpty()) {
                throw new IllegalStateException("Unexpected empty key with non-empty value");
            }
        }
    }

    public int getEntryCount() {
        return entryCount;
    }
}
