package jsonschemavalidatorbenchmarks.jobs;

public class ArrayIntAllocationJob implements BenchmarkJob {
    private static final int ITEM_COUNT = 8192;

    private long checksum;

    @Override
    public void runIteration() {
        long[] values = new long[ITEM_COUNT];
        for (int i = 0; i < ITEM_COUNT; i++) {
            values[i] = 8L;
        }
        checksum = values[ITEM_COUNT - 1];
    }

    public long getChecksum() {
        return checksum;
    }
}
