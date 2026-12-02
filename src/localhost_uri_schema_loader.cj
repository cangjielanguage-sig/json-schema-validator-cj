package jsonschemavalidator

import std.io.InputStream
import std.core.StringBuilder
import stdx.encoding.url.URL
import stdx.encoding.url.UrlSyntaxException
import stdx.net.http.ClientBuilder
import stdx.net.http.Client
import stdx.log.Logger
import stdx.log.getGlobalLogger

/**
 * LocalhostUriSchemaLoader loads schemas from URIs using the scheme to dispatch to file.
 */
public class LocalhostUriSchemaLoader <: SchemaLoader {
    private static let LOGGER: Logger = getGlobalLogger()
    private static let HTTP_CLIENT: ?Client = buildClient()

    /**
     * Builds the shared HTTP client, degrading to None instead of crashing.
     *
     * Same rationale as UriSchemaLoader.buildClient: ClientBuilder.build()
     * reads proxy environment variables eagerly and a malformed proxy value
     * (e.g. a malformed http_proxy/HTTP_PROXY) must not abort the file-global
     * static initialization of this compilation unit. Remote loading is
     * optional, so a failed client build only disables it.
     */
    private static func buildClient(): ?Client {
        try {
            return Some(ClientBuilder().readTimeout(1 * Duration.second).build())
        } catch (e: Exception) {
            LOGGER.warn("HTTP client initialization failed (${e.message}); localhost remote schema loading is disabled")
            return None
        }
    }

    /**
     * Load a schema by AbsoluteIri, returning an InputStreamSource (function returning InputStream).
     */
    public override func loadSchema(iri: AbsoluteIri): ?InputStreamSource {
        let uri = AbsoluteIris.toUri(iri)
        let localUri = uri //cjlint-ignore !G.VAR.02 // remapped target used by both the whitelist check and the fetch below
            // cjlint-ignore -start !G.OTH.03 test URIs remapped to localhost
            .replace("https://json-schema.org/", "http://localhost:1234/")
            .replace("http://json-schema.org/", "http://localhost:1234/")
            .replace("http://example.com/", "http://localhost:1234/")
            // cjlint-ignore -end !G.OTH.03
            .replace("classpath:/", "http://localhost:1234/")

        // Host whitelist: structurally parse the remapped URL and only fetch
        // when it targets http on localhost/loopback with no credentials. The
        // previous string startsWith check was spoofable (e.g. user-info or
        // lookalike hosts slipping past the prefix test), turning this loader
        // into an SSRF-style fetcher whenever it is registered. Unrecognized
        // IRIs are refused (warn + None), never fetched.
        let parsed: ?URL = try {
            Some(URL.parse(localUri))
        } catch (_: UrlSyntaxException) {
            None
        }
        let allowed = match (parsed) {
            case Some(target) =>
                // Host comparison is case-insensitive per RFC 3986 and a
                // single trailing dot (root label) denotes the same FQDN;
                // both are legitimate loopback spellings the previous prefix
                // check used to reject. Every loopback form may be fetched,
                // everything else is refused, never fetched.
                let host = asciiLower(target.hostName)
                let hostNoRootDot = if (host.endsWith(".")) {
                    host[0..host.size - 1]
                } else {
                    host
                }
                let loopback = hostNoRootDot == "localhost" || hostNoRootDot == "127.0.0.1" ||
                    hostNoRootDot == "::1" || hostNoRootDot == "[::1]"
                let noUserInfo = target.userInfo.username().isEmpty() && target.userInfo.password().isNone()
                let scheme = asciiLower(target.scheme)
                (scheme == "http" || scheme == "https") && loopback && noUserInfo
            case None => false
        }
        if (!allowed) {
            LOGGER.warn("LocalhostUriSchemaLoader refused non-localhost IRI: ${uri}")
            return None
        }

        // LOGGER.debug("Trying to load schema from ${uri} -> ${localUri}")
        if (HTTP_CLIENT.isNone()) {
            LOGGER.warn("Remote schema loading from ${uri} is unavailable: HTTP client initialization failed (check proxy environment)")
            return None
        }
        let real = HTTP_CLIENT.getOrThrow()
        return Some({=> real.get(localUri).body})
    }

    // ASCII-only lowercasing for scheme/host comparisons (RFC 3986 case
    // normalization); these URI components are ASCII or percent-encoded.
    private static func asciiLower(s: String): String {
        let sb = StringBuilder()
        for (r in s.runes()) {
            let u = UInt32(r)
            sb.append(Rune(if (u >= 65 && u <= 90) {
                u + 32
            } else {
                u
            }))
        }
        return sb.toString()
    }
}
