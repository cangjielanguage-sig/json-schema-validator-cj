package jsonschemavalidatorbenchmarks.jobs;

import java.util.ArrayList;

public class ArrayListStringAllocationJob implements BenchmarkJob {
    private static final int DEFAULT_ITEM_COUNT = 2048;

    private final int itemCount;
    private String sink;

    public ArrayListStringAllocationJob() {
        this(DEFAULT_ITEM_COUNT);
    }

    public ArrayListStringAllocationJob(int itemCount) {
        this.itemCount = itemCount;
    }

    @Override
    public void runIteration() {
        ArrayList<String> values = new ArrayList<>(itemCount);
        for (int i = 0; i < itemCount; i++) {
            values.add("x");
        }
        sink = values.get(itemCount - 1);
    }

    public String getSink() {
        return sink;
    }
}
