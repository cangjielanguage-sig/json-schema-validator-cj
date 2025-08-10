package jsonschemavalidator

import std.collection.Set
import std.collection.HashSet
import std.math.numeric.Decimal
import std.unittest.AssertException
import std.unittest.AssertIntermediateException
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.assertCaughtUnexpectedE
import std.unittest.fail
import std.unittest.testmacro.Assert
import std.unittest.testmacro.AssertThrows
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonInt
import stdx.encoding.json.JsonFloat
import stdx.encoding.json.JsonObject
import std.core.Ordering

@Test
public class BaseNumericValidatorTest {
    private static let LOC = SchemaLocation.of("test.json", "#/minimum")
    private static let PATH = JsonNodePath.fromString("/minimum", PathType.JSON_POINTER)

    private func vc(): ValidationContext {
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let cfg = SchemaValidatorsConfig.builder().build()
        ValidationContext(JsonMetaSchema.getV202012(), factory, cfg)
    }

    @TestCase
    public func thresholdsFromInt(): Unit {
        let validator = TestNumericValidator(LOC, PATH, JsonInt(5), Option<JsonSchema>.None, vc())
        let d = validator.getThreshold()
        @Assert(Decimal(5), d)
    }

    @TestCase
    public func thresholdsFromFloat(): Unit {
        let validator = TestNumericValidator(LOC, PATH, JsonFloat(5.5f64), Option<JsonSchema>.None, vc())
        let d = validator.getThreshold()
        @Assert(Decimal(5.5f64), d)
    }

    @TestCase
    public func thresholdsFromString(): Unit {
        let validator = TestNumericValidator(LOC, PATH, JsonValue.fromStr("\"6\""), Option<JsonSchema>.None, vc())
        let d = validator.getThreshold()
        @Assert(Decimal.parse("6"), d)
    }

    @TestCase
    public func thresholdsFromInvalidTypeThrows(): Unit {
        @AssertThrows[JsonSchemaException]({
            let _ = TestNumericValidator(LOC, PATH, JsonValue.fromStr("\"abc\""), Option<JsonSchema>.None, vc())
        })
    }

    @TestCase
    public func invalidSchemaNodeTypeThrows(): Unit {
        @AssertThrows[JsonSchemaException]({
            let _ = TestNumericValidator(LOC, PATH, JsonObject(), Option<JsonSchema>.None, vc())
        })
    }

    // TODO: Discuss with Maksim - why we should use zero values when schema node is incorrect?
    // @TestCase
    // public func thresholdsFromNonNumericDefaultsZero(): Unit {
    //     let validator = TestNumericValidator(LOC, PATH, JsonObject(), Option<JsonSchema>.None, vc())
    //     let (i, f) = validator.getThresholds()
    //     @Assert(0, i)
    //     @Assert(0.0f64, f)
    // }

    @TestCase
    public func getNodeFieldTypeOfSchemaNodeSome(): Unit {
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let parent = factory.getSchema(##"{ "type": "integer" }"##)
        let validator = TestNumericValidator(LOC, PATH, JsonInt(0), Option<JsonSchema>.Some(parent), vc())
        @Assert("integer", validator.getNodeFieldTypeOfSchemaNode().getOrThrow())
    }

    @TestCase
    public func getNodeFieldTypeOfSchemaNodeNoneNoType(): Unit {
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let parent = factory.getSchema(##"{ }"##)
        let validator = TestNumericValidator(LOC, PATH, JsonInt(0), Option<JsonSchema>.Some(parent), vc())
        @Assert(true, validator.getNodeFieldTypeOfSchemaNode().isNone())
    }

    @TestCase
    public func getNodeFieldTypeOfSchemaNodeNoneNoParent(): Unit {
        let validator = TestNumericValidator(LOC, PATH, JsonInt(0), Option<JsonSchema>.None, vc())
        @Assert(true, validator.getNodeFieldTypeOfSchemaNode().isNone())
    }
}

class TestNumericKeyword <: Keyword {
    public func getValue(): String {
        "minimumTest"
    }
    public func newValidator(
        _: SchemaLocation,
        _: JsonNodePath,
        _: JsonValue,
        _: ?JsonSchema,
        _: ValidationContext
    ): ?JsonValidator {
        Option<JsonValidator>.None
    }
}

class TestNumericValidator <: BaseNumericValidator {
    public init(
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: ?JsonSchema,
        validationContext: ValidationContext
    ) {
        super(
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.MINIMUM),
            TestNumericKeyword(),
            validationContext
        )
    }

    // cjlint-ignore -start !G.ITF.04
    public override func validate(_: ExecutionContext, _: JsonValue, _: JsonValue, _: JsonNodePath): Set<ValidationMessage> {
        HashSet<ValidationMessage>()
    }
    // cjlint-ignore -end !G.ITF.04

    public func getThreshold(): Decimal {
        return Decimal.parse(this.thresholdComparator.thresholdValue())
    }

    public func compare(node: JsonValue, isTypeLoose: Bool): Ordering {
        return this.thresholdComparator.compareThreshold(node, isTypeLoose)
    }
}

@Test
public class BaseNumericValidatorComparatorBranchesTest {
    private static let LOC = SchemaLocation.of("test.json", "#/minimum")
    private static let PATH = JsonNodePath.fromString("/minimum", PathType.JSON_POINTER)

    private func vc(): ValidationContext {
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let cfg = SchemaValidatorsConfig.builder().build()
        ValidationContext(JsonMetaSchema.getV202012(), factory, cfg)
    }

    @TestCase
    public func intThresholdBranches(): Unit {
        let validator = TestNumericValidator(LOC, PATH, JsonInt(5), Option<JsonSchema>.None, vc())

        @Assert(Ordering.EQ, validator.compare(JsonInt(5), false))
        @Assert(Ordering.LT, validator.compare(JsonInt(4), false))
        @Assert(Ordering.GT, validator.compare(JsonInt(6), false))

        @Assert(Ordering.EQ, validator.compare(JsonFloat(5.0f64), false))
        @Assert(Ordering.LT, validator.compare(JsonFloat(4.0f64), false))
        @Assert(Ordering.GT, validator.compare(JsonFloat(6.0f64), false))

        @AssertThrows[JsonSchemaException]({ validator.compare(JsonValue.fromStr("\"5\""), false) })
        @Assert(Ordering.EQ, validator.compare(JsonValue.fromStr("\"5\""), true))
        @AssertThrows[JsonSchemaException]({ validator.compare(JsonValue.fromStr("\"x\""), true) })
        @AssertThrows[JsonSchemaException]({ validator.compare(JsonObject(), false) })
        @AssertThrows[JsonSchemaException]({ validator.compare(JsonObject(), true) })
    }

    @TestCase
    public func floatThresholdBranches(): Unit {
        let validator = TestNumericValidator(LOC, PATH, JsonFloat(5.5f64), Option<JsonSchema>.None, vc())

        @Assert(Ordering.LT, validator.compare(JsonInt(5), false))
        @Assert(Ordering.GT, validator.compare(JsonInt(6), false))

        @Assert(Ordering.EQ, validator.compare(JsonFloat(5.5f64), false))
        @Assert(Ordering.LT, validator.compare(JsonFloat(5.4f64), false))
        @Assert(Ordering.GT, validator.compare(JsonFloat(5.6f64), false))

        @AssertThrows[JsonSchemaException]({ validator.compare(JsonValue.fromStr("\"5.5\""), false) })
        @Assert(Ordering.EQ, validator.compare(JsonValue.fromStr("\"5.5\""), true))
        @AssertThrows[JsonSchemaException]({ validator.compare(JsonValue.fromStr("\"bad\""), true) })
        @AssertThrows[JsonSchemaException]({ validator.compare(JsonObject(), false) })
        @AssertThrows[JsonSchemaException]({ validator.compare(JsonObject(), true) })
    }

    @TestCase
    public func numericAsTextComparatorBranches(): Unit {
        let validator = TestNumericValidator(LOC, PATH, JsonValue.fromStr("\"6.0\""), Option<JsonSchema>.None, vc())

        @Assert(Ordering.EQ, validator.compare(JsonInt(6), false))
        @Assert(Ordering.EQ, validator.compare(JsonFloat(6.0f64), false))

        @AssertThrows[JsonSchemaException]({ validator.compare(JsonValue.fromStr("\"6.0\""), false) })
        @Assert(Ordering.EQ, validator.compare(JsonValue.fromStr("\"6.0\""), true))
        @AssertThrows[JsonSchemaException]({ validator.compare(JsonValue.fromStr("\"oops\""), true) })
        @AssertThrows[JsonSchemaException]({ validator.compare(JsonObject(), false) })
        @AssertThrows[JsonSchemaException]({ validator.compare(JsonObject(), true) })
    }
}
