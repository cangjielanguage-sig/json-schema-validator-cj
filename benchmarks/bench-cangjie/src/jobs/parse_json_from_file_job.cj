package jsonschemavalidatorbenchmarks.jobs

public class ParseJsonFromFileJob <: BenchmarkJob {
    
    public override func runIteration(): Unit {
        let jsonAsText = readAllTextFromFile("./resources/perftest.json")
        let nodes = getNodes(jsonAsText, "schemas")
        let nodesCount = nodes.size
    }
}
