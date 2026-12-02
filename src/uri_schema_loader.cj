package jsonschemavalidator

import std.io.InputStream
import stdx.net.http.ClientBuilder
import stdx.net.http.Client
import stdx.net.tls.TlsClientConfig
import stdx.log.Logger
import stdx.log.getGlobalLogger

// Remote schema loading must never block a validation run indefinitely: a
// hanging remote host used to stall the caller forever because no timeouts
// were configured on the shared clients.
const REMOTE_LOAD_READ_TIMEOUT_SECONDS: Int64 = 5

// cjlint-ignore -start !G.OTH.03 issue tracker link
/**
 * UriSchemaLoader loads schemas from URIs using the scheme to dispatch to file, classpath, or HTTP(S) loaders.
 *
 * This implementation is suffering from the critical issue
 * Cangjie: HTTP Client throws TlsException - sslv3 alert handshake failure
 *   - https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/48
 * The implementation should be refactored as soon as the issue be fixed.
 */
// cjlint-ignore -end !G.OTH.03
public class UriSchemaLoader <: SchemaLoader {
    private static let LOGGER: Logger = getGlobalLogger()
    private static let HTTP_CLIENT: ?Client = buildClient()
    private static let HTTPS_CLIENT: ?Client = buildClient()

    /**
     * Builds the shared HTTP(S) client, degrading to None instead of crashing.
     *
     * ClientBuilder.build() reads http_proxy/HTTP_PROXY environment variables
     * and parses them eagerly; a malformed proxy value throws
     * UrlSyntaxException ("Missing the authority component.", "Invalid URL
     * escape.") or IllegalArgumentException ("Proxy must have http scheme.")
     * during class static initialization, which would abort every
     * JsonSchemaFactory user at startup even when no remote loading is ever
     * attempted (the bundled meta-schemas are fully localized). Remote
     * loading is optional, so a failed client build only disables it.
     */
    private static func buildClient(): ?Client {
        try {
            return Some(ClientBuilder()
                .readTimeout(REMOTE_LOAD_READ_TIMEOUT_SECONDS * Duration.second)
                .writeTimeout(REMOTE_LOAD_READ_TIMEOUT_SECONDS * Duration.second)
                .tlsConfig(getTlsConfig())
                .build())
        } catch (e: Exception) {
            LOGGER.warn("HTTP(S) client initialization failed (${e.message}); remote schema loading is disabled")
            return None
        }
    }

    /**
     * Load a schema by AbsoluteIri, returning an InputStreamSource (function returning InputStream).
     */
    public override func loadSchema(iri: AbsoluteIri): ?InputStreamSource {
        let uri = AbsoluteIris.toUri(iri)
        // LOGGER.debug("Trying to load schema from ${uri}")
        let schema = iri.getScheme()
        match (schema) {
            case "http" => loadByClient(HTTP_CLIENT, uri)
            case "https" => loadByClient(HTTPS_CLIENT, uri)
            case _ => None
        }
    }

    private static func loadByClient(client: ?Client, uri: String): ?InputStreamSource {
        if (client.isNone()) {
            LOGGER.warn("Remote schema loading from ${uri} is unavailable: HTTP(S) client initialization failed (check proxy environment)")
            return None
        }
        let real = client.getOrThrow()
        return Some({ => real.get(uri).body })
    }

    private static func getTlsConfig(): TlsClientConfig {
        // The STDX TlsClientConfig no longer exposes minVersion/
        // maxVersion/alpnProtocolsList/cipherSuitesV1_2/cipherSuitesV1_3 — TLS
        // version and cipher selection moved into the TlsContext layer.
        // HTTPS remote loading is currently broken anyway (issue #48), so the
        // default config (same as HTTP_CLIENT) is used.
        return TlsClientConfig()
    }
}
