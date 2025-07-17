package jsonschemavalidatorbenchmarks.jobs

import std.collection.ArrayList
import jsonschemavalidator.{InetAddressValidator}

public class InetAddressValidatorJob <: BenchmarkJob {
    let ips = ArrayList<String>([
        // valid
        "24.25.231.12",
        "229.35.159.6",
        "248.85.24.92",
        // invalid
        "154.123.441.123",
        "201.543.23.11",
        "231.54.11.987",
        // valid
        "2001:0000:1234:0000:0000:C1C0:ABCD:0876",
        "3ffe:0b00:0000:0000:0001:0000:0000:000a",
        "FF02:0000:0000:0000:0000:0000:0000:0001",
        // invalid
        "11112222:3333:4444:5555:6666:7777:8888",
        "1111:22223333:4444:5555:6666:7777:8888",
        "1111:2222:33334444:5555:6666:7777:8888"
    ])

    public override func runIteration(): Unit {
        let jsonAsText = readAllTextFromFile("./resources/perftest.json")
        let nodes = getNodes(jsonAsText, "schemas")
        let nodesCount = nodes.size
    }

    private static func test(ips: ArrayList<String>): Unit {
        let validator = InetAddressValidator.getInstance()
        for (ip in ips) {
            validator.isValid(ip)
        }
    }

    private static func testIPv6(ips: ArrayList<String>): Unit {
        let validator = InetAddressValidator.getInstance()
        for (ip in ips) {
            validator.isValidInet6Address(ip)
        }
    }
}
