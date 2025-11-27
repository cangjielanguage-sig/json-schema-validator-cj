package jsonschemavalidatorbenchmarks.jobs;

import java.util.ArrayList;

public class ArrayListFloatAllocationJob implements BenchmarkJob {
    private static final int ITEM_COUNT = 8192;

    private double checksum;

    @Override
    public void runIteration() {
        ArrayList<Double> values = new ArrayList<>(ITEM_COUNT);
        for (int i = 0; i < ITEM_COUNT; i++) {
            values.add(8.8d);
        }
        checksum = values.get(ITEM_COUNT - 1);
    }

    public double getChecksum() {
        return checksum;
    }
}
