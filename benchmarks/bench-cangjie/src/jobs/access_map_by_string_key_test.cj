package jsonschemavalidatorbenchmarks.jobs

@Test
class AccessMapByStringKeyTest {
    let job = AccessMapByStringKeyJob()

    @Bench
    func accessMapByStringKey() {
        job.runIteration()
    }
}
