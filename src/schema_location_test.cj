package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import stdxlocal.StringCacheManager

@Test
public class SchemaLocationTest {
    // cjlint-ignore -start !G.OTH.03

    @TestCase
    public func testOfIriAndFragment(): Unit {
        let loc = SchemaLocation.of("http://example.com/schema", "/foo/bar")
        @Assert(loc.getAbsoluteIri().toString(), "http://example.com/schema")
        @Assert(loc.getJsonPointer().toString(), "/foo/bar")
        @Assert(loc.getFragment(), "/foo/bar")
        @Assert(loc.toString(), "http://example.com/schema#/foo/bar")
    }

    @TestCase
    public func testOfSingleString(): Unit {
        let loc = SchemaLocation.of("http://example.com/schema#/foo/bar")
        @Assert(loc.getAbsoluteIri().toString(), "http://example.com/schema")
        @Assert(loc.getJsonPointer().toString(), "/foo/bar")
        @Assert(loc.getFragment(), "/foo/bar")
        @Assert(loc.toString(), "http://example.com/schema#/foo/bar")
    }

    @TestCase
    public func testEqualityAndHashCode(): Unit {
        let loc1 = SchemaLocation.of("http://example.com/schema#/foo/bar")
        let loc2 = SchemaLocation.of("http://example.com/schema", "/foo/bar")
        let loc3 = SchemaLocation.of("http://example.com/schema#/foo/baz")
        @Assert(loc1 == loc2, true)
        @Assert(loc1 == loc3, false)
        @Assert(loc1.hashCode() == loc2.hashCode(), true)
    }

    @TestCase
    public func testAppendAndParent(): Unit {
        let loc = SchemaLocation.of("http://example.com/schema#/foo")
        let appended = loc.append(StringCacheManager.intern("bar"))
        @Assert(appended.getJsonPointer().toString(), "/foo/bar")
        @Assert(appended.toString(), "http://example.com/schema#/foo/bar")
        let parent = appended.parent()
        @Assert(parent.getJsonPointer().toString(), "/foo")
        @Assert(parent.toString(), "http://example.com/schema#/foo")
    }

    @TestCase
    public func testRootFragment(): Unit {
        let loc = SchemaLocation.of("http://example.com/schema#/")
        @Assert(loc.getFragment(), String.empty)
        @Assert(loc.getJsonPointer().toString(), String.empty)
        @Assert(loc.toString(), "http://example.com/schema#")
    }

    @TestCase
    public func testResolve(): Unit {
        let base = SchemaLocation.of("http://example.com/schema#/foo/bar")
        let resolved = base.resolve("other.json#/baz")
        @Assert(resolved.getAbsoluteIri().toString(), "http://example.com/other.json")
        @Assert(resolved.getJsonPointer().toString(), "/baz")
        @Assert(resolved.getFragment(), "/baz")
        @Assert(resolved.toString(), "http://example.com/other.json#/baz")
    }

    // cjlint-ignore -end
}
