package jsonschemavalidatorbenchmarks.jobs;

import java.util.ArrayList;

public class ArrayListIntAllocationJob implements BenchmarkJob {
    private static final int DEFAULT_ITEM_COUNT = 2048;

    private final int itemCount;
    private long checksum;

    public ArrayListIntAllocationJob() {
        this(DEFAULT_ITEM_COUNT);
    }

    public ArrayListIntAllocationJob(int itemCount) {
        this.itemCount = itemCount;
    }

    @Override
    public void runIteration() {
        ArrayList<Long> values = new ArrayList<>(itemCount);
        for (int i = 0; i < itemCount; i++) {
            values.add(8L);
        }
        checksum = values.get(itemCount - 1);
    }

    public long getChecksum() {
        return checksum;
    }
}
