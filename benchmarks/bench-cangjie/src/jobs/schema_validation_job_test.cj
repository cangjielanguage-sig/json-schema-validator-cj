package jsonschemavalidatorbenchmarks.jobs

import stdx.encoding.json.{JsonObject, JsonValue}

@Test
class SchemaValidationJobTest {
    let job = SchemaValidationJob()

    @Bench
    func benchmarkValidate() {
        job.runIteration(0)
    }
}
