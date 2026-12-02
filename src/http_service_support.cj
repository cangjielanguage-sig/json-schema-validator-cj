package jsonschemavalidator

import stdx.net.http.Client
import stdx.net.http.ClientBuilder
import stdx.net.http.HttpRequestDistributor
import stdx.net.http.HttpRequestHandler
import stdx.net.http.Server
import stdx.net.http.ServerBuilder
import stdx.net.http.HttpContext
import stdx.log.LogLevel
import std.fs.File
import jsonschemavalidator.utils.FileUtil

/**
 * 仅供单元/一致性测试使用的本地 HTTP 文件服务（默认 `127.0.0.1:1234`）。
 * 无鉴权且按原始请求路径直接读取本地文件，仅应指向测试资源目录，
 * 不适用于生产环境（SEC-L5 / #112：路径穿越防护见 isUnsafeRemotePath）。
 */
public class HttpServiceSupport {
    private let server: Server

    public init(host!: String = "127.0.0.1", port!: UInt16 = 1234) {
        server = ServerBuilder().addr(host).port(port).distributor(JsonFilesDistributor()).build()
        server.logger.level = LogLevel.ERROR
    }

    public func start(): Unit {
        spawn {
            server.serve()
        }
    }

    public func stop(): Unit {
        server.close()
    }

    public static func test(url: String): String {
        let client = ClientBuilder().build()

        let response = client.get(url)
        let buffer = Array<UInt8>(1024, {_ => 0})
        let lenth = response.body.read(buffer)
        String.fromUtf8(buffer.slice(0, lenth))
    }

    /**
     * Path-traversal guard for the bundled test HTTP service. The raw request
     * path is joined into file system paths by JsonFilesHandler, so anything
     * carrying a parent-directory segment, a backslash (Windows separator or
     * separator-lookalike) or a NUL byte must be refused before it can reach
     * the file system (SEC-L5 / #112). Exposed for regression tests.
     */
    public static func isUnsafeRemotePath(path: String): Bool {
        return path.contains("..") || path.contains('\\') || path.contains('\0')
    }
}

private class JsonFilesDistributor <: HttpRequestDistributor {
    public func register(_: String, _: HttpRequestHandler): Unit {}

    public func distribute(path: String): HttpRequestHandler {
        JsonFilesHandler(path)
    }
}

private class JsonFilesHandler <: HttpRequestHandler {
    private let path: String

    public init(path: String) {
        this.path = path
    }

    public func handle(httpContext: HttpContext): Unit {
        // The raw request path is joined into file system paths below; reject
        // any traversal attempt before touching the file system.
        if (HttpServiceSupport.isUnsafeRemotePath(path)) {
            httpContext.responseBuilder.status(404).body("Not found: ${path}")
            return ()
        }
        if (path.endsWith(".json") || path.startsWith("/draft") || path.endsWith("/schema")) {
            if (let Some(body) <- FileUtil.readAllText("test/suite/remotes/${path}")) {
                httpContext.responseBuilder.header("content-type", "application/json").status(200).body(body)
                return ()
            }
            if (let Some(body) <- FileUtil.readAllText("test/resources/${path}")) {
                httpContext.responseBuilder.header("content-type", "application/json").status(200).body(body)
                return ()
            }
        }
        httpContext.responseBuilder.status(404).body("Not found: ${path}")
    }
}
