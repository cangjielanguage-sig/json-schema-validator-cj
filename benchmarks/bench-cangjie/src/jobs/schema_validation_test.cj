package jsonschemavalidatorbenchmarks.jobs

@Test
class SchemaValidationTest {
    let job = SchemaValidationJob()

    @Bench
    func benchmarkValidate() {
        job.runIteration()
    }
}
