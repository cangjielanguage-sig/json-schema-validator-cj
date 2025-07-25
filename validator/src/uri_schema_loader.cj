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
 */
public class UriSchemaLoader <: SchemaLoader {
    private static let LOGGER: Logger = getGlobalLogger()
    private static let HTTP_CLIENT = ClientBuilder()
        .tlsConfig(TlsClientConfig())
        .readTimeout(1 * Duration.second) //TODO: remove this later (default is 60 seconds)
        .build()
    private static let HTTPS_CLIENT = ClientBuilder()
        .tlsConfig(getTlsConfig())
        .readTimeout(1 * Duration.second) //TODO: remove this later (default is 60 seconds)
        .build()

    /**
     * Load a schema by AbsoluteIri, returning an InputStreamSource (function returning InputStream).
     */
    public override func loadSchema(iri: AbsoluteIri): ?InputStreamSource {
        let uri = AbsoluteIris.toUri(iri)
        LOGGER.debug("Trying to load schema from ${uri}")
        //TODO: remove this later..
        if (!uri.startsWith("http://localhost:1234")) {
            return None
        }
        match (iri.getScheme()) {
            case "http" => {
                => HTTP_CLIENT.get(uri).body
            }
            case "https" => {
                => HTTPS_CLIENT.get(uri).body
            }
            case _ => return None
        }
    }

    //TODO: https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/48
    private static func getTlsConfig(): TlsClientConfig {
        var config = TlsClientConfig()
        config.minVersion = TlsVersion.V1_2
        config.maxVersion = TlsVersion.V1_3
        config.alpnProtocolsList = ["http/1.1", "h2"]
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
        config
    }
}
