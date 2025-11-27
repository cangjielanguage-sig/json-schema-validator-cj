package jsonschemavalidatorbenchmarks.jobs;

import java.util.ArrayList;

public class ArrayListStringAllocationJob implements BenchmarkJob {
    private static final int ITEM_COUNT = 8192;

    private String sink;

    @Override
    public void runIteration() {
        ArrayList<String> values = new ArrayList<>(ITEM_COUNT);
        for (int i = 0; i < ITEM_COUNT; i++) {
            values.add("x");
        }
        sink = values.get(ITEM_COUNT - 1);
    }

    public String getSink() {
        return sink;
    }
}
