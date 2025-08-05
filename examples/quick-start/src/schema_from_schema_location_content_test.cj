package json_schema_validator_quick_start

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase

@Test
public class SchemaFromSchemaLocationContentTest {
    @TestCase
    public func validateSchemaFromSchemaLocationContent(): Unit {
        // Arrange & Act
        let validationMessages = schemaFromSchemaLocationContent()

        // Assert
        @Expect(validationMessages.size, 1)
    }
}
