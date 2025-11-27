package jsonschemavalidatorbenchmarks.jobs;

public class ArrayStringAllocationJob implements BenchmarkJob {
    private static final int ITEM_COUNT = 8192;

    private String sink;

    @Override
    public void runIteration() {
        String[] values = new String[ITEM_COUNT];
        for (int i = 0; i < ITEM_COUNT; i++) {
            values[i] = "x";
        }
        sink = values[ITEM_COUNT - 1];
    }

    public String getSink() {
        return sink;
    }
}
