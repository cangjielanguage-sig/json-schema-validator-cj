package jsonschemavalidatorbenchmarks.jobs

public class ParseJsonFromStringJob <: BenchmarkJob {
    let jsonAsText: String

    public init() {
        this.jsonAsText = readAllTextFromFile("./resources/perftest.json")
    }

    public override func runIteration(iteration: Int64): Unit {
        let nodes = getNodes(this.jsonAsText, "schemas")
        let nodesCount = nodes.size
    }
}
