package jsonschemavalidatorbenchmarks.jobs

import stdx.encoding.json.{JsonObject, JsonValue}

@Test
class ParseJsonFromStringTest {
    let job = ParseJsonFromStringJob()

    @Bench
    func benchmarkValidate() {
        job.runIteration(0)
    }
}
