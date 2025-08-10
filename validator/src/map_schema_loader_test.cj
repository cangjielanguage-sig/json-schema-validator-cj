package jsonschemavalidator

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
import std.io.InputStream
import std.io.StringReader

@Test
public class MapSchemaLoaderTest {
    // cjlint-ignore -start !G.OTH.03
    @TestCase
    public func mappingsWithTwoFunctions(): Unit {
        let mappings = HashMap<String, () -> String>(
            [
                ("http://ex.org/test.json", {=> "test"}),
                ("http://ex.org/hello.json", {=> "hello"})
            ]
        )

        let loader = MapSchemaLoader(
            {iri: String => mappings.get(iri) ?? Option.None},
            {obj: Any => (obj as () -> String).getOrThrow()()}
        )

        let source = loader.loadSchema(AbsoluteIri.of("http://ex.org/test.json")).getOrThrow()
        @Assert("test", StringReader(source()).readToEnd())

        @Assert(true, loader.loadSchema(AbsoluteIri.of("http://ex.org/not-found.json")).isNone())
    }

    @TestCase
    public func mappingsWithOneFunction(): Unit {
        let source = MapSchemaLoader({iri: String => "schema"})
            .loadSchema(AbsoluteIri.of("http://ex.org/test.json"))
            .getOrThrow()
        @Assert("schema", StringReader(source()).readToEnd())
    }
    // cjlint-ignore -end !G.OTH.03
}
