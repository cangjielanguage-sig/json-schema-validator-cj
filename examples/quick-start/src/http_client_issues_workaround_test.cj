package json_schema_validator_quick_start

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase

@Test
public class HttpClientIssuesWorkaroundTest {
    @TestCase
    public func validateValidGeoDocument(): Unit {
        // Arrange & Act
        let validationMessages = validGeoDocument()

        // Assert
        @Expect(validationMessages.size, 0)
    }

    @TestCase
    public func validateInvalidGeoDocument(): Unit {
        // Arrange & Act
        let validationMessages = invalidGeoDocument()

        // Assert
        @Expect(validationMessages.size, 1)
    }
}
