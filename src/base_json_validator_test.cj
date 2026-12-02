package jsonschemavalidator

import std.collection.Map
import std.collection.HashMap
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
import std.unittest.mock.ConfigureMock
import std.unittest.mock.Matchers
import std.unittest.mock.StubMode
import std.unittest.mock.Verify
import std.unittest.mock.VerifyStatement
import std.unittest.mock.mock
import std.unittest.mock.mockmacro.On
import std.unittest.mock.mockmacro.Called
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonString
import stdxlocal.encoding.json.JsonObject
import stdxlocal.encoding.json.JsonArray
import stdxlocal.encoding.json.JsonKind
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager

@Test
public class BaseJsonValidatorTest {
    private let mockExecutionContext = mock<ExecutionContext>(StubMode.ReturnsDefaults)
    private let mockValidationContext = mock<ValidationContext>(StubMode.ReturnsDefaults)
    private let mockSchema = mock<JsonSchema>(StubMode.ReturnsDefaults)
    private let mockDiscriminatorContext = mock<DiscriminatorContext>(StubMode.ReturnsDefaults)

    // Helper method to create JsonObject with fields
    private func createJsonObject(fields: Map<String, JsonValue>): JsonObject {
        let obj = JsonObject()
        for ((key, value) in fields) {
            obj.put(StringCacheManager.intern(key), value)
        }
        return obj
    }

    // Tests for getNodeFieldType
    @TestCase
    public func testGetNodeFieldTypeWithTypeField(): Unit {
        let node = createJsonObject(HashMap<String, JsonValue>([("type", JsonString("string"))]))
        let result = BaseJsonValidator.getNodeFieldType(node)
        @Assert(result, "string")
    }

    @TestCase
    public func testGetNodeFieldTypeWithoutTypeField(): Unit {
        let node = createJsonObject(HashMap<String, JsonValue>([("other", JsonString("value"))]))
        let result = BaseJsonValidator.getNodeFieldType(node)
        @Assert(result.isNone(), true)
    }

    @TestCase
    public func testGetNodeFieldTypeNonObject(): Unit {
        let node = JsonString("test")
        let result = BaseJsonValidator.getNodeFieldType(node)
        @Assert(result.isNone(), true)
    }

    // cjlint-ignore -start !G.OTH.03
    // Tests for registerAndMergeDiscriminator
    @TestCase
    public func testRegisterAndMergeDiscriminatorWithPropertyName(): Unit {
        let discriminatorNode = createJsonObject(HashMap<String, JsonValue>([("propertyName", JsonString("test"))]))

        let schemaNode = createJsonObject(HashMap<String, JsonValue>([("discriminator", discriminatorNode)]))

        let schemaLocation = SchemaLocation.of("http://example.com/schema#/test")
        @On(mockSchema.schemaLocation).returns(schemaLocation)
        @On(mockSchema.schemaNode).returns(schemaNode)

        @On(mockDiscriminatorContext.getDiscriminatorForSchemaLocation(_)).returns(Some<JsonObject>(JsonObject()))

        try {
            BaseJsonValidator.registerAndMergeDiscriminator(
                mockDiscriminatorContext,
                discriminatorNode,
                mockSchema,
                JsonNodePath.root(PathType.JsonPointer)
            )
            @Fail("Expected \"JsonSchemaException\" is not thrown")
        } catch (e: JsonSchemaException) {
            @Assert(e.message.contains("attempts redefining the discriminator property"), true)
            Verify.that(@Called(mockDiscriminatorContext.registerDiscriminator(_, _)).never())
        }
    }

    @TestCase
    public func testRegisterAndMergeDiscriminatorWithMappingCase1(): Unit {
        let mappingNode = createJsonObject(HashMap<String, JsonValue>([("key1", JsonString("value1"))]))

        let discriminatorNode = createJsonObject(HashMap<String, JsonValue>([("mapping", mappingNode)]))

        let schemaNode = createJsonObject(HashMap<String, JsonValue>([("discriminator", discriminatorNode)]))

        let schemaLocation = SchemaLocation.of("http://example.com/schema#/test")
        @On(mockSchema.schemaLocation).returns(schemaLocation)
        @On(mockSchema.schemaNode).returns(schemaNode)
        @On(mockDiscriminatorContext.getDiscriminatorForSchemaLocation(_)).returns(Some<JsonObject>(JsonObject()))

        try {
            BaseJsonValidator.registerAndMergeDiscriminator(
                mockDiscriminatorContext,
                discriminatorNode,
                mockSchema,
                JsonNodePath.root(PathType.JsonPointer)
            )
            @Fail("Expected \"JsonSchemaException\" is not thrown")
        } catch (e: JsonSchemaException) {
            @Assert(e.message.contains("discriminator mapping redefinition from"), true)
            Verify.that(@Called(mockDiscriminatorContext.registerDiscriminator(_, _)).never())
        }
    }

    @TestCase
    public func testRegisterAndMergeDiscriminatorWithMappingCase2(): Unit {
        let mappingNode = createJsonObject(HashMap<String, JsonValue>([("key1", JsonString("value1"))]))
        let discriminatorNode = createJsonObject(HashMap<String, JsonValue>([("mapping", mappingNode)]))

        let schemaMappingNode = createJsonObject(HashMap<String, JsonValue>([("key2", JsonString("value2"))]))

        let schemaDiscriminatorNode = createJsonObject(HashMap<String, JsonValue>([("mapping", schemaMappingNode)]))

        let schemaNode = createJsonObject(HashMap<String, JsonValue>([("discriminator", schemaDiscriminatorNode)]))

        let schemaLocation = SchemaLocation.of("http://example.com/schema#/test")
        @On(mockSchema.schemaLocation).returns(schemaLocation)
        @On(mockSchema.schemaNode).returns(schemaNode)
        @On(mockDiscriminatorContext.getDiscriminatorForSchemaLocation(_)).returns(Some<JsonObject>(JsonObject()))

        BaseJsonValidator.registerAndMergeDiscriminator(
            mockDiscriminatorContext,
            discriminatorNode,
            mockSchema,
            JsonNodePath.root(PathType.JsonPointer)
        )

        let addedJsonNodeOpt = mappingNode.get(StringCacheManager.intern("key2"))
        if (let Some(addedJsonNode) <- addedJsonNodeOpt) {
            @Assert(true, addedJsonNode.kind() == JsonKind.JsString)
            @Assert("value2", addedJsonNode.asString().getValue())
        } else {
            @Fail("Expected mapping \"key2\" -> \"value2\" was not added to discriminator node!")
        }

        Verify.that(@Called(mockDiscriminatorContext.registerDiscriminator(_, _)).once())
    }

    @TestCase
    public func testRegisterAndMergeDiscriminatorWithMappingCase3(): Unit {
        let discriminatorNode = createJsonObject(HashMap<String, JsonValue>([]))

        let schemaMappingNode = createJsonObject(HashMap<String, JsonValue>([("key2", JsonString("value2"))]))

        let schemaDiscriminatorNode = createJsonObject(HashMap<String, JsonValue>([("mapping", schemaMappingNode)]))

        let schemaNode = createJsonObject(HashMap<String, JsonValue>([("discriminator", schemaDiscriminatorNode)]))

        let schemaLocation = SchemaLocation.of("http://example.com/schema#/test")
        @On(mockSchema.schemaLocation).returns(schemaLocation)
        @On(mockSchema.schemaNode).returns(schemaNode)
        @On(mockDiscriminatorContext.getDiscriminatorForSchemaLocation(_)).returns(Some<JsonObject>(JsonObject()))

        BaseJsonValidator.registerAndMergeDiscriminator(
            mockDiscriminatorContext,
            discriminatorNode,
            mockSchema,
            JsonNodePath.root(PathType.JsonPointer)
        )

        let addedJsonNodeOpt = discriminatorNode.get(StringCacheManager.intern("mapping"))
        println("testRegisterAndMergeDiscriminatorWithMappingCase3: addedJsonNodeOpt = ${addedJsonNodeOpt}")
        if (let Some(addedJsonNode) <- addedJsonNodeOpt) {
            @Assert(true, addedJsonNode.kind() == JsonKind.JsObject)
            let addedValueOpt = addedJsonNode.asObject().get(StringCacheManager.intern("key2"))
            println("testRegisterAndMergeDiscriminatorWithMappingCase4: addedValueOpt = ${addedValueOpt}")

            if (let Some(addedValue) <- addedValueOpt) {
                @Assert("value2", addedValue.asString().getValue())
            } else {
                @Fail("Merged value of discriminator node does not match to schema discriminator mapping! Expected \"value2\", but got ${addedValueOpt}")
            }
        } else {
            @Fail("Expected mapping node { \"key2\" -> \"value2\" } was not added to context discriminator node!")
        }

        Verify.that(@Called(mockDiscriminatorContext.registerDiscriminator(_, _)).once())
    }

    // // Tests for checkDiscriminatorMatch
    @TestCase
    public func testCheckDiscriminatorMatchNoPropertyValue(): Unit {
        let discriminatorContext = DiscriminatorContext()
        @Assert(false, discriminatorContext.isDiscriminatorIgnore())

        let discriminator = createJsonObject(HashMap<String, JsonValue>())

        BaseJsonValidator.checkDiscriminatorMatch(
            discriminatorContext,
            discriminator,
            Option<String>.None,
            mockSchema
        )

        @Assert(true, discriminatorContext.isDiscriminatorIgnore())
    }

    @TestCase
    public func testCheckDiscriminatorMatchImplicitMapping(): Unit {
        let schemaLocation = SchemaLocation.of("http://example.com/schema#/test")
        @On(mockSchema.schemaLocation).returns(schemaLocation)

        let discriminatorContext = DiscriminatorContext()
        @Assert(false, discriminatorContext.isDiscriminatorMatchFound())

        let discriminator = createJsonObject(HashMap<String, JsonValue>())

        BaseJsonValidator.checkDiscriminatorMatch(
            discriminatorContext,
            discriminator,
            Option.Some("test"),
            mockSchema
        )

        @Assert(true, discriminatorContext.isDiscriminatorMatchFound())
    }

    // Tests for checkForImplicitDiscriminatorMappingMatch
    @TestCase
    public func testCheckForImplicitDiscriminatorMappingMatchSuccess(): Unit {
        let schemaLocation = SchemaLocation.of("http://example.com/schema#/test")
        @On(mockSchema.schemaLocation).returns(schemaLocation)

        let discriminatorContext = DiscriminatorContext()

        BaseJsonValidator.checkForImplicitDiscriminatorMappingMatch(
            discriminatorContext,
            Option.Some("test"),
            mockSchema
        )
        @Assert(true, discriminatorContext.isDiscriminatorMatchFound())
    }

    @TestCase
    public func testCheckForImplicitDiscriminatorMappingMatchFailure(): Unit {
        let schemaLocation = SchemaLocation.of("http://example.com/schema#/different")
        @On(mockSchema.schemaLocation).returns(schemaLocation)

        BaseJsonValidator.checkForImplicitDiscriminatorMappingMatch(
            mockDiscriminatorContext,
            Option.Some("test"),
            mockSchema
        )
        Verify.that(@Called(mockDiscriminatorContext.markMatch()).never())
    }

    // Tests for checkForExplicitDiscriminatorMappingMatch
    @TestCase
    public func testCheckForExplicitDiscriminatorMappingMatchSuccess(): Unit {
        let discriminatorMapping = createJsonObject(HashMap<String, JsonValue>([("test", JsonString("#/fragment"))]))

        let schemaLocation = SchemaLocation.of("urn:example:schema", "/fragment")
        @On(mockSchema.schemaLocation).returns(schemaLocation)

        @Assert("/fragment", schemaLocation.getFragment().toString())

        BaseJsonValidator.checkForExplicitDiscriminatorMappingMatch(
            mockDiscriminatorContext,
            Option.Some("test"),
            discriminatorMapping,
            mockSchema
        )

        Verify.that(@Called(mockDiscriminatorContext.markMatch()).atLeastOnce())
    }

    @TestCase
    public func testCheckForExplicitDiscriminatorMappingMatchFailure(): Unit {
        let discriminatorMapping = createJsonObject(HashMap<String, JsonValue>([("test", JsonString("#/fragment"))]))

        let schemaLocation = SchemaLocation.of("urn:example:schema", "/different")
        @On(mockSchema.schemaLocation).returns(schemaLocation)

        @Assert("/different", schemaLocation.getFragment().toString())

        BaseJsonValidator.checkForExplicitDiscriminatorMappingMatch(
            mockDiscriminatorContext,
            Option.Some("test"),
            discriminatorMapping,
            mockSchema
        )

        Verify.that(@Called(mockDiscriminatorContext.markMatch()).never())
    }

    // Tests for noExplicitDiscriminatorKeyOverride
    @TestCase
    public func testNoExplicitDiscriminatorKeyOverrideTrue(): Unit {
        let discriminatorMapping = createJsonObject(
            HashMap<String, JsonValue>(
                [
                    ("key1", JsonString("/fragment1")),
                    ("key2", JsonString("/fragment2"))
                ]
            )
        )

        let schemaLocation = SchemaLocation.of("urn:example:schema", "/fragment3")
        @On(mockSchema.schemaLocation).returns(schemaLocation)

        let result = BaseJsonValidator.noExplicitDiscriminatorKeyOverride(
            discriminatorMapping,
            mockSchema
        )

        @Assert(result, true)
    }

    @TestCase
    public func testNoExplicitDiscriminatorKeyOverrideFalseCase1(): Unit {
        let discriminatorMapping = createJsonObject(
            HashMap<String, JsonValue>(
                [
                    ("key1", JsonString("/fragment1")),
                    ("key2", JsonString("/fragment2"))
                ]
            )
        )

        let schemaLocation = SchemaLocation.of("urn:example:schema", "/fragment2")
        @On(mockSchema.schemaLocation).returns(schemaLocation)

        let result = BaseJsonValidator.noExplicitDiscriminatorKeyOverride(
            discriminatorMapping,
            mockSchema
        )

        @Assert(result, false)
    }
    @TestCase
    public func testNoExplicitDiscriminatorKeyOverrideFalseCase2(): Unit {
        let discriminatorMapping = JsonString("/fragment2")

        let result = BaseJsonValidator.noExplicitDiscriminatorKeyOverride(
            discriminatorMapping,
            mockSchema
        )

        @Assert(result, false)
    }
    // cjlint-ignore -end !G.OTH.03
}
