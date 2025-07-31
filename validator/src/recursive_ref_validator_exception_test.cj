package jsonschemavalidator

import std.unittest.AssertException
import std.unittest.AssertIntermediateException
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertCaughtUnexpectedE
import std.unittest.assertEqual
import std.unittest.fail
import std.unittest.testmacro.AssertThrows
import std.unittest.testmacro.Fail
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonString
import stdx.encoding.json.JsonObject

@Test
public class RecursiveRefValidatorExceptionTest {
    @TestCase
    public func testInvalidRecursiveReference(): Unit {
        let invalidSchemaJson = "{ \"$recursiveRef\": \"invalid\" }"
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let jsonSchema = jsonSchemaFactory.getSchema(invalidSchemaJson)
        let schemaNode = jsonSchema.getSchemaNode()
        let validationContext = ValidationContext(
            jsonSchema.getValidationContext().getMetaSchema(),
            jsonSchemaFactory,
            Option<SchemaValidatorsConfig>.None
        )

        @AssertThrows[JsonSchemaException]({
            let validator = RecursiveRefValidator.newInstance(
                SchemaLocation.of(""),
                JsonNodePath.root(PathType.JSON_POINTER),
                schemaNode,
                JsonSchema(
                    validationContext,
                    SchemaLocation.of("test"),
                    JsonNodePath.root(PathType.JSON_POINTER),
                    schemaNode,
                    Option.None,
                    false
                ),
                validationContext
            )
        })
    }
}
