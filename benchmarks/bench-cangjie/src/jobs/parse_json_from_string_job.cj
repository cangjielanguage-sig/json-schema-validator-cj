package jsonschemavalidatorbenchmarks.jobs

import jsonschemavalidator.utils.FileUtil

public class ParseJsonFromStringJob <: BenchmarkJob {
    let jsonAsText: String
    private var nodesCount: Int64 = 0

    public init() {
        this.jsonAsText = FileUtil.readAllText("../resources/perftest.json").getOrThrow()
    }

    public override func runIteration(): Unit {
        let nodes = getNodes(this.jsonAsText, "schemas")
        // store to a field to prevent DCE elimination
        this.nodesCount = nodes.size
    }
}
