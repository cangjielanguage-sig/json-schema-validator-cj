package jsonschemavalidator

import std.collection.HashMap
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
import std.unittest.testmacro.Assert
import std.unittest.testmacro.AssertThrows
import std.unittest.testmacro.Fail
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import stdxlocal.encoding.json.JsonValue
import std.io.ByteBuffer

// cjlint-ignore -start !G.OTH.03
@Test
public class JsonSchemaFactoryTest {
    @TestCase
    public func normalizeCanonicalUris(): Unit {
        @Assert(SchemaId.V202012, JsonSchemaFactory.normalizeMetaSchemaUri(SchemaId.V202012))
        @Assert(SchemaId.V201909, JsonSchemaFactory.normalizeMetaSchemaUri(SchemaId.V201909))
        @Assert(SchemaId.V7, JsonSchemaFactory.normalizeMetaSchemaUri(SchemaId.V7))
        @Assert(SchemaId.V6, JsonSchemaFactory.normalizeMetaSchemaUri(SchemaId.V6))
        @Assert(SchemaId.V4, JsonSchemaFactory.normalizeMetaSchemaUri(SchemaId.V4))
    }

    @TestCase
    public func normalizeUnnormalizedUris(): Unit {
        @Assert(SchemaId.V202012, JsonSchemaFactory.normalizeMetaSchemaUri("http://json-schema.org/draft/2020-12/schema#"))
        @Assert(SchemaId.V201909, JsonSchemaFactory.normalizeMetaSchemaUri("https://json-schema.org/draft/2019-09/schema"))
        @Assert(SchemaId.V7, JsonSchemaFactory.normalizeMetaSchemaUri("http://json-schema.org/draft-07/schema#"))
        @Assert(SchemaId.V6, JsonSchemaFactory.normalizeMetaSchemaUri("http://json-schema.org/draft-06/schema"))
        @Assert(SchemaId.V4, JsonSchemaFactory.normalizeMetaSchemaUri("https://json-schema.org/draft-04/schema"))

        // Extra cases to cover branches when not equal to canonical IDs
        @Assert(SchemaId.V7, JsonSchemaFactory.normalizeMetaSchemaUri("https://json-schema.org/draft-07/schema"))
        @Assert(SchemaId.V201909, JsonSchemaFactory.normalizeMetaSchemaUri("http://json-schema.org/draft/2019-09/schema#"))
    }

    @TestCase
    public func normalizeUnrecognizedUris(): Unit {
        let unknownDraft = "https://json-schema.org/draft/2018-11/schema"
        @Assert(unknownDraft, JsonSchemaFactory.normalizeMetaSchemaUri(unknownDraft))

        let other = "https://example.com/other"
        @Assert(other, JsonSchemaFactory.normalizeMetaSchemaUri(other))

        let empty = ""
        @Assert(empty, JsonSchemaFactory.normalizeMetaSchemaUri(empty))
    }

    private func buildFactoryWithMeta(metaIri: String): JsonSchemaFactory {
        let meta = JsonMetaSchema.builder(metaIri, JsonMetaSchema.getV201909()).build()
        return JsonSchemaFactory
            .builder(JsonSchemaFactory.getInstance(VersionFlag.V201909))
            .defaultMetaSchemaIri(meta.getIri())
            .metaSchema(meta)
            .build()
    }

    @TestCase
    public func newJsonSchemaAndGetSchemaLocationNone(): Unit {
        let factory = buildFactoryWithMeta("https://example.org/meta")
        let cfg = SchemaValidatorsConfig.builder().preloadJsonSchemas(false).build()
        let schema = factory.getSchema(##"{"type":"object"}"##, cfg)
        @Assert(true, schema.getSchemaLocation() == SchemaLocation.DOCUMENT)
    }

    @TestCase
    public func newJsonSchemaPreloadTrueExecutes(): Unit {
        let factory = buildFactoryWithMeta("https://example.org/meta2")
        let cfg = SchemaValidatorsConfig.builder().preloadJsonSchemas(true).build()
        let schema = factory.getSchema(##"{"type":"object"}"##, cfg)
        @Assert(true, schema.getSchemaLocation() == SchemaLocation.DOCUMENT)
    }

    @TestCase
    public func getMetaSchemaCacheMissThenHit(): Unit {
        let factory = buildFactoryWithMeta("https://example.org/meta3")
        let cfg = SchemaValidatorsConfig.builder().build()
        let first = factory.getMetaSchema(SchemaId.V202012, cfg)
        let second = factory.getMetaSchema(SchemaId.V202012, cfg)
        @Assert(first.toString(), second.toString())
    }

    @TestCase
    public func getMetaSchemaOrDefaultUnknownTypeThrows(): Unit {
        let factory = buildFactoryWithMeta("https://example.org/meta4")
        let cfg = SchemaValidatorsConfig.builder().build()
        @AssertThrows[JsonSchemaException]({
            factory.getSchema(##"{"$schema": {}}"##, cfg)
        })
    }

    @TestCase
    public func readTreeStringOverloads(): Unit {
        let factory = buildFactoryWithMeta("https://example.org/meta5")
        let cfg = SchemaValidatorsConfig.builder().build()
        let s1 = factory.getSchema(##"{"type":"object"}"##, cfg)
        let s2 = factory.getSchema(##"{"type":"object"}"##)
        let s3 = factory.getSchema(##"{"type":"object"}"##, InputFormat.JSON, cfg)
        let s4 = factory.getSchema(##"{"type":"object"}"##, InputFormat.JSON)
        @Assert(true, s1.getSchemaLocation() == SchemaLocation.DOCUMENT)
        @Assert(true, s2.getSchemaLocation() == SchemaLocation.DOCUMENT)
        @Assert(true, s3.getSchemaLocation() == SchemaLocation.DOCUMENT)
        @Assert(true, s4.getSchemaLocation() == SchemaLocation.DOCUMENT)
    }

    @TestCase
    public func readTreeInputStreamOverloads(): Unit {
        let factory = buildFactoryWithMeta("https://example.org/meta6")
        let cfg = SchemaValidatorsConfig.builder().build()
        let buf = ByteBuffer(##"{"type":"object"}"##.toArray())
        let s1 = factory.getSchema(buf, cfg)
        let s2 = factory.getSchema(ByteBuffer(##"{"type":"object"}"##.toArray()))
        @Assert(true, s1.getSchemaLocation() == SchemaLocation.DOCUMENT)
        @Assert(true, s2.getSchemaLocation() == SchemaLocation.DOCUMENT)
    }

    @TestCase
    public func getSchemaBySchemaLocationRootAndPointer(): Unit {
        let meta = JsonMetaSchema.builder("https://example.org/meta7", JsonMetaSchema.getV202012()).build()

        let schemaText = ##"{
          "$schema": "https://example.org/meta7",
          "type": "object",
          "properties": { "foo": {"type":"string"} }
        }"##

        let map = HashMap<String, String>([("mem://schema.json", schemaText)])
        let factory = JsonSchemaFactory
            .builder(JsonSchemaFactory.getInstance(VersionFlag.V202012))
            .defaultMetaSchemaIri(meta.getIri())
            .metaSchema(meta)
            .schemaLoaders(SchemaLoaders.builder().schemas(map))
            .build()
        let cfg = SchemaValidatorsConfig.builder().build()

        let rootLoc = SchemaLocation.of("mem://schema.json")
        let rootSchema = factory.getSchema(rootLoc, cfg)
        @Assert("mem://schema.json", rootSchema.getSchemaLocation().getAbsoluteIri().toString())

        let ptrLoc = SchemaLocation.of("mem://schema.json#/properties/foo")
        let subSchema = factory.getSchema(ptrLoc, cfg)
        let fragment = subSchema.getSchemaLocation().getFragment()
        let parts = fragment.split("/")
        @Assert("foo", parts[parts.size - 1])
    }

    @TestCase
    public func constructorThrowsOnEmptyDefaultMeta(): Unit {
        @AssertThrows[IllegalArgumentException]({
            JsonSchemaFactory.builder().build()
        })
    }

    @TestCase
    public func constructorThrowsOnEmptyMetaSchemas(): Unit {
        @AssertThrows[IllegalArgumentException]({
            JsonSchemaFactory.builder().defaultMetaSchemaIri("https://example.org/meta").build()
        })
    }

    @TestCase
    public func constructorThrowsWhenDefaultMetaMissing(): Unit {
        let other = JsonMetaSchema.builder("https://other.example/meta", JsonMetaSchema.getV201909()).build()
        @AssertThrows[IllegalArgumentException]({
            JsonSchemaFactory.builder()
                .defaultMetaSchemaIri("https://example.org/meta")
                .metaSchema(other)
                .build()
        })
    }

    @TestCase
    public func createValidationContextEnablesDiscriminator(): Unit {
        let meta = JsonMetaSchema
            .builder("https://example.org/meta-disc", JsonMetaSchema.getV201909())
            .keyword(TestDiscriminatorKeyword())
            .build()
        let factory = JsonSchemaFactory
            .builder(JsonSchemaFactory.getInstance(VersionFlag.V201909))
            .defaultMetaSchemaIri(meta.getIri())
            .metaSchema(meta)
            .build()
        let cfg = SchemaValidatorsConfig.builder().discriminatorKeywordEnabled(false).build()
        let schema = factory.getSchema(##"{}"##, cfg)
        @Assert(true, schema.getValidationContext().getConfig().isDiscriminatorKeywordEnabled())
    }

    @TestCase
    public func loadSchemaCacheHitAndDisabled(): Unit {
        let meta = JsonMetaSchema.builder("https://example.org/meta-cache", JsonMetaSchema.getV201909()).build()
        let schemaText = ##"{ "$schema": "https://example.org/meta-cache", "type": "object" }"##
        let map = HashMap<String, String>([("mem://cache.json", schemaText)])
        // With cache enabled (default): hit on second call
        let factoryCached = JsonSchemaFactory
            .builder(JsonSchemaFactory.getInstance(VersionFlag.V201909))
            .defaultMetaSchemaIri(meta.getIri())
            .metaSchema(meta)
            .schemaLoaders(SchemaLoaders.builder().schemas(map))
            .build()
        let cfg = SchemaValidatorsConfig.builder().build()
        let loc = SchemaLocation.of("mem://cache.json")
        let s1 = factoryCached.getSchema(loc, cfg)
        let s2 = factoryCached.getSchema(loc, cfg)
        @Assert(s1.getSchemaLocation().toString(), s2.getSchemaLocation().toString())

        // With cache disabled: still succeeds but exercises else branch
        let factoryNoCache = JsonSchemaFactory
            .builder(JsonSchemaFactory.getInstance(VersionFlag.V201909))
            .defaultMetaSchemaIri(meta.getIri())
            .metaSchema(meta)
            .schemaLoaders(SchemaLoaders.builder().schemas(map))
            .enableSchemaCache(false)
            .build()
        let nc = factoryNoCache.getSchema(loc, cfg)
        @Assert(loc.toString(), nc.getSchemaLocation().toString())
    }

    @TestCase
    public func getMappedSchemaThrowsOnMissingResource(): Unit {
        let meta = JsonMetaSchema.builder("https://example.org/meta-miss", JsonMetaSchema.getV201909()).build()
        let factory = JsonSchemaFactory
            .builder(JsonSchemaFactory.getInstance(VersionFlag.V201909))
            .defaultMetaSchemaIri(meta.getIri())
            .metaSchema(meta)
            .build()
        let missing = SchemaLocation.of("mem://does-not-exist.json")
        let cfg = SchemaValidatorsConfig.builder().build()
        @AssertThrows[JsonSchemaException]({ factory.getSchema(missing, cfg) })
    }

    @TestCase
    public func withMetaSchemaSwitchesContext(): Unit {
        let metaA = JsonMetaSchema.builder("https://example.org/metaA", JsonMetaSchema.getV201909()).build()
        let metaB = JsonMetaSchema.builder("https://example.org/metaB", JsonMetaSchema.getV201909()).build()
        let factory = JsonSchemaFactory
            .builder(JsonSchemaFactory.getInstance(VersionFlag.V201909))
            .defaultMetaSchemaIri(metaA.getIri())
            .metaSchema(metaA)
            .metaSchema(metaB)
            .build()
        let cfg = SchemaValidatorsConfig.builder().build()
        let schema = ##"{"$schema": "https://example.org/metaB", "type": "string"}"##
        let result = factory.getSchema(schema, cfg)
        @Assert(metaB.getIri(), result.getValidationContext().getMetaSchema().getIri())
    }

    @TestCase
    public func jsonValueOverloads(): Unit {
        let meta = JsonMetaSchema.builder("https://example.org/meta-json", JsonMetaSchema.getV201909()).build()
        let factory = JsonSchemaFactory
            .builder(JsonSchemaFactory.getInstance(VersionFlag.V201909))
            .defaultMetaSchemaIri(meta.getIri())
            .metaSchema(meta)
            .build()
        let node = factory.readTree(##"{"type":"object"}"##, inputFormat: InputFormat.JSON)
        let loc = SchemaLocation.DOCUMENT
        let sLocCfg = factory.getSchema(loc, node, SchemaValidatorsConfig.builder().build())
        let sLoc = factory.getSchema(loc, node)
        let sCfg = factory.getSchema(node, SchemaValidatorsConfig.builder().build())
        let sDef = factory.getSchema(node)
        @Assert(true, sLocCfg.getSchemaLocation() == loc)
        @Assert(true, sLoc.getSchemaLocation() == loc)
        @Assert(true, sCfg.getSchemaLocation() == SchemaLocation.DOCUMENT)
        @Assert(true, sDef.getSchemaLocation() == SchemaLocation.DOCUMENT)
    }
}
// cjlint-ignore -end !G.OTH.03

class TestDiscriminatorKeyword <: Keyword {
    public func getValue(): String {
        "discriminator"
    }
    public func newValidator(_: SchemaLocation, _: JsonNodePath, _: JsonValue, _: ?JsonSchema, _: ValidationContext): ?JsonValidator {
        Option<JsonValidator>.None
    }
}
