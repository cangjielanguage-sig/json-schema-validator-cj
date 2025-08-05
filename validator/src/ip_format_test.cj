package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.collection.forEach

@Test
public class IPFormatTest {

    private static let IPV4_FORMAT_NAME = "ipv4"

    /**
     * Find the IPv4 format in Formats.DEFAULT by name
     */
    private func findIpv4Format(): ?PatternFormat {
        for (format in Formats.DEFAULT) {
            if (format.getName() == IPV4_FORMAT_NAME) {
                // Cast to PatternFormat since we know it's a pattern format
                return format as PatternFormat
            }
        }
        return Option<PatternFormat>.None
    }

    /**
     * Test valid IPv4 address formats
     */
    @TestCase
    public func testValidIpv4Addresses(): Unit {
        let ipv4Format = findIpv4Format()
        if (let Some(format) <- ipv4Format) {
            let executionContext = ExecutionContext()

            // Standard IPv4 addresses
            @Assert(format.matches(executionContext, "192.168.1.1"), true)
            @Assert(format.matches(executionContext, "10.0.0.1"), true)
            @Assert(format.matches(executionContext, "172.16.0.1"), true)
            @Assert(format.matches(executionContext, "127.0.0.1"), true)
            @Assert(format.matches(executionContext, "0.0.0.0"), true)
            @Assert(format.matches(executionContext, "255.255.255.255"), true)

            // Edge cases for each octet
            @Assert(format.matches(executionContext, "0.0.0.0"), true) // All zeros
            @Assert(format.matches(executionContext, "255.255.255.255"), true) // All 255s
            @Assert(format.matches(executionContext, "1.1.1.1"), true) // All ones
            @Assert(format.matches(executionContext, "254.254.254.254"), true) // All 254s

            // Single digit octets
            @Assert(format.matches(executionContext, "1.2.3.4"), true)
            @Assert(format.matches(executionContext, "5.6.7.8"), true)
            @Assert(format.matches(executionContext, "9.0.1.2"), true)

            // Double digit octets
            @Assert(format.matches(executionContext, "10.20.30.40"), true)
            @Assert(format.matches(executionContext, "11.22.33.44"), true)
            @Assert(format.matches(executionContext, "99.88.77.66"), true)

            // Triple digit octets
            @Assert(format.matches(executionContext, "100.200.150.250"), true)
            @Assert(format.matches(executionContext, "101.201.151.251"), true)
            @Assert(format.matches(executionContext, "199.199.199.199"), true)

            // Mixed digit lengths
            @Assert(format.matches(executionContext, "1.20.200.255"), true)
            @Assert(format.matches(executionContext, "10.2.150.5"), true)
            @Assert(format.matches(executionContext, "100.20.3.250"), true)
            @Assert(format.matches(executionContext, "255.1.100.0"), true)

            // Common network addresses
            @Assert(format.matches(executionContext, "192.168.0.1"), true)
            @Assert(format.matches(executionContext, "192.168.1.100"), true)
            @Assert(format.matches(executionContext, "10.0.0.1"), true)
            @Assert(format.matches(executionContext, "10.0.1.1"), true)
            @Assert(format.matches(executionContext, "172.16.0.1"), true)
            @Assert(format.matches(executionContext, "172.16.1.1"), true)
            @Assert(format.matches(executionContext, "172.20.0.1"), true)
            @Assert(format.matches(executionContext, "172.31.0.1"), true)

            // Loopback addresses
            @Assert(format.matches(executionContext, "127.0.0.1"), true)
            @Assert(format.matches(executionContext, "127.0.0.2"), true)
            @Assert(format.matches(executionContext, "127.1.0.1"), true)
            @Assert(format.matches(executionContext, "127.255.255.255"), true)

            // Broadcast addresses
            @Assert(format.matches(executionContext, "255.255.255.255"), true)
            @Assert(format.matches(executionContext, "192.168.1.255"), true)
            @Assert(format.matches(executionContext, "10.0.0.255"), true)

            // Gateway addresses
            @Assert(format.matches(executionContext, "192.168.1.1"), true)
            @Assert(format.matches(executionContext, "10.0.0.1"), true)
            @Assert(format.matches(executionContext, "172.16.0.1"), true)
        }
    }

    /**
     * Test invalid IPv4 address formats
     */
    @TestCase
    public func testInvalidIpv4Addresses(): Unit {
        let ipv4Format = findIpv4Format()
        if (let Some(format) <- ipv4Format) {
            let executionContext = ExecutionContext()

            // Invalid octet values (greater than 255)
            @Assert(format.matches(executionContext, "256.1.2.3"), false)
            @Assert(format.matches(executionContext, "1.256.2.3"), false)
            @Assert(format.matches(executionContext, "1.2.256.3"), false)
            @Assert(format.matches(executionContext, "1.2.3.256"), false)
            @Assert(format.matches(executionContext, "300.1.2.3"), false)
            @Assert(format.matches(executionContext, "999.1.2.3"), false)
            @Assert(format.matches(executionContext, "1000.1.2.3"), false)

            // Leading zeros (not allowed in IPv4)
            @Assert(format.matches(executionContext, "01.1.2.3"), false)
            @Assert(format.matches(executionContext, "1.02.2.3"), false)
            @Assert(format.matches(executionContext, "1.2.03.3"), false)
            @Assert(format.matches(executionContext, "1.2.3.04"), false)
            @Assert(format.matches(executionContext, "001.1.2.3"), false)
            @Assert(format.matches(executionContext, "1.002.2.3"), false)
            @Assert(format.matches(executionContext, "1.2.003.3"), false)
            @Assert(format.matches(executionContext, "1.2.3.004"), false)

            // Missing dots
            @Assert(format.matches(executionContext, "19216811"), false)
            @Assert(format.matches(executionContext, "192.16811"), false)
            @Assert(format.matches(executionContext, "192168.1.1"), false)
            @Assert(format.matches(executionContext, "192.1681.1"), false)

            // Too many dots
            @Assert(format.matches(executionContext, "192.168.1.1.1"), false)
            @Assert(format.matches(executionContext, "192.168.1.1.1.1"), false)
            @Assert(format.matches(executionContext, "192..168.1.1"), false)
            @Assert(format.matches(executionContext, "192.168..1.1"), false)
            @Assert(format.matches(executionContext, "192.168.1..1"), false)

            // Consecutive dots
            @Assert(format.matches(executionContext, "192..168.1.1"), false)
            @Assert(format.matches(executionContext, "192.168..1.1"), false)
            @Assert(format.matches(executionContext, "192.168.1..1"), false)
            @Assert(format.matches(executionContext, "192.168.1.1."), false)
            @Assert(format.matches(executionContext, ".192.168.1.1"), false)

            // Empty octets
            @Assert(format.matches(executionContext, ".1.2.3"), false)
            @Assert(format.matches(executionContext, "1..2.3"), false)
            @Assert(format.matches(executionContext, "1.2..3"), false)
            @Assert(format.matches(executionContext, "1.2.3."), false)
            @Assert(format.matches(executionContext, "1.2.3.."), false)

            // Non-numeric characters
            @Assert(format.matches(executionContext, "192.168.1.a"), false)
            @Assert(format.matches(executionContext, "192.168.a.1"), false)
            @Assert(format.matches(executionContext, "192.a.1.1"), false)
            @Assert(format.matches(executionContext, "a.168.1.1"), false)
            @Assert(format.matches(executionContext, "192.168.1.@"), false)
            @Assert(format.matches(executionContext, "192.168.1.#"), false)
            @Assert(format.matches(executionContext, "192.168.1.$"), false)
            @Assert(format.matches(executionContext, "192.168.1.%"), false)

            // Mixed alphanumeric
            @Assert(format.matches(executionContext, "192.168.1.1a"), false)
            @Assert(format.matches(executionContext, "192.168.1a.1"), false)
            @Assert(format.matches(executionContext, "192.168a.1.1"), false)
            @Assert(format.matches(executionContext, "192a.168.1.1"), false)

            // Spaces
            @Assert(format.matches(executionContext, "192.168.1.1 "), false)
            @Assert(format.matches(executionContext, " 192.168.1.1"), false)
            @Assert(format.matches(executionContext, "192. 168.1.1"), false)
            @Assert(format.matches(executionContext, "192 .168.1.1"), false)
            @Assert(format.matches(executionContext, "192. 168.1.1"), false)
            @Assert(format.matches(executionContext, "192.168 .1.1"), false)
            @Assert(format.matches(executionContext, "192.168. 1.1"), false)
            @Assert(format.matches(executionContext, "192.168.1 .1"), false)
            @Assert(format.matches(executionContext, "192.168.1. 1"), false)
            @Assert(format.matches(executionContext, "192.168.1.1 "), false)

            // Empty string
            @Assert(format.matches(executionContext, ""), false)

            // Null value
            @Assert(format.matches(executionContext, Option<String>.None), false)

            // With netmask
            @Assert(format.matches(executionContext, "192.168.1.1/24"), false)

            // Too short
            @Assert(format.matches(executionContext, "192.168.1"), false)
            @Assert(format.matches(executionContext, "192.168"), false)
            @Assert(format.matches(executionContext, "192"), false)

            // Too long
            @Assert(format.matches(executionContext, "192.168.1.1.1"), false)
            @Assert(format.matches(executionContext, "192.168.1.1.1.1"), false)

            // Wrong format entirely
            @Assert(format.matches(executionContext, "not-an-ip"), false)
            @Assert(format.matches(executionContext, "192168001"), false)
            @Assert(format.matches(executionContext, "192-168-1-1"), false)
            @Assert(format.matches(executionContext, "192:168:1:1"), false)
            @Assert(format.matches(executionContext, "192/168/1/1"), false)

            // IPv6 addresses (should not match IPv4 pattern)
            @Assert(format.matches(executionContext, "2001:db8::1"), false)
            @Assert(format.matches(executionContext, "::1"), false)
            @Assert(format.matches(executionContext, "2001:db8:0:0:0:0:0:1"), false)
            @Assert(format.matches(executionContext, "2001:db8::1:2:3:4"), false)

            // Hostnames (should not match IPv4 pattern)
            @Assert(format.matches(executionContext, "localhost"), false)
            @Assert(format.matches(executionContext, "example.com"), false)
            @Assert(format.matches(executionContext, "192.168.1.1.com"), false)
            @Assert(format.matches(executionContext, "www.example.com"), false)
        }
    }

    /**
     * Test IPv4 format metadata
     */
    @TestCase
    public func testIpv4FormatMetadata(): Unit {
        let ipv4Format = findIpv4Format()
        @Assert(ipv4Format.isSome(), true)
        
        if (let Some(format) <- ipv4Format) {
            // Test format name
            @Assert(format.getName(), IPV4_FORMAT_NAME)

            // Test message key
            @Assert(format.getMessageKey(), "format.ipv4")

            // Test error message description (should contain the regex pattern)
            let description = format.getErrorMessageDescription()
            @Assert(description.contains("25[0-5]"), true)
            @Assert(description.contains("2[0-4][0-9]"), true)
            @Assert(description.contains("1[0-9][0-9]"), true)
        }
    }

    /**
     * Test edge cases and boundary conditions
     */
    @TestCase
    public func testEdgeCases(): Unit {
        let ipv4Format = findIpv4Format()
        
        if (let Some(format) <- ipv4Format) {
            let executionContext = ExecutionContext()

            // All zeros
            @Assert(format.matches(executionContext, "0.0.0.0"), true)

            // All 255s
            @Assert(format.matches(executionContext, "255.255.255.255"), true)

            // All ones
            @Assert(format.matches(executionContext, "1.1.1.1"), true)

            // All 254s
            @Assert(format.matches(executionContext, "254.254.254.254"), true)

            // Alternating patterns
            @Assert(format.matches(executionContext, "1.0.1.0"), true)
            @Assert(format.matches(executionContext, "0.1.0.1"), true)
            @Assert(format.matches(executionContext, "255.0.255.0"), true)
            @Assert(format.matches(executionContext, "0.255.0.255"), true)

            // Boundary values for each octet
            @Assert(format.matches(executionContext, "0.0.0.0"), true) // Minimum
            @Assert(format.matches(executionContext, "255.255.255.255"), true) // Maximum
            @Assert(format.matches(executionContext, "1.1.1.1"), true) // Minimum non-zero
            @Assert(format.matches(executionContext, "254.254.254.254"), true) // Maximum non-255

            // Single digit variations
            @Assert(format.matches(executionContext, "1.2.3.4"), true)
            @Assert(format.matches(executionContext, "5.6.7.8"), true)
            @Assert(format.matches(executionContext, "9.0.1.2"), true)

            // Double digit variations
            @Assert(format.matches(executionContext, "10.20.30.40"), true)
            @Assert(format.matches(executionContext, "11.22.33.44"), true)
            @Assert(format.matches(executionContext, "99.88.77.66"), true)

            // Triple digit variations
            @Assert(format.matches(executionContext, "100.200.150.250"), true)
            @Assert(format.matches(executionContext, "101.201.151.251"), true)
            @Assert(format.matches(executionContext, "199.199.199.199"), true)
        }
    }

    /**
     * Test specific IPv4 address ranges
     */
    @TestCase
    public func testIpv4AddressRanges(): Unit {
        let ipv4Format = findIpv4Format()
        
        if (let Some(format) <- ipv4Format) {
            let executionContext = ExecutionContext()

            // Private network ranges
            // 10.0.0.0/8
            @Assert(format.matches(executionContext, "10.0.0.1"), true)
            @Assert(format.matches(executionContext, "10.255.255.254"), true)
            @Assert(format.matches(executionContext, "10.128.64.32"), true)

            // 172.16.0.0/12
            @Assert(format.matches(executionContext, "172.16.0.1"), true)
            @Assert(format.matches(executionContext, "172.31.255.254"), true)
            @Assert(format.matches(executionContext, "172.20.128.64"), true)

            // 192.168.0.0/16
            @Assert(format.matches(executionContext, "192.168.0.1"), true)
            @Assert(format.matches(executionContext, "192.168.255.254"), true)
            @Assert(format.matches(executionContext, "192.168.128.64"), true)

            // Loopback range 127.0.0.0/8
            @Assert(format.matches(executionContext, "127.0.0.1"), true)
            @Assert(format.matches(executionContext, "127.255.255.254"), true)
            @Assert(format.matches(executionContext, "127.128.64.32"), true)

            // Link-local range 169.254.0.0/16
            @Assert(format.matches(executionContext, "169.254.0.1"), true)
            @Assert(format.matches(executionContext, "169.254.255.254"), true)
            @Assert(format.matches(executionContext, "169.254.128.64"), true)

            // Public ranges
            @Assert(format.matches(executionContext, "8.8.8.8"), true) // Google DNS
            @Assert(format.matches(executionContext, "1.1.1.1"), true) // Cloudflare DNS
            @Assert(format.matches(executionContext, "208.67.222.222"), true) // OpenDNS
        }
    }

    /**
     * Test invalid boundary conditions
     */
    @TestCase
    public func testInvalidBoundaryConditions(): Unit {
        let ipv4Format = findIpv4Format()
        
        if (let Some(format) <- ipv4Format) {
            let executionContext = ExecutionContext()

            // Values just outside valid range
            @Assert(format.matches(executionContext, "256.1.2.3"), false) // 256 > 255
            @Assert(format.matches(executionContext, "1.256.2.3"), false)
            @Assert(format.matches(executionContext, "1.2.256.3"), false)
            @Assert(format.matches(executionContext, "1.2.3.256"), false)

            // Leading zeros (not allowed in IPv4)
            @Assert(format.matches(executionContext, "01.1.2.3"), false)
            @Assert(format.matches(executionContext, "1.02.2.3"), false)
            @Assert(format.matches(executionContext, "1.2.03.3"), false)
            @Assert(format.matches(executionContext, "1.2.3.04"), false)
            @Assert(format.matches(executionContext, "001.1.2.3"), false)
            @Assert(format.matches(executionContext, "1.002.2.3"), false)
            @Assert(format.matches(executionContext, "1.2.003.3"), false)
            @Assert(format.matches(executionContext, "1.2.3.004"), false)

            // Values that would be valid if leading zeros were allowed
            @Assert(format.matches(executionContext, "01.01.01.01"), false)
            @Assert(format.matches(executionContext, "001.001.001.001"), false)
            @Assert(format.matches(executionContext, "0001.0001.0001.0001"), false)
        }
    }
} 