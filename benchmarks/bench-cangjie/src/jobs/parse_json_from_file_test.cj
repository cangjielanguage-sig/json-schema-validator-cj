package jsonschemavalidatorbenchmarks.jobs

import stdx.encoding.json.{JsonObject, JsonValue}

@Test
class ParseJsonFromFileTest {
    let job = ParseJsonFromFileJob()

    @Bench
    func benchmarkValidate() {
        job.runIteration(0)
    }
}
