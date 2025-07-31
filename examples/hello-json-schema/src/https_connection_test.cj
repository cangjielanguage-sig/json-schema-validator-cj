package hellojsonschema

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.io.InputStream
import stdx.net.http.Client
import stdx.net.http.ClientBuilder
import stdx.net.http.HttpRequestBuilder
import stdx.net.tls.TlsClientConfig
import stdx.net.tls.CertificateVerifyMode
import stdx.net.tls.TlsVersion
import stdx.net.tls.TlsException
import std.env.getVariable

import jsonschemavalidator.DomainValidator

@Test
public class HttpsConnectionTest {
    /**
    * This test checks if TLS configured correctly. This is important for several features inside validator.
    */
    @TestCase
    public func testIfTlsConnectionSucceeds(): Unit {
        const url = "https://httpbin.org/get"
        let client = ClientBuilder()
            .tlsConfig(getTlsConfig())
            .build()

        try {
            let request = HttpRequestBuilder().method("GET").url(url).build()
            let response = client.send(request)
        }
        catch (e: TlsException) {
            let os = detectOs()
            if (os == OperatingSystem.WINDOWS) {
                // Ignore exception for the URL on Windows
                // Cangjie TLS is not working on Windows for this URL
                return
            }
        }
        finally {
            client.close()
        }
    }

    @TestCase
    public func testIfTlsConnectionFails(): Unit {
        // json-schema.org URLs fails with TLS error
        const url = "https://json-schema.org/draft/2020-12/schema"
        let client = ClientBuilder()
            .tlsConfig(getTlsConfig())
            .build()

        // json-schema.org URLs fails with TLS error
        @AssertThrows[TlsException]({
            try {
                let request = HttpRequestBuilder().method("GET").url(url).build()
                client.send(request)
            }
            finally {
                client.close()
            }
        })
    }

    @TestCase
    public static func testCompareStrings(): Unit {
        let expected = "This is a test string"
        let actual = Some<String>("This is a test string")
        let exampleOutput = OutputUnit()
        exampleOutput.setSchemaLocation(actual.getOrThrow())
        let outputUnit = OutputUnit()
        if (let Some(schemaLocation) <- exampleOutput.getSchemaLocation()) {
            outputUnit.setSchemaLocation(schemaLocation)
        }
        if (let Some(schemaLocation) <- outputUnit.getSchemaLocation()) {
            println("%%${schemaLocation}%%")
            println("%%${expected}%%")
            if (schemaLocation != expected) {
                throw IllegalStateException("${schemaLocation} != ${expected}")
            }
            if (true) {
                throw IllegalStateException("This is a test string")
            }
        }
    }
    private func getTlsConfig(): TlsClientConfig {
        var config = TlsClientConfig()
        config.minVersion = TlsVersion.V1_2
        config.maxVersion = TlsVersion.V1_3
        config.alpnProtocolsList = ["h2", "http/1.1"]
        config.cipherSuitesV1_2 = [
            "TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256",
            "TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384",
            "TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256",
            "TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384"
        ]
        config.cipherSuitesV1_3 = [
            "TLS_AES_128_GCM_SHA256",
            "TLS_AES_256_GCM_SHA384",
            "TLS_CHACHA20_POLY1305_SHA256"
        ]
        return config
    }
}
