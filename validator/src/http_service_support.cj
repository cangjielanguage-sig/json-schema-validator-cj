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
        if (path.endsWith(".json") || path.startsWith("/draft") || path.endsWith("/schema")) {
            if (let Some(body) <- FileUtil.readAllText("../test/suite/remotes/${path}")) {
                httpContext.responseBuilder.header("content-type", "application/json").status(200).body(body)
                return ()
            }
            if (let Some(body) <- FileUtil.readAllText("../test/resources/${path}")) {
                httpContext.responseBuilder.header("content-type", "application/json").status(200).body(body)
                return ()
            }
        }
        httpContext.responseBuilder.status(404).body("Not found: ${path}")
    }
}
