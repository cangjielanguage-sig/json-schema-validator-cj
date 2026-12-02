package jsonschemavalidator

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase

@Test
public class MapSchemaMapperTest {
    // cjlint-ignore -start !G.OTH.03
    @TestCase
    public func testMapSchemaMapper(): Unit {
        let mapper = MapSchemaMapper(
            {
                iri => iri.startsWith("http://www.example.org/")
            },
            {
                data => data.replace("http://www.example.org/", "http://tes.com/")
            }
        )
        @Assert("http://tes.com/test.json", mapper.map(AbsoluteIri.of("http://www.example.org/test.json")).getOrThrow().toString())
        @Assert(true, mapper.map(AbsoluteIri.of("hXtYtZp://www.example.org/test.json")).isNone())
    }
    // cjlint-ignore -end !G.OTH.03
}
