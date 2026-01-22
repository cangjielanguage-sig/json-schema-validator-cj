package jsonschemavalidator

import std.unittest.AssertIntermediateException
import std.unittest.AssertException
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
import stdx.FCMPString
import stdx.StringCacheManager

@Test
public class DisallowUnknownKeywordFactoryTest {
    @TestCase
    public func throwsInvalidSchemaExceptionWithMessage(): Unit {
        let factory = DisallowUnknownKeywordFactory()
        @AssertThrows[InvalidSchemaException]({
            factory.getKeyword(StringCacheManager.intern("unknownKeyword"), ValidationContext(JsonMetaSchema.getV201909(), JsonSchemaFactory.getInstance(VersionFlag.V201909), SchemaValidatorsConfig.builder().build()))
        })
    }

    // cjlint-ignore -start !G.OTH.03
    @TestCase
    public func getSchemaShouldThrowForUnknownKeywords(): Unit {
        let meta = JsonMetaSchema
            .builder("https://example.org/custom", JsonMetaSchema.getV202012())
            .unknownKeywordFactory(DisallowUnknownKeywordFactory())
            .build()
        let factory = JsonSchemaFactory
            .builder(JsonSchemaFactory.getInstance(VersionFlag.V202012))
            .defaultMetaSchemaIri(meta.getIri())
            .metaSchema(meta)
            .build()
        let schemaData = ##"{
  "equals": "world"
}"##
        @AssertThrows[InvalidSchemaException]({ factory.getSchema(schemaData) })
    }
    // cjlint-ignore -end !G.OTH.03
}
