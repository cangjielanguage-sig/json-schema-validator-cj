package jsonschemavalidator.resource

import jsonschemavalidator.AbsoluteIri

/**
 * PrefixSchemaMapper implements SchemaMapper by matching URIs that start with a specific prefix.
 * If a URI starts with the configured prefix, it maps to the target URI.
 */
public class PrefixSchemaMapper <: SchemaMapper {
    private let prefix: String
    private let targetUri: String

    public init(prefix: String, targetUri: String) {
        this.prefix = prefix
        this.targetUri = targetUri
    }

    /**
     * Map a URI if it starts with the configured prefix.
     */
    public override func map(uri: AbsoluteIri): ?AbsoluteIri {
        let uriString = uri.toString()
        if (uriString.startsWith(this.prefix)) {
            return AbsoluteIri.of(this.targetUri + String(uriString.toRuneArray().slice(this.prefix.size, uriString.size - this.prefix.size - 1)))
        }
        return None
    }
} 