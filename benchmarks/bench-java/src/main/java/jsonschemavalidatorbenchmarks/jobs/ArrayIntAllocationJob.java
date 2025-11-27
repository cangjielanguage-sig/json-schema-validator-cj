package jsonschemavalidatorbenchmarks.jobs;

public class ArrayIntAllocationJob implements BenchmarkJob {
    private static final int DEFAULT_ITEM_COUNT = 2048;

    private final int itemCount;
    private long checksum;

    public ArrayIntAllocationJob() {
        this(DEFAULT_ITEM_COUNT);
    }

    public ArrayIntAllocationJob(int itemCount) {
        this.itemCount = itemCount;
    }

    @Override
    public void runIteration() {
        long[] values = new long[itemCount];
        for (int i = 0; i < itemCount; i++) {
            values[i] = 8L;
        }
        checksum = values[itemCount - 1];
    }

    public long getChecksum() {
        return checksum;
    }
}
