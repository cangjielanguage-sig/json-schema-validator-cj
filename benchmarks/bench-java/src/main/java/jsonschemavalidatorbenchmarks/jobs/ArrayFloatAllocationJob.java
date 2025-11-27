package jsonschemavalidatorbenchmarks.jobs;

public class ArrayFloatAllocationJob implements BenchmarkJob {
    private static final int ITEM_COUNT = 8192;

    private double checksum;

    @Override
    public void runIteration() {
        double[] values = new double[ITEM_COUNT];
        for (int i = 0; i < ITEM_COUNT; i++) {
            values[i] = 8.8d;
        }
        checksum = values[ITEM_COUNT - 1];
    }

    public double getChecksum() {
        return checksum;
    }
}
