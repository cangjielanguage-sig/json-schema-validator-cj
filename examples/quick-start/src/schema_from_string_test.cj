package json_schema_validator_quick_start

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase

@Test
public class SchemaFromStringTest {
    @TestCase
    public func validateSchemaFromString(): Unit {
        // Arrange & Act
        let validationMessages = schemaFromString()

        // Assert
        @Expect(validationMessages.size, 1)
    }
}
