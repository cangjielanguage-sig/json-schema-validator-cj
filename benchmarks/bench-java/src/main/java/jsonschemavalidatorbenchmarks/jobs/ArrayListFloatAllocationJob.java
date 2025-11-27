package jsonschemavalidatorbenchmarks.jobs;

import java.util.ArrayList;

public class ArrayListFloatAllocationJob implements BenchmarkJob {
    private static final int DEFAULT_ITEM_COUNT = 2048;

    private final int itemCount;
    private double checksum;

    public ArrayListFloatAllocationJob() {
        this(DEFAULT_ITEM_COUNT);
    }

    public ArrayListFloatAllocationJob(int itemCount) {
        this.itemCount = itemCount;
    }

    @Override
    public void runIteration() {
        ArrayList<Double> values = new ArrayList<>(itemCount);
        for (int i = 0; i < itemCount; i++) {
            values.add(8.8d);
        }
        checksum = values.get(itemCount - 1);
    }

    public double getChecksum() {
        return checksum;
    }
}
