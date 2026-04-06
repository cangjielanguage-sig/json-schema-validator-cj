package jsonschemavalidatorbenchmarks.jobs;

import java.util.ArrayList;

public class VirtualFunctionCallJob implements BenchmarkJob {
    private final ArrayList<Calculator> calculators = new ArrayList<>();
    private long result;

    public VirtualFunctionCallJob() {
        calculators.add(new AddCalculator());
        calculators.add(new AddCalculator());
        calculators.add(new AddCalculator());
        calculators.add(new AddCalculator());
        calculators.add(new AddCalculator());
    }

    @Override
    public void runIteration() {
        result = 0;

        for (int calcIndex = 0; calcIndex < calculators.size(); calcIndex++) {
            Calculator calculator = calculators.get(calcIndex);
            result = result + calculator.calculate(0, 1);
        }

        if (result < 0) {
            throw new IllegalStateException("Unexpected result");
        }
    }

    public long getResult() {
        return result;
    }
}
