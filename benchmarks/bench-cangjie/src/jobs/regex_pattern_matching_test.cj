package jsonschemavalidatorbenchmarks.jobs

@Test
class RegexPatternMatchingTest {
    let job = RegexPatternMatchingJob()

    @Bench
    func benchmarkValidate() {
        job.runIteration()
    }
}
