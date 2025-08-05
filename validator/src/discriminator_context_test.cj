package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail
import stdx.encoding.json.JsonObject

// cjlint-ignore -start !G.OTH.03 http://domain.tld is public url, hard-coded in the program

@Test
public class DiscriminatorContextTest {
    // cjlint-ignore -start !G.OTH.03
    let absoluteIri = AbsoluteIri.of("https://example.com/schema.json") // cjlint-ignore -end !G.OTH.03

    let jsonPointer = JsonNodePath.root(PathType.URI_REFERENCE)

    @TestCase
    public func testNewContextIsNotActive(): Unit {
        let context = DiscriminatorContext()
        @Assert(context.isActive(), false)
        @Assert(context.isDiscriminatorMatchFound(), false)
        @Assert(context.isDiscriminatorIgnore(), false)
    }

    @TestCase
    public func testRegisterDiscriminator(): Unit {
        let context = DiscriminatorContext()
        let schemaLocation = SchemaLocation(absoluteIri, jsonPointer)
        let discriminator = JsonObject()

        context.registerDiscriminator(schemaLocation, discriminator)
        @Assert(context.isActive(), true)
    }

    @TestCase
    public func testGetDiscriminatorForPathWithSchemaLocation(): Unit {
        let context = DiscriminatorContext()
        let schemaLocation = SchemaLocation(absoluteIri, jsonPointer)
        let discriminator = JsonObject()

        context.registerDiscriminator(schemaLocation, discriminator)

        let result = context.getDiscriminatorForSchemaLocation(schemaLocation)
        @Assert(result.isSome(), true)
        if (let Some(retrieved) <- result) {
            // Since JsonObject doesn't have equals, we verify it's not null
            @Assert(retrieved.toString(), "{}")
        } else {
            @Fail("result is not a Some")
        }
    }

    @TestCase
    public func testGetDiscriminatorForPathWithString(): Unit {
        let context = DiscriminatorContext()
        let schemaLocation = SchemaLocation(absoluteIri, jsonPointer)
        let discriminator = JsonObject()

        context.registerDiscriminator(schemaLocation, discriminator)

        // Test with the same key format that registerDiscriminator uses
        let result = context.getDiscriminatorForPath("#${schemaLocation.getFragment()}")
        @Assert(result.isSome(), true)
    }

    @TestCase
    public func testGetDiscriminatorForNonExistentPath(): Unit {
        let context = DiscriminatorContext()

        let result = context.getDiscriminatorForPath("nonexistent")
        @Assert(result.isSome(), false)
    }

    @TestCase
    public func testMarkMatch(): Unit {
        let context = DiscriminatorContext()
        @Assert(context.isDiscriminatorMatchFound(), false)

        context.markMatch()
        @Assert(context.isDiscriminatorMatchFound(), true)
    }

    @TestCase
    public func testMarkIgnore(): Unit {
        let context = DiscriminatorContext()
        @Assert(context.isDiscriminatorIgnore(), false)

        context.markIgnore()
        @Assert(context.isDiscriminatorIgnore(), true)
    }

    @TestCase
    public func testMarkMatchAndIgnore(): Unit {
        let context = DiscriminatorContext()

        context.markMatch()
        context.markIgnore()

        @Assert(context.isDiscriminatorMatchFound(), true)
        @Assert(context.isDiscriminatorIgnore(), true)
    }

    @TestCase
    public func testMultipleDiscriminators(): Unit {
        let context = DiscriminatorContext()
        let schemaLocation1 = SchemaLocation(absoluteIri, jsonPointer)
        let schemaLocation2 = SchemaLocation(absoluteIri, jsonPointer)
        let discriminator1 = JsonObject()
        let discriminator2 = JsonObject()

        context.registerDiscriminator(schemaLocation1, discriminator1)
        context.registerDiscriminator(schemaLocation2, discriminator2)

        @Assert(context.isActive(), true)

        // Both discriminators should be retrievable
        let result1 = context.getDiscriminatorForSchemaLocation(schemaLocation1)
        @Assert(result1.isSome(), true)

        let result2 = context.getDiscriminatorForSchemaLocation(schemaLocation2)
        @Assert(result2.isSome(), true)
    }

    @TestCase
    public func testOverwriteDiscriminator(): Unit {
        let context = DiscriminatorContext()
        let schemaLocation = SchemaLocation(absoluteIri, jsonPointer)
        let discriminator1 = JsonObject()
        let discriminator2 = JsonObject()

        // Register first discriminator
        context.registerDiscriminator(schemaLocation, discriminator1)
        let result1 = context.getDiscriminatorForSchemaLocation(schemaLocation)
        @Assert(result1.isSome(), true)

        // Register second discriminator with same location (should overwrite)
        context.registerDiscriminator(schemaLocation, discriminator2)
        let result2 = context.getDiscriminatorForSchemaLocation(schemaLocation)
        @Assert(result2.isSome(), true)

        @Assert(context.isActive(), true)
    }

    @TestCase
    public func testStringPathLookup(): Unit {
        let context = DiscriminatorContext()
        let discriminator = JsonObject()

        // Manually add discriminator with string key
        let schemaLocation = SchemaLocation(absoluteIri, jsonPointer)
        context.registerDiscriminator(schemaLocation, discriminator)

        // Test string-based lookup
        let result = context.getDiscriminatorForPath("#${schemaLocation.getFragment()}")
        @Assert(result.isSome(), true)
    }

    @TestCase
    public func testStateIndependence(): Unit {
        let context = DiscriminatorContext()

        // Test that match and ignore states are independent
        context.markMatch()
        @Assert(context.isDiscriminatorMatchFound(), true)
        @Assert(context.isDiscriminatorIgnore(), false)

        context.markIgnore()
        @Assert(context.isDiscriminatorMatchFound(), true)
        @Assert(context.isDiscriminatorIgnore(), true)
    }

    @TestCase
    public func testActiveStateTransition(): Unit {
        let context = DiscriminatorContext()

        // Initially not active
        @Assert(context.isActive(), false)

        // Becomes active after registering discriminator
        let schemaLocation = SchemaLocation(absoluteIri, jsonPointer)
        let discriminator = JsonObject()
        context.registerDiscriminator(schemaLocation, discriminator)
        @Assert(context.isActive(), true)
    }

    @TestCase
    public func testContextAfterOperations(): Unit {
        let context = DiscriminatorContext()
        let schemaLocation = SchemaLocation(absoluteIri, jsonPointer)
        let discriminator = JsonObject()

        // Perform various operations
        context.registerDiscriminator(schemaLocation, discriminator)
        context.markMatch()
        context.markIgnore()

        // Verify final state
        @Assert(context.isActive(), true)
        @Assert(context.isDiscriminatorMatchFound(), true)
        @Assert(context.isDiscriminatorIgnore(), true)

        let result = context.getDiscriminatorForSchemaLocation(schemaLocation)
        @Assert(result.isSome(), true)
    }
}
