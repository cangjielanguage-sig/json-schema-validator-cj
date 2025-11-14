package jsonschemavalidatorbenchmarks.jobs

import jsonschemavalidator.utils.FileUtil

public class ParseJsonFromFileJob <: BenchmarkJob {
    private var nodesCount: Int64 = 0
    public override func runIteration(): Unit {
        let jsonAsText = FileUtil.readAllText("../resources/perftest.json").getOrThrow()
        let nodes = getNodes(jsonAsText, "schemas")
        // store to a field to prevent DCE elimination
        this.nodesCount = nodes.size
    }
}
