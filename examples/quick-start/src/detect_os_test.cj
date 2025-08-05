package json_schema_validator_quick_start

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import jsonschemavalidator.DomainValidator

@Test
public class DetectOsTest {
    @TestCase
    public static func detectOsTest(): Unit {
        let os = detectOs()
        @Expect(os != OperatingSystem.UNKNOWN, true)
    }
}
