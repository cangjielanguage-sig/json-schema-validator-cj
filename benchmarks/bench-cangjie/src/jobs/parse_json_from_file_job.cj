package jsonschemavalidatorbenchmarks.jobs

import jsonschemavalidator.utils.FileUtil

public class ParseJsonFromFileJob <: BenchmarkJob {
    public override func runIteration(): Unit {
        let jsonAsText = FileUtil.readAllText("./resources/perftest.json").getOrThrow()
        let nodes = getNodes(jsonAsText, "schemas")
        let nodesCount = nodes.size
    }
}
