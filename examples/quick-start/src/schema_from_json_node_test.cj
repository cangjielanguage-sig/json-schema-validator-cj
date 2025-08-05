package json_schema_validator_quick_start

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase

@Test
public class SchemaFromJsonNodeTest {
    @TestCase
    public func validateSchemaFromJsonNode(): Unit {
        // Arrange & Act
        let validationMessages = schemaFromJsonNode()

        // Assert
        @Expect(validationMessages.size, 1)
    }
}
