package jsonschemavalidator

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import stdxlocal.encoding.json.JsonValue

@Test
public class UnionTypeValidatorTest {
    private static let SCHEMA_LOC = SchemaLocation.of("urn:test:schema", "/type")
    private static let EVAL_PATH = JsonNodePath.fromString("/type", PathType.JsonPointer)

    private func buildValidationContext(): ValidationContext {
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let cfg = SchemaValidatorsConfig.builder().build()
        let meta = JsonMetaSchema.getV202012()
        return ValidationContext(meta, factory, cfg)
    }

    @TestCase
    public func preloadJsonSchemaCoversBranch(): Unit {
        let vc = buildValidationContext()
        let schemaNode = JsonValue.fromStr(##"[
  "string",
  { "type": "integer" }
]"##)
        let validator = UnionTypeValidator.NEW_INSTANCE(SCHEMA_LOC, EVAL_PATH, schemaNode, Option<JsonSchema>.None, vc)

        validator.preloadJsonSchema()
        @Assert("type", validator.getKeyword())
    }
}
