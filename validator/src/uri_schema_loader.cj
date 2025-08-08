package jsonschemavalidator

import std.io.InputStream
import stdx.net.http.ClientBuilder
import stdx.net.http.Client
import stdx.net.tls.TlsClientConfig
import stdx.net.tls.TlsVersion
import stdx.net.tls.CertificateVerifyMode
import stdx.log.Logger
import stdx.log.getGlobalLogger

/**
 * UriSchemaLoader loads schemas from URIs using the scheme to dispatch to file, classpath, or HTTP(S) loaders.
 * 
 * This implementation is suffering from the critical issue
 * Cangjie: HTTP Client throws TlsException - sslv3 alert handshake failure
 *   - https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/48
 * The implementation should be refactored as soon ad the issue be fixed.
 */
public class UriSchemaLoader <: SchemaLoader {
    private static let LOGGER: Logger = getGlobalLogger()
    private static let HTTP_CLIENT = ClientBuilder()
        .tlsConfig(TlsClientConfig()) // Use default TLS config
        //.readTimeout(1 * Duration.second) //TODO: remove this later (default is 60 seconds)
        .build()
    private static let HTTPS_CLIENT = ClientBuilder()
        .tlsConfig(getTlsConfig()) // Use custom TLS config
        //.readTimeout(1 * Duration.second) //TODO: remove this later (default is 60 seconds)
        .build()

    /**
     * Load a schema by AbsoluteIri, returning an InputStreamSource (function returning InputStream).
     */
    public override func loadSchema(iri: AbsoluteIri): ?InputStreamSource {
        let uri = AbsoluteIris.toUri(iri)
        LOGGER.debug("Trying to load schema from ${uri}")
        let schema = iri.getScheme()
        match (schema) {
            case "http" => {
                => HTTP_CLIENT.get(uri).body
            }
            case "https" => {
                => HTTPS_CLIENT.get(uri).body
            }
            case _ => return None
        }
    }

    private static func getTlsConfig(): TlsClientConfig {
        var config = TlsClientConfig()
        config.minVersion = TlsVersion.V1_2
        config.maxVersion = TlsVersion.V1_3
        config.alpnProtocolsList = ["http/1.1"] // "h2" leads to crash with "Unknown HTTP/2 setting"
        config.cipherSuitesV1_2 = [
            "ECDHE-ECDSA-AES256-GCM-SHA384",
            "ECDHE-RSA-AES256-GCM-SHA384",
            "DHE-RSA-AES256-GCM-SHA384",
            "ECDHE-ECDSA-CHACHA20-POLY1305",
            "ECDHE-RSA-CHACHA20-POLY1305",
            "DHE-RSA-CHACHA20-POLY1305",
            "ECDHE-ECDSA-AES128-GCM-SHA256",
            "ECDHE-RSA-AES128-GCM-SHA256",
            "DHE-RSA-AES128-GCM-SHA256",
            "ECDHE-ECDSA-AES256-SHA384",
            "ECDHE-RSA-AES256-SHA384",
            "DHE-RSA-AES256-SHA256",
            "ECDHE-ECDSA-AES128-SHA256",
            "ECDHE-RSA-AES128-SHA256",
            "DHE-RSA-AES128-SHA256",
            "ECDHE-ECDSA-AES256-SHA",
            "ECDHE-RSA-AES256-SHA",
            "DHE-RSA-AES256-SHA",
            "ECDHE-ECDSA-AES128-SHA",
            "ECDHE-RSA-AES128-SHA",
            "DHE-RSA-AES128-SHA",
            "AES256-GCM-SHA384",
            "AES128-GCM-SHA256",
            "AES256-SHA256",
            "AES128-SHA256",
            "AES256-SHA",
            "AES128-SHA"
        ]
        config.cipherSuitesV1_3 = [
            "TLS_AES_256_GCM_SHA384",
            "TLS_CHACHA20_POLY1305_SHA256",
            "TLS_AES_128_GCM_SHA256"
        ]
        config
    }
}
