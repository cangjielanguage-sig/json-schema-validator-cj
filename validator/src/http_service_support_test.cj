package jsonschemavalidator

import std.collection.Set
import std.collection.HashSet
import std.unittest.Configuration
import std.unittest.KeySkip
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.fail
import std.unittest.testmacro.Assert
import std.unittest.testmacro.AfterAll
import std.unittest.testmacro.BeforeAll
import std.unittest.testmacro.Fail
import std.unittest.testmacro.Skip
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import std.fs.File

@Test
public class HttpServiceSupportTest {
    private let service = HttpServiceSupport()

    @BeforeAll
    public func startService(): Unit {
        service.start()
    }

    @AfterAll
    public func stopService(): Unit {
        service.stop()
    }

    @Skip
    @TestCase
    public func returns200ForExistingJsonUnderDraft(): Unit {
        let path = "/draft7/detached-ref.json"
        let url = "http://127.0.0.1:1234${path}"
        let body = HttpServiceSupport.test(url)
        let expected = File.readAllText("../test/suite/remotes/${path}").getOrThrow()
        @Assert(expected, body)
    }

    @Skip
    @TestCase
    public func returns200ForExistingJsonNotUnderDraft(): Unit {
        let path = "/unknownKeyword/my_identifier.json"
        let url = "http://127.0.0.1:1234${path}"
        let body = HttpServiceSupport.test(url)
        let expected = File.readAllText("../test/suite/remotes/${path}").getOrThrow()
        @Assert(expected, body)
    }

    @TestCase
    public func returns404BodyForMissingJson(): Unit {
        let path = "/draft7/not_found.json"
        let url = "http://127.0.0.1:1234${path}"
        let body = HttpServiceSupport.test(url)
        @Assert("Not found: ${path}", body)
    }

    @TestCase
    public func returns404BodyForSchemaDir(): Unit {
        let path = "/id_schema/schema"
        let url = "http://127.0.0.1:1234${path}"
        let body = HttpServiceSupport.test(url)
        @Assert("Not found: ${path}", body)
    }

    @Skip
    @TestCase
    public func startAndStopOnCustomPort(): Unit {
        let svc = HttpServiceSupport(port: 1235)
        try {
            svc.start()
            let url = "http://127.0.0.1:1235/unknownKeyword/my_identifier.json"
            let body = HttpServiceSupport.test(url)
            let expected = File.readAllText("../test/suite/remotes/unknownKeyword/my_identifier.json").getOrThrow()
            @Assert(expected, body)
        } finally {
            svc.stop()
        }
    }
}
