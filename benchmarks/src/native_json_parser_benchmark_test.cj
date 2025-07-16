package jsonschemavalidatorbenchmarks

import stdx.encoding.json.{JsonObject, JsonValue}

@Test
class NativeJsonParserBenchmarkTest {
    let jsonAsText = readAllTextFromFile("./resources/perftest.json")

    @Bench
    func benchmarkValidate() {
        getJsonNodes()
    }

    func getJsonNodes(): Unit {
        let nodes = getNodes(jsonAsText, "schemas")
        let nodesCount = nodes.size
    }
}
