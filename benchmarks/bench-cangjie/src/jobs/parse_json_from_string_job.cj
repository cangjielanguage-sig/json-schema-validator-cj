package jsonschemavalidatorbenchmarks.jobs

import jsonschemavalidator.utils.FileUtil

public class ParseJsonFromStringJob <: BenchmarkJob {
    let jsonAsText: String

    public init() {
        this.jsonAsText = FileUtil.readAllText("./resources/perftest.json").getOrThrow()
    }

    public override func runIteration(): Unit {
        let nodes = getNodes(this.jsonAsText, "schemas")
        let nodesCount = nodes.size
    }
}
