package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Fail
import std.collection.Set
import std.collection.HashSet
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonString
import stdxlocal.encoding.json.JsonObject

@Test
public class ReadOnlyValidatorTest {
    @TestCase
    public func testReadOnlyValidatorWhenConfigReadOnlyTrue(): Unit {
        // Create config with readOnly = true
        let config = SchemaValidatorsConfig.builder().readOnly(true).build()
        let metaSchema = JsonMetaSchemaBuilder(SchemaId.V7).build()
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        // Create validator manually
        let schemaLocation = SchemaLocation.of("test.json", "#/properties/firstName")
        let evaluationPath = JsonNodePath.fromString("/properties/firstName", PathType.JsonPointer)
        let schemaNode = JsonValue.fromStr("{\"readOnly\": true}")

        let validator = ReadOnlyValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.READ_ONLY),
            schemaLocation,
            evaluationPath,
            schemaNode,
            Option<JsonSchema>.None,
            validationContext
        )

        // Test validation
        let executionContext = ExecutionContext()
        let instanceNode = JsonValue.fromStr("\"John\"")
        let rootNode = JsonValue.fromStr("{\"firstName\": \"John\"}")
        let instanceLocation = JsonNodePath.fromString("/firstName", PathType.JsonPointer)

        validator.validate(executionContext, instanceNode, rootNode, instanceLocation)
        let errors = executionContext.getValidationErrors()

        // Should have errors because readOnly config = true
        @Assert(errors.isEmpty(), false)
        @Assert(errors.size, 1)
    }

    @TestCase
    public func testReadOnlyValidatorWhenConfigReadOnlyFalse(): Unit {
        // Create config with readOnly = false
        let config = SchemaValidatorsConfig.builder().readOnly(false).build()
        let metaSchema = JsonMetaSchemaBuilder(SchemaId.V7).build()
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        // Create validator manually
        let schemaLocation = SchemaLocation.of("test.json", "#/properties/firstName")
        let evaluationPath = JsonNodePath.fromString("/properties/firstName", PathType.JsonPointer)
        let schemaNode = JsonValue.fromStr("{\"readOnly\": true}")

        let validator = ReadOnlyValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.READ_ONLY),
            schemaLocation,
            evaluationPath,
            schemaNode,
            Option<JsonSchema>.None,
            validationContext
        )

        // Test validation
        let executionContext = ExecutionContext()
        let instanceNode = JsonValue.fromStr("\"John\"")
        let rootNode = JsonValue.fromStr("{\"firstName\": \"John\"}")
        let instanceLocation = JsonNodePath.fromString("/firstName", PathType.JsonPointer)

        validator.validate(executionContext, instanceNode, rootNode, instanceLocation)
        let errors = executionContext.getValidationErrors()

        // Should NOT have errors because readOnly config = false
        @Assert(errors.isEmpty(), true)
    }
}
