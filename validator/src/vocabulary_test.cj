package jsonschemavalidator

import std.unittest.*
import std.unittest.mock.*
import std.unittest.testmacro.*
import std.unittest.mock.mockmacro.*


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