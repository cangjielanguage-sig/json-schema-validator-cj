package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonInt
import stdxlocal.encoding.json.JsonFloat
import stdxlocal.encoding.json.JsonString
import stdxlocal.encoding.json.JsonObject
import stdxlocal.encoding.json.JsonArray
import stdxlocal.encoding.json.JsonBool
import stdxlocal.encoding.json.JsonNull
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager
import std.collection.HashSet
import std.collection.Set

@Test
public class UniqueItemsValidatorTest {

    // Test data constants
    private static let TEST_SCHEMA_LOCATION = SchemaLocation.of("test.json", "#/uniqueItems")
    private static let TEST_EVALUATION_PATH = JsonNodePath.root(PathType.JsonPointer)
    private static let TEST_INSTANCE_LOCATION = JsonNodePath.root(PathType.JsonPointer)

    @TestCase
    public func testUniqueItemsTrueWithUniqueArray(): Unit {
        let validator = createValidator(JsonBool(true))

        // Test arrays with unique items
        let uniqueArrays = [
            JsonArray(), // Empty array
            createArray(["item1"]), // Single item
            createArray(["item1", "item2", "item3"]), // All unique strings
            createArray([1, 2, 3]), // All unique numbers
            createArray([true, false]), // All unique booleans
            createArray([1, "string", true, Option.None]), // Mixed unique types
            createArray([1.5, 2.5, 3.5]) // All unique floats
        ]

        for (array in uniqueArrays) {
            let result = validate(validator, array)
            @Assert(result.size, 0)
        }
    }

    @TestCase
    public func testUniqueItemsTrueWithDuplicateArray(): Unit {
        let validator = createValidator(JsonBool(true))

        // Test arrays with duplicate items
        let duplicateArrays = [
            createArray(["item1", "item1"]), // Duplicate strings
            createArray([1, 2, 1]), // Duplicate numbers
            createArray([true, false, true]), // Duplicate booleans
            createArray([1, "string", 1]), // Duplicate numbers mixed with strings
            createArray([1.5000, 2.5, 1.5]), // Duplicate floats
            createArray(["string", "null", "null"]), // Duplicate nulls
            createArray(["a", "b", "c", "a", "d"]) // Multiple duplicates
        ]

        for (array in duplicateArrays) {
            let result = validate(validator, array)
            @Assert(result.size, 1)
        }
    }

    @TestCase
    public func testUniqueItemsFalse(): Unit {
        let validator = createValidator(JsonBool(false))

        // With uniqueItems=false, all arrays should be valid regardless of duplicates
        let testArrays = [
            JsonArray(), // Empty array
            createArray(["item1"]), // Single item
            createArray(["item1", "item2", "item3"]), // Unique items
            createArray(["item1", "item1"]), // Duplicate items
            createArray([1, 2, 1, 2]), // Multiple duplicates
            createArray([true, false, true]), // Duplicate booleans
            createArray(["string", "null", "null"]) // Duplicate none
        ]

        for (array in testArrays) {
            let result = validate(validator, array)
            @Assert(result.size, 0)
        }
    }

    @TestCase
    public func testNonArrayValues(): Unit {
        let validator = createValidator(JsonBool(true))

        // Test non-array values (should be ignored)
        let nonArrayValues = [
            JsonString("hello"),
            JsonInt(42),
            JsonFloat(3.14),
            JsonBool(true),
            JsonObject(),
            JsonNull()
        ]

        for (value in nonArrayValues) {
            let result = validate(validator, value)
            @Assert(result.size, 0)
        }
    }

    @TestCase
    public func testNestedObjects(): Unit {
        let validator = createValidator(JsonBool(true))

        // Test arrays with nested objects
        let obj1 = JsonObject()
        obj1.put(StringCacheManager.intern("key1"), JsonString("value1"))
        let obj2 = JsonObject()
        obj2.put(StringCacheManager.intern("key2"), JsonString("value2"))
        let obj3 = JsonObject()
        obj3.put(StringCacheManager.intern("key1"), JsonString("value1")) // Same as obj1

        let uniqueObjectsArray = createArray([obj1, obj2])
        let duplicateObjectsArray = createArray([obj1, obj3])

        @Assert(validate(validator, uniqueObjectsArray).size, 0)
        @Assert(validate(validator, duplicateObjectsArray).size, 1)
    }

    @TestCase
    public func testPermutedValueFamilyStaysBucketed(): Unit {
        // SEC-M5 / #105 回归：旧实现对对象哈希按 XOR 聚合，"值互为置换的对象族"
        // 哈希必然相同（XOR 对分量可交换），全族落入同一桶退化回 O(n^2) 深比较；
        // 聚合改为配对敏感的 wrapping-add 后该族不再同桶。同时验证聚合的交换性
        // 未破坏判重语义：同一置换对象重复出现仍判定重复（deep == 语义保持）。
        let validator = createValidator(JsonBool(true))
        let k = 101 // prime: j -> (a*j + b) mod k is a bijection when a != 0
        let keys = Array<FCMPString>(k, {j => StringCacheManager.intern("k${j}")})

        let family = JsonArray()
        let n = 2020
        for (i in 0..n) {
            let a = i % k
            let b = i / k
            let obj = JsonObject()
            for (j in 0..k) {
                obj.put(keys[j], JsonInt((a * j + b) % k))
            }
            family.add(obj)
        }
        // 全族互不相等（不同仿射置换）→ uniqueItems 通过，且不再全族同桶
        @Assert(validate(validator, family).size, 0)

        // 重复同一置换对象（与 i=1 的仿射置换完全相同）→ 判重仍生效
        let dup = JsonObject()
        for (j in 0..k) {
            dup.put(keys[j], JsonInt(j))
        }
        family.add(dup)
        @Assert(validate(validator, family).size, 1)
    }

    @TestCase
    public func testNestedArrays(): Unit {
        let validator = createValidator(JsonBool(true))

        // Test arrays with nested arrays
        let nestedArray1 = createArray([1, 2, 3])
        let nestedArray2 = createArray([4, 5, 6])
        let nestedArray3 = createArray([1, 2, 3]) // Same as nestedArray1

        let uniqueNestedArray = createArray([nestedArray1, nestedArray2])
        let duplicateNestedArray = createArray([nestedArray1, nestedArray3])

        @Assert(validate(validator, uniqueNestedArray).size, 0)
        @Assert(validate(validator, duplicateNestedArray).size, 1)
    }

    @TestCase
    public func testMixedTypes(): Unit {
        let validator = createValidator(JsonBool(true))

        // Test arrays with mixed types
        let mixedUniqueArray = createArray(
            [
                JsonString("string"),
                JsonInt(42),
                JsonFloat(3.14),
                JsonBool(true),
                JsonNull(),
                JsonObject()
            ]
        )

        let mixedDuplicateArray = createArray(
            [
                JsonString("string"),
                JsonInt(42),
                JsonString("string"), // Duplicate string
                JsonBool(true)
            ]
        )

        @Assert(validate(validator, mixedUniqueArray).size, 0)
        @Assert(validate(validator, mixedDuplicateArray).size, 1)
    }

    @TestCase
    public func testEmptySchemaNode(): Unit {
        // Test with empty/invalid schema node (should default to false)
        let validator = createValidator(JsonObject())

        // Should accept any array since uniqueItems defaults to false
        let testArrays = [
            JsonArray(),
            createArray(["item1", "item1"]), // Duplicates allowed
            createArray([1, 2, 1, 2]) // Multiple duplicates allowed
        ]

        for (array in testArrays) {
            let result = validate(validator, array)
            @Assert(result.size, 0)
        }
    }

    @TestCase
    public func testStringRepresentationComparison(): Unit {
        let validator = createValidator(JsonBool(true))

        // Test that comparison is based on string representation
        let array1 = createArray([JsonInt(42), JsonString("42")]) // Different types, same string representation
        let array2 = createArray([JsonFloat(3.0), JsonInt(3)]) // Different types, same string representation
        let array3 = createArray([JsonBool(true), JsonString("true")]) // Different types, same string representation

        // These should be considered different because they have the different types
        @Assert(validate(validator, array1).size, 0)
        @Assert(validate(validator, array2).size, 0)
        @Assert(validate(validator, array3).size, 0)
    }

    @TestCase
    public func testWalkWithValidationEnabled(): Unit {
        let validator = createValidator(JsonBool(true))
        let input = createArray(["item1", "item2"])
        let rootNode = createArray(["item1", "item2"])

        let executionContext = ExecutionContext()
        validator.walk(executionContext, input, rootNode, TEST_INSTANCE_LOCATION, true)
        let result = executionContext.getValidationErrors()
        @Assert(result.size >= 0, true) // Should not throw
    }

    @TestCase
    public func testWalkWithValidationDisabled(): Unit {
        let validator = createValidator(JsonBool(true))
        let input = createArray(["item1", "item2"])
        let rootNode = createArray(["item1", "item2"])

        let executionContext = ExecutionContext()
        validator.walk(executionContext, input, rootNode, TEST_INSTANCE_LOCATION, false)
        let result = executionContext.getValidationErrors()
        @Assert(result.size, 0) // Should return empty set when validation is disabled
    }

    @TestCase
    public func testFactoryMethod(): Unit {
        // Test the factory method creates a valid validator
        let schemaNode = JsonBool(true)
        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build() // cjlint-ignore !G.OTH.03 test meta-schema URI
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        let validator = UniqueItemsValidator.NEW_INSTANCE(
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            jsonSchemaFactory.getSchema(schemaNode),
            validationContext
        )

        @Assert(validator is UniqueItemsValidator, true)
    }

    @TestCase
    public func testValidatorKeyword(): Unit {
        // Test that the validator keyword is properly set
        let keyword = UniqueItemsValidator.VALIDATOR_KEYWORD
        @Assert(keyword.getValue(), ValidatorTypeCodeValues.UNIQUE_ITEMS)
    }

    @TestCase
    public func testInstanceLocationInMessage(): Unit {
        let validator = createValidator(JsonBool(true))
        let duplicateArray = createArray(["item1", "item1"])
        let customLocation = JsonNodePath.fromString("/test/path", PathType.JsonPointer)

        let executionContext = ExecutionContext()
        let rootNode = createArray(["item1", "item1"])
        validator.validate(executionContext, duplicateArray, rootNode, customLocation)
        let result = executionContext.getValidationErrors()

        @Assert(result.size, 1)

        if (let Some(message) <- result.iterator().next()) {
            @Assert(message.getInstanceLocation().getOrThrow().toString(), customLocation.toString())
        }
    }

    @TestCase
    public func testFailFastFlag(): Unit {
        let validator = createValidator(JsonBool(true))
        let duplicateArray = createArray(["item1", "item1"])

        let executionContext = ExecutionContext()
        executionContext.setFailFast(true)
        let rootNode = createArray(["item1", "item1"])
        // 对齐上游 failFast 语义：命中违规时抛 FailFastAssertionException 而非返回错误集合
        try {
            validator.validate(executionContext, duplicateArray, rootNode, TEST_INSTANCE_LOCATION)
            @Assert(false, true) // failFast 时不应执行到此处
        } catch (e: FailFastAssertionException) {
            @Assert(e.getValidationMessages().size, 1)
        }
    }

    // Helper methods
    private func validate(validator: JsonValidator, node: JsonValue): Set<ValidationMessage> {
        let executionContext = ExecutionContext()
        let rootNode = JsonArray()
        validator.validate(executionContext, node, rootNode, TEST_INSTANCE_LOCATION)
        return executionContext.getValidationErrors()
    }

    private func createValidator(schemaNode: JsonValue): UniqueItemsValidator {
        let metaSchema = JsonMetaSchemaBuilder("http://json-schema.org/draft/2020-12/schema").build() // cjlint-ignore !G.OTH.03 test meta-schema URI
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)
        return UniqueItemsValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.UNIQUE_ITEMS),
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            jsonSchemaFactory.getSchema(schemaNode),
            validationContext
        )
    }

    private func createArray(items: Array<?Any>): JsonArray {
        let array = JsonArray()
        for (item in items) {
            if (let Some(valueItem) <- item) {
                if (valueItem is String) {
                    if ((valueItem as String).getOrThrow() == "null") {
                        array.add(JsonNull())
                    } else {
                        array.add(JsonString((valueItem as String).getOrThrow()))
                    }
                } else if (valueItem is Int64) {
                    array.add(JsonInt((valueItem as Int64).getOrThrow()))
                } else if (valueItem is Float64) {
                    array.add(JsonFloat((valueItem as Float64).getOrThrow()))
                } else if (valueItem is Bool) {
                    array.add(JsonBool((valueItem as Bool).getOrThrow()))
                } else if (valueItem is JsonValue) {
                    array.add((valueItem as JsonValue).getOrThrow())
                }
            } else {
                array.add(JsonNull())
            }
        }
        return array
    }
}
