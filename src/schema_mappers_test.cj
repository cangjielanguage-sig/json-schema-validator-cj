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
import std.collection.HashMap

@Test
public class SchemaMappersTest {
    // cjlint-ignore -start !G.OTH.03
    @TestCase
    public func testAddGetSizeAndClear(): Unit {
        let mappers = SchemaMappers()
        @Assert(0, mappers.size())
        @Assert(true, mappers.isEmpty())

        mappers.add(PrefixSchemaMapper("http://a/", "https://b/"))
        @Assert(1, mappers.size())
        @Assert(false, mappers.isEmpty())

        let first = mappers.getAt(0)
        @Assert(true, first?.map(AbsoluteIri.of("http://a/x")).isSome())

        mappers.clear()
        @Assert(0, mappers.size())
        @Assert(true, mappers.isEmpty())
    }

    @TestCase
    public func testRemoveAt(): Unit {
        let mappers = SchemaMappers()
        mappers.add(PrefixSchemaMapper("s1:", "t1:"))
        mappers.add(PrefixSchemaMapper("s2:", "t2:"))
        @Assert(2, mappers.size())

        let removed = mappers.removeAt(0)
        @Assert(true, removed?.map(AbsoluteIri.of("s1:foo")).isSome())
        @Assert(1, mappers.size())

        let remain = mappers.getAt(0)
        @Assert(true, remain?.map(AbsoluteIri.of("s2:foo")).isSome())
    }

    @TestCase
    public func testBuilderAddAndBuild(): Unit {
        let b = SchemaMappers.builder().add(PrefixSchemaMapper("http://src/", "https://dst/")).build()
        @Assert(1, b.size())
        @Assert("SchemaMappers(count=1)", b.toString())
    }

    @TestCase
    public func testBuilderWithBuilderMerges(): Unit {
        let b1 = SchemaMappers.builder().add(PrefixSchemaMapper("a:", "b:"))
        let b2 = SchemaMappers.builder().add(PrefixSchemaMapper("c:", "d:"))
        let merged = SchemaMappersBuilder(b1).withBuilder(b2).build()
        @Assert(2, merged.size())
    }

    @TestCase
    public func testMapSchemaMapperWithStaticMap(): Unit {
        let map = HashMap<String, String>([("http://x", "https://y"), ("http://keep", "http://keep2")])
        let mapper = MapSchemaMapper(map)
        @Assert("https://y", mapper.map(AbsoluteIri.of("http://x")).getOrThrow().toString())
        @Assert(true, mapper.map(AbsoluteIri.of("http://x")).isSome())
        @Assert(true, mapper.map(AbsoluteIri.of("http://keep")).isSome())
        @Assert(true, mapper.map(AbsoluteIri.of("http://none")).isNone())
    }

    @TestCase
    public func testMapSchemaMapperWithFunction(): Unit {
        let mapper = MapSchemaMapper({
            s => if (s == "a:") {
                Option.Some("b:")
            } else {
                Option.None
            }
        })
        @Assert(true, mapper.map(AbsoluteIri.of("a:")).isSome())
        @Assert(true, mapper.map(AbsoluteIri.of("c:")).isNone())
    }

    @TestCase
    public func testMapSchemaMapperWithPredicate(): Unit {
        let mapper = MapSchemaMapper({s => s.startsWith("http://")}, {s => Option.Some(s.replace("http://", "https://"))})
        @Assert("https://host/path", mapper.map(AbsoluteIri.of("http://host/path")).getOrThrow().toString())
        @Assert(true, mapper.map(AbsoluteIri.of("ftp://host/path")).isNone())
    }

    @TestCase
    public func testPrefixSchemaMapper(): Unit {
        let srcPrefix = "http://ex.com/api/"
        let dstPrefix = "https://cdn.ex.com/api/"
        let mapper = PrefixSchemaMapper(srcPrefix, dstPrefix)
        @Assert("https://cdn.ex.com/api/v1", mapper.map(AbsoluteIri.of("http://ex.com/api/v1")).getOrThrow().toString())
        @Assert(true, mapper.map(AbsoluteIri.of("http://ex.com/other")).isNone())
    }
    // cjlint-ignore -end !G.OTH.03
}
