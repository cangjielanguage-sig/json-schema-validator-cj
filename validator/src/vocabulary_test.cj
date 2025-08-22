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

@Test
public class VocabularyTest {
    @TestCase
    public func testEquality(): Unit {
        let voc = Vocabulary("voc1", [AnnotationKeyword("example1")])

        var vocAnother = Vocabulary("voc2", [AnnotationKeyword("example1")])
        @Assert(false, voc == vocAnother)

        vocAnother = Vocabulary("voc1", [AnnotationKeyword("example2")])
        @Assert(false, voc == vocAnother)

        vocAnother = Vocabulary("voc1", [AnnotationKeyword("example1"), AnnotationKeyword("example2")])
        @Assert(false, voc == vocAnother)

        vocAnother = Vocabulary("voc1", [])
        @Assert(false, voc == vocAnother)

        vocAnother = Vocabulary("voc1", [AnnotationKeyword("example1")])
        @Assert(true, voc == vocAnother)
    }

    @TestCase
    public func testToString(): Unit {
        var voc = Vocabulary("voc1", [])
        @Assert("Vocabulary [iri=voc1, keywords=[]]", voc.toString())

        voc = Vocabulary("voc1", [AnnotationKeyword("example1")])
        @Assert("Vocabulary [iri=voc1, keywords=[Keyword(value: example1)]]", voc.toString())

        voc = Vocabulary("voc1", [AnnotationKeyword("example1"), AnnotationKeyword("example2")])
        @Assert("Vocabulary [iri=voc1, keywords=[Keyword(value: example1), Keyword(value: example2)]]", voc.toString())
    }
}
