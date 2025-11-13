package jsonschemavalidatorbenchmarks.jobs

@Test
class AccessMapByIntKeyTest {
    let job = AccessMapByIntKeyJob()

    @Bench
    func accessMapByIntKey() {
        job.runIteration()
    }
}
