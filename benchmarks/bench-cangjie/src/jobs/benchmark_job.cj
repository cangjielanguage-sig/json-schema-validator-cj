package jsonschemavalidatorbenchmarks.jobs

public interface BenchmarkJob {
    /**
    * Executes single iteration of the benchmark test.
    * Test initialization is currently suggested to be implemented
    * in the init() constructor of the class that implement this interface.
    */
    func runIteration(iteration: Int64): Unit
}
