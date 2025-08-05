package jsonschemavalidator

import std.collection.Map
import std.collection.HashMap
import std.unittest.*
import std.unittest.mock.*
import std.unittest.testmacro.*
import std.unittest.mock.mockmacro.*
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonString
import stdx.encoding.json.JsonObject
import stdx.encoding.json.JsonArray


@Test
public class BaseJsonValidatorTest {
    
    private let mockExecutionContext = mock<ExecutionContext>()
    private let mockValidationContext = mock<ValidationContext>()
    private let mockSchema = mock<JsonSchema>()
    private let mockDiscriminatorContext = mock<DiscriminatorContext>(ReturnsDefaults)

    // Helper method to create JsonObject with fields
    private func createJsonObject(fields: Map<String, JsonValue>): JsonObject {
        let obj = JsonObject()
        for ((key, value) in fields) {
            obj.put(key, value)
        }
        return obj
    }

    // Tests for getNodeFieldType
    @TestCase
    public func testGetNodeFieldTypeWithTypeField(): Unit {
        let node = createJsonObject(HashMap<String, JsonValue>([
            ("type", JsonString("string"))
        ]))
        let result = BaseJsonValidator.getNodeFieldType(node)
        @Assert(result, "string")
    }

    @TestCase
    public func testGetNodeFieldTypeWithoutTypeField(): Unit {
        let node = createJsonObject(HashMap<String, JsonValue>([
            ("other", JsonString("value"))
        ]))
        let result = BaseJsonValidator.getNodeFieldType(node)
        @Assert(result.isNone(), true)
    }

    @TestCase
    public func testGetNodeFieldTypeNonObject(): Unit {
        let node = JsonString("test")
        let result = BaseJsonValidator.getNodeFieldType(node)
        @Assert(result.isNone(), true)
    }

    // Tests for registerAndMergeDiscriminator
    @TestCase
    public func testRegisterAndMergeDiscriminatorWithPropertyName(): Unit {
        let discriminator: JsonObject = createJsonObject(HashMap<String, JsonValue>([
            ("propertyName", JsonString("test"))
        ]))

        // // On(mockSchema.schemaNode.tryObjectField("discriminator")).returns(Some(discriminator))

        // LOGGER.debug("testRegisterAndMergeDiscriminatorWithPropertyName.3")

        // 
        // LOGGER.debug("testRegisterAndMergeDiscriminatorWithPropertyName.4")

        // //On(mockSchema.schemaLocation).returns(schemaLocationMock)
        // LOGGER.debug("testRegisterAndMergeDiscriminatorWithPropertyName.5")

    //     On(mockDiscriminatorContext.getDiscriminatorForSchemaLocation(schemaLocationMock)).returns(Some(discriminator))
    
        
    //     try {
    //         BaseJsonValidator.registerAndMergeDiscriminator(
    //             mockDiscriminatorContext,
    //             discriminator,
    //             mockSchema,
    //             JsonNodePath.root(PathType.JSON_POINTER)
    //         )
    //         println("testRegisterAndMergeDiscriminatorWithPropertyName.1")
    //         @Fail("Expected exception not thrown")
    //         println("testRegisterAndMergeDiscriminatorWithPropertyName.2")
    //     } catch (e: JsonSchemaException) {
    //         println("testRegisterAndMergeDiscriminatorWithPropertyName.3: e = ${e}")
    //         @Assert(e.message.contains("attempts redefining the discriminator property"), true)
    //     }
    }

    // @TestCase
    // public func testRegisterAndMergeDiscriminatorWithMapping(): Unit {
    //     let rootDiscriminator = createJsonObject(HashMap<String, JsonValue>())

    //     let nestedDiscriminatorChild = createJsonObject(HashMap<String, JsonValue>([
    //         ("key1", JsonString("value1"))
    //     ]))

    //     let nestedDiscriminator = createJsonObject(HashMap<String, JsonValue>([
    //         ("mapping", nestedDiscriminatorChild)
    //     ]))
    //     @On(mockSchema.schemaNode.tryObjectField("discriminator")).returns(Some(nestedDiscriminator))
    //     //@On(mockDiscriminatorContext.getDiscriminatorForPath(mockSchema.schemaLocation)).returns(Some(rootDiscriminator))
        
    //     BaseJsonValidator.registerAndMergeDiscriminator(
    //         mockDiscriminatorContext,
    //         rootDiscriminator,
    //         mockSchema,
    //         JsonNodePath.root(PathType.JSON_POINTER)
    //     )
        
    //     @Assert(rootDiscriminator.get("mapping").isSome(), true)
    //     let mapping = rootDiscriminator.get("mapping").getOrThrow().asObject()
    //     @Assert(mapping.get("key1").isSome(), true)
    // }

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
        let discriminatorMapping = createJsonObject(HashMap<String, JsonValue>([
            ("test", JsonString("#/fragment"))
        ]))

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
        let discriminatorMapping = createJsonObject(HashMap<String, JsonValue>([
            ("test", JsonString("#/fragment"))
        ]))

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
        let discriminatorMapping = createJsonObject(HashMap<String, JsonValue>([
            ("key1", JsonString("/fragment1")),
            ("key2", JsonString("/fragment2"))
        ]))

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
        let discriminatorMapping = createJsonObject(HashMap<String, JsonValue>([
            ("key1", JsonString("/fragment1")),
            ("key2", JsonString("/fragment2"))
        ]))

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
}