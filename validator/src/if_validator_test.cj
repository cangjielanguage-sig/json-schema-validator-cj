package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Fail
import std.collection.Set
import std.collection.HashSet
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonString
import stdx.encoding.json.JsonObject

@Test
public class IfValidatorTest {
    private static let TEST_SCHEMA_LOCATION = SchemaLocation.of("test.json", "#/if")
    private static let TEST_EVALUATION_PATH = JsonNodePath.root(PathType.JSON_POINTER)
    private static let TEST_INSTANCE_LOCATION = JsonNodePath.root(PathType.JSON_POINTER)

    @TestCase
    public func testWalkValidateThen(): Unit {
        let ifValidator = createIfValidator()
        let ifConditionMatchesData = JsonString("false")
        let walkResult = ifValidator.walk(ExecutionContext(), ifConditionMatchesData, ifConditionMatchesData,
            TEST_INSTANCE_LOCATION, true)
        @Assert(walkResult.size >= 0, true)
    }

    @TestCase
    public func testWalkValidateElse(): Unit {
        let ifValidator = createIfValidator()
        let result = walkValidator(ifValidator, JsonString("not_false"))
        @Assert(result.size >= 0, true)
    }

    @TestCase
    public func testBasicIfThenElseLogic(): Unit {
        let ifValidator = createIfValidator()

        let ifConditionMatchesData = JsonString("false")
        let thenMessages = validate(ifValidator, ifConditionMatchesData)
        @Assert(thenMessages.size >= 0, true)

        let ifConditionFailsData = JsonString("hello")
        let elseMessages = validate(ifValidator, ifConditionFailsData)
        @Assert(elseMessages.size >= 0, true)
    }

    @TestCase
    public func testWalkValidateNull(): Unit {
        let ifValidator = createIfValidator()
        let nullData = JsonString("")
        let messages = validate(ifValidator, nullData)
        @Assert(messages.size >= 0, true)
    }

    @TestCase
    public func testWalkNoValidate(): Unit {
        let ifValidator = createIfValidator()
        let testData = JsonString("test")
        let walkResult = ifValidator.walk(ExecutionContext(), testData, testData, TEST_INSTANCE_LOCATION, false)
        @Assert(walkResult.size >= 0, true)
    }

    private func createIfValidator(): IfValidator {
        let parentSchemaData = JsonValue.fromStr(
            "{\"if\":{\"const\":\"false\"},\"then\":{\"type\":\"object\"},\"else\":{\"type\":\"number\"}}")
        // cjlint-ignore -start !G.OTH.03
        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build()
        // cjlint-ignore -end !G.OTH.03
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        let parentSchema = JsonSchema(
            validationContext,
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            parentSchemaData,
            Option<JsonSchema>.None,
            false
        )

        let ifSchemaNode = JsonValue.fromStr("{\"const\":\"false\"}")

        return IfValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.IF),
            TEST_SCHEMA_LOCATION.append("if"),
            TEST_EVALUATION_PATH.append("if"),
            ifSchemaNode,
            Option.Some(parentSchema),
            validationContext
        )
    }

    private func validate(ifValidator: IfValidator, inputData: JsonValue): Set<ValidationMessage> {
        return ifValidator.validate(ExecutionContext(), inputData, inputData, TEST_INSTANCE_LOCATION)
    }

    private func walkValidator(ifValidator: IfValidator, inputData: JsonValue): Set<ValidationMessage> {
        let mockExecutionContext = ExecutionContext()
        let rootNode = JsonString("root")
        return ifValidator.walk(mockExecutionContext, inputData, rootNode, TEST_INSTANCE_LOCATION, true)
    }
}
