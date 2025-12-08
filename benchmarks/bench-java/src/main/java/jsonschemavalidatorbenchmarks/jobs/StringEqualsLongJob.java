package jsonschemavalidatorbenchmarks.jobs;


public class StringEqualsLongJob implements BenchmarkJob {

    private final String[] testArray = new String[100];
    private int comparisonCount;

    public StringEqualsLongJob() {
        // Create 50 unique strings using names and surnames
        String[] names = {
                "James", "John", "Robert", "Michael", "William", "David", "Richard", "Joseph",
                "Thomas", "Charles", "Christopher", "Daniel", "Matthew", "Anthony", "Mark", "Donald",
                "Steven", "Paul", "Andrew", "Joshua", "Kenneth", "Kevin", "Brian", "George",
                "Edward", "Ronald", "Timothy", "Jason", "Jeffrey", "Ryan", "Jacob", "Gary",
                "Nicholas", "Eric", "Jonathan", "Stephen", "Larry", "Justin", "Scott", "Brandon",
                "Benjamin", "Samuel", "Raymond", "Gregory", "Alexander", "Patrick", "Frank", "Dennis",
                "Jerry", "Tyler"
        };
        String[] surnames = {"Smith", "Johnson", "Williams", "Brown", "Jones", "Garcia", "Miller", "Davis"};

        // Create 50 unique strings using name_surname combinations, repeated 2-3 times to get 32-64 chars
        String[] uniqueStrings = new String[50];
        int index = 0;
        for (int i = 0; i < names.length && index < 50; i++) {
            for (int j = 0; j < surnames.length && index < 50; j++) {
                String base = names[i] + "_" + surnames[j];
                // Repeat 3-4 times to get strings between 32-64 characters
                int repetitions = (index % 2 == 0) ? 3 : 4;
                StringBuilder longString = new StringBuilder(base);
                for (int rep = 1; rep < repetitions; rep++) {
                    longString.append("_").append(base);
                }
                uniqueStrings[index] = longString.toString();
                index++;
            }
        }

        // Fill array with 100 elements: 50 unique strings, each appearing twice (50% duplicates)
        for (int i = 0; i < 50; i++) {
            testArray[i] = uniqueStrings[i];
            testArray[i + 50] = uniqueStrings[i]; // Duplicate
        }
    }

    @Override
    public void runIteration() {
        // Compare each string with each other (all pairs comparison)
        comparisonCount = 0;
        for (int i = 0; i < 100; i++) {
            for (int j = i + 1; j < 100; j++) {
                boolean result = testArray[i].equals(testArray[j]);
                // Consume result to prevent optimization
                if (result && i == j) {
                    throw new IllegalStateException("Unexpected equality result!");
                }
                comparisonCount++;
            }
        }
    }

    public int getComparisonCount() {
        return comparisonCount;
    }
}

