package jsonschemavalidatorbenchmarks.jobs

import std.collection.ArrayList
import jsonschemavalidator.{InetAddressValidator}

public class InetAddressValidatorJob <: BenchmarkJob {
    let validIpAddresses = ArrayList<String>(
        [
            "24.25.231.12",
            "229.35.159.6",
            "248.85.24.92",
            "2001:0000:1234:0000:0000:C1C0:ABCD:0876",
            "3ffe:0b00:0000:0000:0001:0000:0000:000a",
            "FF02:0000:0000:0000:0000:0000:0000:0001"
        ]
    )
    let invalidIpAddresses = ArrayList<String>(
        [
            "154.123.441.123",
            "201.543.23.11",
            "231.54.11.987",
            "11112222:3333:4444:5555:6666:7777:8888",
            "1111:22223333:4444:5555:6666:7777:8888",
            "1111:2222:33334444:5555:6666:7777:8888"
        ]
    )

    public override func runIteration(): Unit {
        let validator = InetAddressValidator.getInstance()
        for (ip in validIpAddresses) {
            if (!validator.isValid(ip)) {
                throw IllegalStateException("Expected IPv4 address ${ip} to be valid")
            }
        }
        for (ip in invalidIpAddresses) {
            if (validator.isValid(ip)) {
                throw IllegalStateException("Expected IPv4 address ${ip} to be invalid")
            }
        }
    }
}
