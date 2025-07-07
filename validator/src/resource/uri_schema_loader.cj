package jsonschemavalidator.resource

import std.io.InputStream
import jsonschemavalidator.AbsoluteIri
import jsonschemavalidator.AbsoluteIris
import stdx.net.http.ClientBuilder
import stdx.net.http.Client
import stdx.net.tls.TlsClientConfig
import stdx.net.tls.CertificateVerifyMode

/**
 * UriSchemaLoader loads schemas from URIs using the scheme to dispatch to file, classpath, or HTTP(S) loaders.
 */
public class UriSchemaLoader <: SchemaLoader {
    private let client: Client

    private static let DEFAULT_TLS_CONFIG = TlsClientConfig()
    private static let DEFAULT_CLIENT = ClientBuilder().tlsConfig(DEFAULT_TLS_CONFIG).build()

    public init() {
        this.client = DEFAULT_CLIENT
    }

    public init(client: Client) {
        this.client = client
    }

    /**
     * Load a schema by AbsoluteIri, returning an InputStreamSource (function returning InputStream).
     */
    public override func loadSchema(iri: AbsoluteIri): ?InputStreamSource {
        let uri = AbsoluteIris.toUri(iri)
        return {
            =>
            let resp = this.client.get(uri)
            return resp.body
        }
    }
}
