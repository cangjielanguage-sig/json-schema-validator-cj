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
import stdx.FCMPString
import stdx.StringCacheManager
@Test
public class VocabularyTest {
    @TestCase
    public func testEquality(): Unit {
        let voc = Vocabulary(StringCacheManager.intern("voc1"), [AnnotationKeyword("example1")])

        var vocAnother = Vocabulary(StringCacheManager.intern("voc2"), [AnnotationKeyword("example1")])
        @Assert(false, voc == vocAnother)

        vocAnother = Vocabulary(StringCacheManager.intern("voc1"), [AnnotationKeyword("example2")])
        @Assert(false, voc == vocAnother)

        vocAnother = Vocabulary(StringCacheManager.intern("voc1"), [AnnotationKeyword("example1"), AnnotationKeyword("example2")])
        @Assert(false, voc == vocAnother)

        vocAnother = Vocabulary(StringCacheManager.intern("voc1"), [])
        @Assert(false, voc == vocAnother)

        vocAnother = Vocabulary(StringCacheManager.intern("voc1"), [AnnotationKeyword("example1")])
        @Assert(true, voc == vocAnother)
    }

    @TestCase
    public func testToString(): Unit {
        var voc = Vocabulary(StringCacheManager.intern("voc1"), [])
        @Assert("Vocabulary [iri=voc1, keywords=[]]", voc.toString())

        voc = Vocabulary(StringCacheManager.intern("voc1"), [AnnotationKeyword("example1")])
        @Assert("Vocabulary [iri=voc1, keywords=[Keyword(value: example1)]]", voc.toString())

        voc = Vocabulary(StringCacheManager.intern("voc1"), [AnnotationKeyword("example1"), AnnotationKeyword("example2")])
        @Assert("Vocabulary [iri=voc1, keywords=[Keyword(value: example1), Keyword(value: example2)]]", voc.toString())
    }
}
