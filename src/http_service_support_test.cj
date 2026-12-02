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
import jsonschemavalidator.utils.FileUtil

@Test
public class HttpServiceSupportTest {
    private let service = HttpServiceSupport(port: 1235)

    @BeforeAll
    public func startService(): Unit {
        service.start()
        sleep(50 * Duration.millisecond)
    }

    @AfterAll
    public func stopService(): Unit {
        service.stop()
    }

    @TestCase
    public func returns200ForExistingJsonUnderDraft(): Unit {
        let path = "/draft7/detached-ref.json"
        let url = "http://127.0.0.1:1235${path}"
        let body = HttpServiceSupport.test(url)
        let expected = FileUtil.readAllText("test/suite/remotes/${path}").getOrThrow()
        @Assert(expected, body)
    }

    @TestCase
    public func returns200ForExistingJsonNotUnderDraft(): Unit {
        let path = "/unknownKeyword/my_identifier.json"
        let url = "http://127.0.0.1:1235${path}"
        let body = HttpServiceSupport.test(url)
        let expected = FileUtil.readAllText("test/suite/remotes/${path}").getOrThrow()
        @Assert(expected, body)
    }

    @TestCase
    public func returns404BodyForMissingJson(): Unit {
        let path = "/draft7/not_found.json"
        let url = "http://127.0.0.1:1235${path}"
        let body = HttpServiceSupport.test(url)
        @Assert("Not found: ${path}", body)
    }

    @TestCase
    public func returns404BodyForSchemaDir(): Unit {
        let path = "/id_schema/schema"
        let url = "http://127.0.0.1:1235${path}"
        let body = HttpServiceSupport.test(url)
        @Assert("Not found: ${path}", body)
    }

    @TestCase
    public func traversalGuardRejectsParentSegmentsAndControlChars(): Unit {
        // SEC-L5 / #112 回归：守卫必须拒绝父目录段、反斜杠与 NUL，
        // 合法的 draft 资源路径不受影响。
        @Assert(HttpServiceSupport.isUnsafeRemotePath("../etc/passwd"), true)
        @Assert(HttpServiceSupport.isUnsafeRemotePath("/draft7/../../secret.json"), true)
        @Assert(HttpServiceSupport.isUnsafeRemotePath("/draft7\\..\\secret.json"), true)
        @Assert(HttpServiceSupport.isUnsafeRemotePath("a\u{0000}b"), true)
        @Assert(HttpServiceSupport.isUnsafeRemotePath("/draft7/detached-ref.json"), false)
        @Assert(HttpServiceSupport.isUnsafeRemotePath("/unknownKeyword/my_identifier.json"), false)
    }

    @TestCase
    public func traversalBackslashNeverReturnsFileContent(): Unit {
        // HTTP 级回归：编码反斜杠（%5C）+ ".." 的请求目标——服务端判定
        // 非法请求目标直接拒绝；任何路径形态下都不得回源文件内容
        let body = HttpServiceSupport.test("http://127.0.0.1:1235/draft7%5C..%5Csecret.json")
        @Assert(body, "Invalid request target.")
    }

    @TestCase
    public func traversalDotSegmentsNeverReturnFileContent(): Unit {
        // HTTP 级回归：字面与编码形态的 ".." 穿越段在服务端解码+规范化折叠，
        // 不命中任何被测资源文件；守卫 isUnsafeRemotePath 在原始路径层兜底
        // （单测见 traversalGuardRejectsParentSegmentsAndControlChars）
        @Assert(HttpServiceSupport.test("http://127.0.0.1:1235/draft7/../secret.json"),
            "Not found: /secret.json")
        @Assert(HttpServiceSupport.test("http://127.0.0.1:1235/draft7%2F%2E%2E%2Fsecret.json"),
            "Not found: /secret.json")
    }
}
