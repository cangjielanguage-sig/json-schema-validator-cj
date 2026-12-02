package jsonschemavalidator

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.fail
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import std.collection.collectArray
import std.collection.ArrayList
import std.collection.map

@Test
public class PatternFormatUuidTest {
    // cjlint-ignore -start !G.OTH.02
    private static const UUID_FORMAT_NAME = "uuid"

    /**
     * Find the UUID format in Formats.DEFAULT by name
     */
    private func findUuidFormat(): ?PatternFormat {
        for (format in Formats.DEFAULT) {
            if (format.getName() == UUID_FORMAT_NAME) {
                // Cast to PatternFormat since we know it's a pattern format
                return format as PatternFormat
            }
        }
        return Option<PatternFormat>.None
    }

    /**
     * Test valid UUID formats
     */
    @TestCase
    public func testValidUuids(): Unit {
        let uuidFormat = findUuidFormat()
        if (let Some(format) <- uuidFormat) {
            let executionContext = ExecutionContext()

            // Standard UUID v4 format (random)
            @Assert(format.matches(executionContext, "123e4567-e89b-12d3-a456-426614174000"), true)
            @Assert(format.matches(executionContext, "550e8400-e29b-41d4-a716-446655440000"), true)
            @Assert(format.matches(executionContext, "6ba7b810-9dad-11d1-80b4-00c04fd430c8"), true)
            @Assert(format.matches(executionContext, "6ba7b811-9dad-11d1-80b4-00c04fd430c8"), true)
            @Assert(format.matches(executionContext, "6ba7b812-9dad-11d1-80b4-00c04fd430c8"), true)

            // UUID v1 format (time-based)
            @Assert(format.matches(executionContext, "a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11"), true)
            @Assert(format.matches(executionContext, "b0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11"), true)

            // UUID v3 format (name-based with MD5)
            @Assert(format.matches(executionContext, "6ba7b810-9dad-11d1-80b4-00c04fd430c8"), true)

            // UUID v4 format (random) - all lowercase
            @Assert(format.matches(executionContext, "123e4567-e89b-12d3-a456-426614174000"), true)

            // UUID v4 format (random) - mixed case
            @Assert(format.matches(executionContext, "123E4567-E89B-12D3-A456-426614174000"), true)
            @Assert(format.matches(executionContext, "123e4567-E89b-12d3-a456-426614174000"), true)

            // UUID v5 format (name-based with SHA-1)
            @Assert(format.matches(executionContext, "6ba7b810-9dad-11d1-80b4-00c04fd430c8"), true)

            // Nil UUID
            @Assert(format.matches(executionContext, "00000000-0000-0000-0000-000000000000"), true)

            // All F's UUID
            @Assert(format.matches(executionContext, "ffffffff-ffff-ffff-ffff-ffffffffffff"), true)

            // Edge cases with different hex combinations
            @Assert(format.matches(executionContext, "01234567-89ab-cdef-0123-456789abcdef"), true)
            @Assert(format.matches(executionContext, "fedcba98-7654-3210-fedc-ba9876543210"), true)
        }
    }

    /**
     * Test invalid UUID formats
     */
    @TestCase
    public func testInvalidUuids(): Unit {
        let uuidFormat = findUuidFormat()
        if (let Some(format) <- uuidFormat) {
            let executionContext = ExecutionContext()
            for (s in [
                    "123e4567e89b12d3a456426614174000",
                    "123e4567-e89b12d3-a456426614174000",
                    "123e4567-e89b-12d3a456-426614174000"
                ]) {
                @Assert(format.matches(executionContext, s), false)
            }

            @Assert(format.matches(executionContext, Option<String>.None), false)
        }
    }

    @TestCase
    public func testInvalidUuidsWrongHyphenCount(): Unit {
        let uuidFormat = findUuidFormat()
        if (let Some(format) <- uuidFormat) {
            let executionContext = ExecutionContext()
            for (s in [
                    "123e4567-e89b-12d3-a456-4266-14174000",
                    "123e4567-e89b-12d3-a456426614174000"
                ]) {
                @Assert(format.matches(executionContext, s), false)
            }
        }
    }

    @TestCase
    public func testInvalidUuidsWrongHyphenPositions(): Unit {
        let uuidFormat = findUuidFormat()
        if (let Some(format) <- uuidFormat) {
            let executionContext = ExecutionContext()
            for (s in [
                    "123e-4567-e89b-12d3-a456426614174000",
                    "123e4567-e89b-12d3-a456-426614174-000"
                ]) {
                @Assert(format.matches(executionContext, s), false)
            }
        }
    }

    @TestCase
    public func testInvalidUuidsWrongSegments(): Unit {
        let uuidFormat = findUuidFormat()
        if (let Some(format) <- uuidFormat) {
            let executionContext = ExecutionContext()
            let wrongSegments = [
                "123e456-e89b-12d3-a456-426614174000",
                "123e45678-e89b-12d3-a456-426614174000",
                "123e4567-e89-12d3-a456-426614174000",
                "123e4567-e89b1-12d3-a456-426614174000",
                "123e4567-e89b-12d-a456-426614174000",
                "123e4567-e89b-12d34-a456-426614174000",
                "123e4567-e89b-12d3-a45-426614174000",
                "123e4567-e89b-12d3-a4567-426614174000",
                "123e4567-e89b-12d3-a456-42661417400",
                "123e4567-e89b-12d3-a456-4266141740000"
            ]
            for (s in wrongSegments) {
                @Assert(format.matches(executionContext, s), false)
            }
        }
    }

    @TestCase
    public func testInvalidUuidsNonHex(): Unit {
        let uuidFormat = findUuidFormat()
        if (let Some(format) <- uuidFormat) {
            let executionContext = ExecutionContext()
            for (s in [
                    "g",
                    "h",
                    "i",
                    "j",
                    "k",
                    "l",
                    "m",
                    "n",
                    "o",
                    "p",
                    "q",
                    "r",
                    "s",
                    "t",
                    "u",
                    "v",
                    "w",
                    "x",
                    "y",
                    "z"
                ]) {
                @Assert(format.matches(executionContext, "123e4567-e89b-12d3-a456-42661417400${s}"), false)
            }
        }
    }

    @TestCase
    public func testInvalidUuidsSpecialsAndSpacesAndOthers(): Unit {
        let uuidFormat = findUuidFormat()
        if (let Some(format) <- uuidFormat) {
            let executionContext = ExecutionContext()
            let specials = ArrayList<String>()
            for (ch in ["!", "@", "#", "$", "%", "^", "&", "*", "(", ")"]) {
                specials.add("123e4567-e89b-12d3-a456-42661417400" + ch)
            }
            let spaces = [
                "123e4567-e89b-12d3-a456-42661417400 ",
                " 123e4567-e89b-12d3-a456-426614174000",
                "123e4567-e89b-12d3-a456-42661417400 0"
            ]
            let others = ["", "not-a-uuid", "1234567890", "abcdefgh-ijkl-mnop-qrst-uvwxyz123456"]
            for (s in specials) {
                @Assert(format.matches(executionContext, s), false)
            }
            for (s in spaces) {
                @Assert(format.matches(executionContext, s), false)
            }
            for (s in others) {
                @Assert(format.matches(executionContext, s), false)
            }
        }
    }

    /**
     * Test UUID format metadata
     */
    @TestCase
    public func testUuidFormatMetadata(): Unit {
        let uuidFormat = findUuidFormat()
        @Assert(uuidFormat.isSome(), true)

        if (let Some(format) <- uuidFormat) {
            // Test format name
            @Assert(format.getName(), UUID_FORMAT_NAME)

            // Test message key
            @Assert(format.getMessageKey(), "format.uuid")

            // Test error message description (should contain the regex pattern)
            let description = format.getErrorMessageDescription()
            @Assert(description.contains("xdigit"), true)
        }
    }

    /**
     * Test UUID version-specific patterns
     */
    @TestCase
    public func testUuidVersions(): Unit {
        let uuidFormat = findUuidFormat()
        @Assert(uuidFormat.isSome(), true)

        if (let Some(format) <- uuidFormat) {
            let executionContext = ExecutionContext()

            // UUID v1 (time-based) - version 1, variant 1
            @Assert(format.matches(executionContext, "6ba7b810-9dad-11d1-80b4-00c04fd430c8"), true)

            // UUID v3 (name-based with MD5) - version 3, variant 1
            @Assert(format.matches(executionContext, "6ba7b810-9dad-31d1-80b4-00c04fd430c8"), true)

            // UUID v4 (random) - version 4, variant 1
            @Assert(format.matches(executionContext, "550e8400-e29b-41d4-a716-446655440000"), true)

            // UUID v5 (name-based with SHA-1) - version 5, variant 1
            @Assert(format.matches(executionContext, "6ba7b810-9dad-51d1-80b4-00c04fd430c8"), true)

            // UUID v6 (time-ordered) - version 6, variant 1
            @Assert(format.matches(executionContext, "6ba7b810-9dad-61d1-80b4-00c04fd430c8"), true)

            // UUID v7 (time-ordered) - version 7, variant 1
            @Assert(format.matches(executionContext, "6ba7b810-9dad-71d1-80b4-00c04fd430c8"), true)

            // UUID v8 (custom) - version 8, variant 1
            @Assert(format.matches(executionContext, "6ba7b810-9dad-81d1-80b4-00c04fd430c8"), true)
        }
    }

    /**
     * Test edge cases and boundary conditions
     */
    @TestCase
    public func testEdgeCases(): Unit {
        let uuidFormat = findUuidFormat()

        if (let Some(format) <- uuidFormat) {
            let executionContext = ExecutionContext()

            // All zeros
            @Assert(format.matches(executionContext, "00000000-0000-0000-0000-000000000000"), true)

            // All ones
            @Assert(format.matches(executionContext, "11111111-1111-1111-1111-111111111111"), true)

            // All F's
            @Assert(format.matches(executionContext, "ffffffff-ffff-ffff-ffff-ffffffffffff"), true)

            // All A's
            @Assert(format.matches(executionContext, "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa"), true)

            // All 9's
            @Assert(format.matches(executionContext, "99999999-9999-9999-9999-999999999999"), true)

            // Alternating patterns
            @Assert(format.matches(executionContext, "01010101-0101-0101-0101-010101010101"), true)
            @Assert(format.matches(executionContext, "f0f0f0f0-f0f0-f0f0-f0f0-f0f0f0f0f0f0"), true)
            @Assert(format.matches(executionContext, "a5a5a5a5-a5a5-a5a5-a5a5-a5a5a5a5a5a5"), true)
        }
    }
    // cjlint-ignore -end !G.OTH.02
}
