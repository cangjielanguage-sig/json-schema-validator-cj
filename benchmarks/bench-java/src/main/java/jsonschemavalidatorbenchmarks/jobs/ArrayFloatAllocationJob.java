package jsonschemavalidatorbenchmarks.jobs;

public class ArrayFloatAllocationJob implements BenchmarkJob {
    private static final int DEFAULT_ITEM_COUNT = 2048;

    private final int itemCount;
    private double checksum;

    public ArrayFloatAllocationJob() {
        this(DEFAULT_ITEM_COUNT);
    }

    public ArrayFloatAllocationJob(int itemCount) {
        this.itemCount = itemCount;
    }

    @Override
    public void runIteration() {
        double[] values = new double[itemCount];
        for (int i = 0; i < itemCount; i++) {
            values[i] = 8.8d;
        }
        checksum = values[itemCount - 1];
    }

    public double getChecksum() {
        return checksum;
    }
}
