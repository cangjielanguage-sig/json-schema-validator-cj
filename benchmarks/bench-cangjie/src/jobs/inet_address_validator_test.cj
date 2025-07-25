package jsonschemavalidatorbenchmarks.jobs

import stdx.encoding.json.{JsonObject, JsonValue}

@Test
class InetAddressValidatorTest {
    let job = InetAddressValidatorJob()

    @Bench
    func benchmarkValidate() {
        job.runIteration(0)
    }
}
