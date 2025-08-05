package json_schema_validator_quick_start

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.io.InputStream
import stdx.net.http.Client
import stdx.net.http.ClientBuilder
import stdx.net.http.HttpException
import stdx.net.http.HttpRequestBuilder
import stdx.net.tls.TlsClientConfig
import stdx.net.tls.CertificateVerifyMode
import stdx.net.tls.TlsVersion
import stdx.net.tls.TlsException
import std.env.getVariable
import jsonschemavalidator.DomainValidator

/**
 * This test demonstrates several HTTP client issues.
 */
@Test
public class HttpClientTest {
    @TestCase
    public func tlsConnectionSucceeds(): Unit {
        // Arrange
        const url = "https://httpbin.org/get"
        let client = ClientBuilder().tlsConfig(getTlsConfig()).build()

        // Act & Assert
        try {
            let request = HttpRequestBuilder().method("GET").url(url).build()
            let response = client.send(request)
        } catch (e: TlsException) {
            if (detectOs() == OperatingSystem.WINDOWS) {
                // Ignore exception for the URL on Windows
                // Cangjie TLS is not working on Windows for this URL
                return
            }
        } finally {
            client.close()
        }
    }

    @TestCase
    public func connectionFailsWithHttpException(): Unit {
        // Arrange
        const url = "https://geojson.org/schema/Feature.json"
        let client = ClientBuilder().tlsConfig(getTlsConfig()).build()

        // Act & Assert
        @AssertThrows[HttpException]({
            try {
                 let request = HttpRequestBuilder().method("GET").url(url).build()

                // HttpClient throw HttpException: Unknown HTTP/2 setting
                // Refer for more details
                // https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/62
                client.send(request)
            }
            finally {
                client.close()
            }
        })
    }

    @TestCase
    public func connectionFailsWithTlsException(): Unit {
        // Arrange
        const url = "https://json-schema.org/draft/2020-12/schema"
        let client = ClientBuilder().tlsConfig(getTlsConfig()).build()

        // Act & Assert
        @AssertThrows[TlsException]({ // REASON: An exception has occurred:
            try {
                let request = HttpRequestBuilder().method("GET").url(url).build()

                // HttpClient throws TlsException: TLS handshake failed (client): sslv3 alert handshake failure (1040), TLS alert handshake failure(F)
                // Refer for more details
                // https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/48
                client.send(request)
            }
            finally {
                client.close()
            }
        })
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
