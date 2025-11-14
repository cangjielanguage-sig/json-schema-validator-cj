package jsonschemavalidatorbenchmarks.jobs

public abstract class BenchmarkJob {
    /**
     * Executes single iteration of the benchmark test.
     * Test initialization is currently suggested to be implemented
     * in the init() constructor of the class that implement this interface.
     */
    public func runIteration(): Unit
}
