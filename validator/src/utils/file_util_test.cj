package jsonschemavalidator.utils

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import std.fs.File

@Test
public class ExtensionsTest {
    @TestCase
    public func fileReadAllTextSuccess(): Unit {
        let path = "../test/suite/remotes/unknownKeyword/my_identifier.json"
        let content = FileUtil.readAllText(path)
        @Assert(true, content.isSome())
        @Assert(true, content.getOrThrow().size > 0)
    }

    @TestCase
    public func fileReadAllTextMissingReturnsNone(): Unit {
        let path = "../test/suite/remotes/unknownKeyword/__missing__.json"
        let content = FileUtil.readAllText(path)
        @Assert(true, content.isNone())
    }
}
