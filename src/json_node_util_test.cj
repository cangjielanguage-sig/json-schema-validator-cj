package jsonschemavalidator

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.fail
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonString
import stdxlocal.encoding.json.JsonInt
import stdxlocal.encoding.json.JsonFloat
import stdxlocal.encoding.json.JsonBool
import stdxlocal.encoding.json.JsonObject
import stdxlocal.encoding.json.JsonArray
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager

@Test
public class JsonNodeUtilTest {
    @TestCase
    public func testIsNumberWithStrictValidation(): Unit {
        let config = SchemaValidatorsConfig.builder().build()

        // Test integer values
        let intValue = JsonInt(42)
        @Assert(JsonNodeUtil.isNumber(intValue, config), true)

        // Test float values
        let floatValue = JsonFloat(3.14)
        @Assert(JsonNodeUtil.isNumber(floatValue, config), true)

        // Test non-number values (should return false with strict validation)
        let stringValue = JsonString("42")
        @Assert(JsonNodeUtil.isNumber(stringValue, config), false)

        let boolValue = JsonBool(true)
        @Assert(JsonNodeUtil.isNumber(boolValue, config), false)

        let objectValue = JsonObject()
        @Assert(JsonNodeUtil.isNumber(objectValue, config), false)

        let arrayValue = JsonArray()
        @Assert(JsonNodeUtil.isNumber(arrayValue, config), false)
    }

    @TestCase
    public func testIsNumberWithLooseValidation(): Unit {
        // Create a config with loose type validation enabled
        let config = SchemaValidatorsConfig.builder().typeLoose(true).build()

        // Test numeric strings (should return true with loose validation)
        let numericString = JsonString("42")
        @Assert(JsonNodeUtil.isNumber(numericString, config), true)

        let floatString = JsonString("3.14")
        @Assert(JsonNodeUtil.isNumber(floatString, config), true)

        let negativeString = JsonString("-42")
        @Assert(JsonNodeUtil.isNumber(negativeString, config), true)

        let scientificString = JsonString("1.23e10")
        @Assert(JsonNodeUtil.isNumber(scientificString, config), true)

        // Test non-numeric strings (should still return false)
        let nonNumericString = JsonString("hello")
        @Assert(JsonNodeUtil.isNumber(nonNumericString, config), false)

        let emptyString = JsonString("")
        @Assert(JsonNodeUtil.isNumber(emptyString, config), false)
    }

    @TestCase
    public func testIsNumberEdgeCases(): Unit {
        let config = SchemaValidatorsConfig.builder().build()

        // Test with zero values
        let zeroInt = JsonInt(0)
        @Assert(JsonNodeUtil.isNumber(zeroInt, config), true)

        let zeroFloat = JsonFloat(0.0)
        @Assert(JsonNodeUtil.isNumber(zeroFloat, config), true)

        // Test with negative values
        let negativeInt = JsonInt(-42)
        @Assert(JsonNodeUtil.isNumber(negativeInt, config), true)

        let negativeFloat = JsonFloat(-3.14)
        @Assert(JsonNodeUtil.isNumber(negativeFloat, config), true)

        // Test with large values
        let largeInt = JsonInt(9223372036854775807) // Max Int64
        @Assert(JsonNodeUtil.isNumber(largeInt, config), true)

        let largeFloat = JsonFloat(1.7976931348623157e308) // Max Float64
        @Assert(JsonNodeUtil.isNumber(largeFloat, config), true)

        // Test with null value
        let nullValue = JsonValue.fromStr("null")
        @Assert(JsonNodeUtil.isNumber(nullValue, config), false)
    }

    @TestCase
    public func testIsNumberWithComplexJsonValues(): Unit {
        let config = SchemaValidatorsConfig.builder().build()

        // Test with JSON parsed from strings
        let jsonWithNumbers = JsonValue.fromStr("{\"int\": 42, \"float\": 3.14, \"string\": \"hello\"}")

        if (let Some(intField) <- jsonWithNumbers.asObject().get(StringCacheManager.intern("int"))) {
            @Assert(JsonNodeUtil.isNumber(intField, config), true)
        } else {
            @Assert(false, true) // Should not reach here
        }

        if (let Some(floatField) <- jsonWithNumbers.asObject().get(StringCacheManager.intern("float"))) {
            @Assert(JsonNodeUtil.isNumber(floatField, config), true)
        } else {
            @Assert(false, true) // Should not reach here
        }

        if (let Some(stringField) <- jsonWithNumbers.asObject().get(StringCacheManager.intern("string"))) {
            @Assert(JsonNodeUtil.isNumber(stringField, config), false)
        } else {
            @Assert(false, true) // Should not reach here
        }
    }

    @TestCase
    public func testIsNumberWithDifferentConfigs(): Unit {
        // Test that the method works with different config instances
        let config1 = SchemaValidatorsConfig.builder().build()
        let config2 = SchemaValidatorsConfig.builder().build()

        let intValue = JsonInt(42)
        let floatValue = JsonFloat(3.14)
        let stringValue = JsonString("42")

        // Both configs should behave the same way
        @Assert(JsonNodeUtil.isNumber(intValue, config1), JsonNodeUtil.isNumber(intValue, config2))
        @Assert(JsonNodeUtil.isNumber(floatValue, config1), JsonNodeUtil.isNumber(floatValue, config2))
        @Assert(JsonNodeUtil.isNumber(stringValue, config1), JsonNodeUtil.isNumber(stringValue, config2))
    }

    @TestCase
    public func testIsNumberWithStringCheckerIntegration(): Unit {
        let strictConfig = SchemaValidatorsConfig.builder().build()
        let looseConfig = SchemaValidatorsConfig.builder().typeLoose(true).build()

        // Test various string formats that StringChecker.isNumeric would handle
        let validNumericStrings = [
            "42",
            "3.14",
            "-42",
            "-3.14",
            "+42",
            "+3.14",
            "0",
            "0.0",
            "1.23e10",
            "1.23E-10",
            "1.23e+10"
        ]

        for (numericString in validNumericStrings) {
            let jsonString = JsonString(numericString)
            // With strict validation, these should all return false
            @Assert(JsonNodeUtil.isNumber(jsonString, strictConfig), false)
            // With loose validation, these should all return true
            @Assert(JsonNodeUtil.isNumber(jsonString, looseConfig), true)
        }

        let invalidNumericStrings = [
            "hello",
            "42abc",
            "abc42",
            "3.14.15",
            "e10",
            "1.23e",
            "1.23e+",
            "1.23e-"
        ]

        for (nonNumericString in invalidNumericStrings) {
            let jsonString = JsonString(nonNumericString)
            // Both strict and loose validation should return false for invalid strings
            @Assert(JsonNodeUtil.isNumber(jsonString, strictConfig), false)
            @Assert(JsonNodeUtil.isNumber(jsonString, looseConfig), false)
        }
    }

    @TestCase
    public func testIsNumberComparisonBetweenStrictAndLoose(): Unit {
        let strictConfig = SchemaValidatorsConfig.builder().build()
        let looseConfig = SchemaValidatorsConfig.builder().typeLoose(true).build()

        // Native JSON numbers should work the same in both modes
        let intValue = JsonInt(42)
        let floatValue = JsonFloat(3.14)

        @Assert(JsonNodeUtil.isNumber(intValue, strictConfig), true)
        @Assert(JsonNodeUtil.isNumber(intValue, looseConfig), true)
        @Assert(JsonNodeUtil.isNumber(floatValue, strictConfig), true)
        @Assert(JsonNodeUtil.isNumber(floatValue, looseConfig), true)

        // String numbers should behave differently
        let stringNumber = JsonString("42")
        @Assert(JsonNodeUtil.isNumber(stringNumber, strictConfig), false)
        @Assert(JsonNodeUtil.isNumber(stringNumber, looseConfig), true)

        // Non-numeric strings should behave the same (both false)
        let nonNumericString = JsonString("hello")
        @Assert(JsonNodeUtil.isNumber(nonNumericString, strictConfig), false)
        @Assert(JsonNodeUtil.isNumber(nonNumericString, looseConfig), false)
    }

    // equalsToSchemaType tests
    @TestCase
    public func equalsToSchemaTypeSameType(): Unit {
        let cfg = SchemaValidatorsConfig.builder().build()
        let vc = ValidationContext(JsonMetaSchema.getV202012(), JsonSchemaFactory.getInstance(VersionFlag.V202012), cfg)
        let node = JsonString("x")
        @Assert(true, JsonNodeUtil.equalsToSchemaType(node, JsonType.STRING, Option<JsonSchema>.None, vc))
    }

    @TestCase
    public func equalsToSchemaTypeAnyReturnsTrueOnMismatch(): Unit {
        let cfg = SchemaValidatorsConfig.builder().build()
        let vc = ValidationContext(JsonMetaSchema.getV202012(), JsonSchemaFactory.getInstance(VersionFlag.V202012), cfg)
        let node = JsonBool(true)
        @Assert(true, JsonNodeUtil.equalsToSchemaType(node, JsonType.ANY, Option<JsonSchema>.None, vc))
    }

    @TestCase
    public func equalsToSchemaTypeNumberAcceptsInteger(): Unit {
        let cfg = SchemaValidatorsConfig.builder().build()
        let vc = ValidationContext(JsonMetaSchema.getV202012(), JsonSchemaFactory.getInstance(VersionFlag.V202012), cfg)
        let node = JsonInt(5)
        @Assert(true, JsonNodeUtil.equalsToSchemaType(node, JsonType.NUMBER, Option<JsonSchema>.None, vc))
    }

    @TestCase
    public func equalsToSchemaTypeIntegerAcceptsNumberOnlyV6OrLater(): Unit {
        let cfgNew = SchemaValidatorsConfig.builder().build()
        let vcNew = ValidationContext(JsonMetaSchema.getV202012(), JsonSchemaFactory.getInstance(VersionFlag.V202012),
            cfgNew)
        let node = JsonFloat(3.0)
        @Assert(true, JsonNodeUtil.equalsToSchemaType(node, JsonType.INTEGER, Option<JsonSchema>.None, vcNew))

        let cfgOld = SchemaValidatorsConfig.builder().build()
        let vcOld = ValidationContext(JsonMetaSchema.getV4(), JsonSchemaFactory.getInstance(VersionFlag.V4), cfgOld)
        @Assert(false, JsonNodeUtil.equalsToSchemaType(node, JsonType.INTEGER, Option<JsonSchema>.None, vcOld))
    }

    @TestCase
    public func equalsToSchemaTypeNullableParentOrGrandParent(): Unit {
        // node is null, schema type mismatched, but nullable on parent or grand-parent allows it
        let node = JsonValue.fromStr("null")

        // Case 1: parent has 'nullable' field present (object) — code path executes but returns false
        let cfg1 = SchemaValidatorsConfig.builder().nullableKeywordEnabled(true).build()
        let vc1 = ValidationContext(JsonMetaSchema.getV202012(), JsonSchemaFactory.getInstance(VersionFlag.V202012),
            cfg1)
        let parentSchemaNode1 = JsonObject()
        parentSchemaNode1.put(StringCacheManager.intern("nullable"), JsonObject())
        let parent1 = JsonSchema(
            vc1,
            SchemaLocation.of("parent1"),
            JsonNodePath.root(PathType.JsonPointer),
            parentSchemaNode1,
            Option.None,
            false
        )
        @Assert(false, JsonNodeUtil.equalsToSchemaType(node, JsonType.STRING, Option<JsonSchema>.Some(parent1), vc1))

        // Case 2: grand-parent has 'nullable' field present (object) — path executes but returns false
        let cfg2 = SchemaValidatorsConfig.builder().nullableKeywordEnabled(true).build()
        let vc2 = ValidationContext(JsonMetaSchema.getV202012(), JsonSchemaFactory.getInstance(VersionFlag.V202012),
            cfg2)
        let grandNode = JsonObject()
        grandNode.put(StringCacheManager.intern("nullable"), JsonObject())
        let grand = JsonSchema(
            vc2,
            SchemaLocation.of("grand"),
            JsonNodePath.root(PathType.JsonPointer),
            grandNode,
            Option.None,
            false
        )
        let parentNode = JsonObject() // no nullable on parent
        let parent2 = JsonSchema(
            vc2,
            SchemaLocation.of("parent2"),
            JsonNodePath.root(PathType.JsonPointer),
            parentNode,
            Option<JsonSchema>.Some(grand),
            false
        )
        @Assert(false, JsonNodeUtil.equalsToSchemaType(node, JsonType.STRING, parent2, vc2))

        // Case 3: nullable disabled -> false
        let cfg3 = SchemaValidatorsConfig.builder().nullableKeywordEnabled(false).build()
        let vc3 = ValidationContext(JsonMetaSchema.getV202012(), JsonSchemaFactory.getInstance(VersionFlag.V202012),
            cfg3)
        @Assert(false, JsonNodeUtil.equalsToSchemaType(node, JsonType.STRING, parent1, vc3))
    }

    @TestCase
    public func equalsToSchemaTypeEnumObjectSchemaSkipsTypeValidation(): Unit {
        let cfg = SchemaValidatorsConfig.builder().build()
        let vc = ValidationContext(JsonMetaSchema.getV202012(), JsonSchemaFactory.getInstance(VersionFlag.V202012), cfg)
        // parent schema that looks like enum-object schema and is referred from $ref
        let schemaObj = JsonObject()
        schemaObj.put(StringCacheManager.intern("type"), JsonString("object"))
        schemaObj.put(StringCacheManager.intern("enum"), JsonArray())
        let parent = JsonSchema(
            vc,
            SchemaLocation.of("parent"),
            JsonNodePath.fromString("/$ref", PathType.JsonPointer),
            schemaObj,
            Option.None,
            false
        )
        let node = JsonString("x")
        @Assert(true, JsonNodeUtil.equalsToSchemaType(node, JsonType.BOOLEAN, parent, vc))
    }

    @TestCase
    public func equalsToSchemaTypeTypeLooseConversions(): Unit {
        let cfg = SchemaValidatorsConfig.builder().typeLoose(true).build()
        let vc = ValidationContext(JsonMetaSchema.getV202012(), JsonSchemaFactory.getInstance(VersionFlag.V202012), cfg)

        // array target always true under typeLoose
        @Assert(true, JsonNodeUtil.equalsToSchemaType(JsonString("anything"), JsonType.ARRAY, Option<JsonSchema>.None, vc))

        // string -> integer
        @Assert(true, JsonNodeUtil.equalsToSchemaType(JsonString("123"), JsonType.INTEGER, Option<JsonSchema>.None, vc))
        @Assert(false, JsonNodeUtil.equalsToSchemaType(JsonString("12.3"), JsonType.INTEGER, Option<JsonSchema>.None, vc))

        // string -> boolean
        @Assert(true, JsonNodeUtil.equalsToSchemaType(JsonString("true"), JsonType.BOOLEAN, Option<JsonSchema>.None, vc))
        @Assert(false, JsonNodeUtil.equalsToSchemaType(JsonString("notbool"), JsonType.BOOLEAN, Option<JsonSchema>.None, vc))

        // string -> number
        @Assert(true, JsonNodeUtil.equalsToSchemaType(JsonString("1.23e10"), JsonType.NUMBER, Option<JsonSchema>.None, vc))
        @Assert(false, JsonNodeUtil.equalsToSchemaType(JsonString("NaN"), JsonType.NUMBER, Option<JsonSchema>.None, vc))
    }

    // isV6OrLater is indirectly covered above; test explicit isNodeNullable
    @TestCase
    public func isNodeNullableBranches(): Unit {
        let obj1 = JsonObject()
        // Make the 'nullable' field an object to enter the inner branch; return still false
        obj1.put(StringCacheManager.intern("nullable"), JsonObject())
        @Assert(false, JsonNodeUtil.isNodeNullable(obj1))

        let obj2 = JsonObject() // no field
        @Assert(false, JsonNodeUtil.isNodeNullable(obj2))
    }

    // get(node, path) and get(node, propertyOrIndex)
    @TestCase
    public func getByPathAndPropertyOrIndex(): Unit {
        // Build {"a":{"b":[10,{"c":20}]}, "0":"zero"}
        let innerObj = JsonObject()
        innerObj.put(StringCacheManager.intern("c"), JsonInt(20))
        let arr = JsonArray()
        arr.add(JsonInt(10))
        arr.add(innerObj)
        let aObj = JsonObject()
        aObj.put(StringCacheManager.intern("b"), arr)
        let root = JsonObject()
        root.put(StringCacheManager.intern("a"), aObj)
        root.put(StringCacheManager.intern("0"), JsonString("zero"))

        // success path
        let path = JsonNodePath.fromString("/a/b/1/c", PathType.JsonPointer)
        let got = JsonNodeUtil.get(root, path)
        @Assert(true, got.isSome())
        @Assert(20, got.getOrThrow().asInt().getValue())

        // missing path
        let missing = JsonNodeUtil.get(root, JsonNodePath.fromString("/a/b/5", PathType.JsonPointer))
        @Assert(true, missing.isNone())

        // propertyOrIndex on array
        @Assert(Option<JsonValue>.Some(JsonInt(10)).toString(), JsonNodeUtil.get(arr, "0").toString())
        // out of bounds
        @Assert(true, JsonNodeUtil.get(arr, "3").isNone())
        // negative index
        @Assert(true, JsonNodeUtil.get(arr, "-1").isNone())
        // numeric key on object should be treated as property name
        @Assert(Option<JsonValue>.Some(JsonString("zero")).toString(), JsonNodeUtil.get(root, "0").toString())
    }
}
