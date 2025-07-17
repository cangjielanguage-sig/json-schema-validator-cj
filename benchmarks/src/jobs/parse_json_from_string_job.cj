package jsonschemavalidatorbenchmarks.jobs

public class ParseJsonFromStringJob <: BenchmarkJob {
    let jsonAsText: String

    public init() {
        this.jsonAsText = readAllTextFromFile("./resources/perftest.json")
    }

    public override func runIteration(): Unit {
        let nodes = getNodes(this.jsonAsText, "schemas")
        let nodesCount = nodes.size
    }
}
