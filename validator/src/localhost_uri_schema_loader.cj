package jsonschemavalidator

import std.io.InputStream
import stdx.net.http.ClientBuilder
import stdx.net.http.Client
import stdx.log.Logger
import stdx.log.getGlobalLogger

/**
 * LocalhostUriSchemaLoader loads schemas from URIs using the scheme to dispatch to file.
 */
public class LocalhostUriSchemaLoader <: SchemaLoader {
    private static let LOGGER: Logger = getGlobalLogger()
    private static let HTTP_CLIENT = ClientBuilder().readTimeout(1 * Duration.second).build()

    /**
     * Load a schema by AbsoluteIri, returning an InputStreamSource (function returning InputStream).
     */
    public override func loadSchema(iri: AbsoluteIri): ?InputStreamSource {
        let uri = AbsoluteIris.toUri(iri)
        let localUri = uri
            .replace("https://json-schema.org/", "http://localhost:1234/")
            .replace("http://json-schema.org/", "http://localhost:1234/")
            .replace("http://example.com/", "http://localhost:1234/")
            .replace("classpath:/", "http://localhost:1234/")

        // LOGGER.debug("Trying to load schema from ${uri} -> ${localUri}")
        return {=> HTTP_CLIENT.get(localUri).body}
    }
}
