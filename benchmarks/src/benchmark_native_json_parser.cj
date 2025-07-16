package jsonschemavalidatorbenchmarks

func benchmarkNativeJsonParser(numberOfIterations: Int64): Unit {
    let jsonAsText = readAllTextFromFile("./resources/perftest.json")
    benchmark({ i: Int64 =>
        let nodes = getNodes(jsonAsText, "schemas")
        let nodesCount = nodes.size
    }, numberOfIterations)
}
