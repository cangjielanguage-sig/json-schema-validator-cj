package jsonschemavalidatorbenchmarks.jobs;

public class ArrayStringAllocationJob implements BenchmarkJob {
    private static final int DEFAULT_ITEM_COUNT = 2048;

    private final int itemCount;
    private String sink;

    public ArrayStringAllocationJob() {
        this(DEFAULT_ITEM_COUNT);
    }

    public ArrayStringAllocationJob(int itemCount) {
        this.itemCount = itemCount;
    }

    @Override
    public void runIteration() {
        String[] values = new String[itemCount];
        for (int i = 0; i < itemCount; i++) {
            values[i] = "x";
        }
        sink = values[itemCount - 1];
    }

    public String getSink() {
        return sink;
    }
}
