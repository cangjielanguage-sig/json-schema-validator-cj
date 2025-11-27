package jsonschemavalidatorbenchmarks.jobs;

import java.util.ArrayList;

public class ArrayListIntAllocationJob implements BenchmarkJob {
    private static final int ITEM_COUNT = 8192;

    private long checksum;

    @Override
    public void runIteration() {
        ArrayList<Long> values = new ArrayList<>(ITEM_COUNT);
        for (int i = 0; i < ITEM_COUNT; i++) {
            values.add(8L);
        }
        checksum = values.get(ITEM_COUNT - 1);
    }

    public long getChecksum() {
        return checksum;
    }
}
