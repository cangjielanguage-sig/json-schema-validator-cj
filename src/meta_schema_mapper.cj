package jsonschemavalidator

/**
 * MetaSchemaMapper implements SchemaMapper for meta-schema URI mapping.
 * Maps standard JSON Schema meta-schema URIs to their canonical locations.
 */
public class MetaSchemaMapper <: SchemaMapper {
    public init() {
        // Default constructor
    }

    /**
     * Map a meta-schema URI to its canonical location.
     * Returns the mapped URI if it's a known meta-schema, or None if not recognized.
     */
    public override func map(uri: AbsoluteIri): ?AbsoluteIri {
        let uriString = uri.toString()

        // Map common meta-schema URIs to their canonical locations
        match (uriString) {
            // cjlint-ignore -start !G.OTH.03 official JSON Schema meta-schema URIs
            case "http://json-schema.org/draft-04/schema" => return AbsoluteIri.of(
                "https://json-schema.org/draft-04/schema")
            case "http://json-schema.org/draft-06/schema" => return AbsoluteIri.of(
                "https://json-schema.org/draft-06/schema")
            case "http://json-schema.org/draft-07/schema" => return AbsoluteIri.of(
                "https://json-schema.org/draft-07/schema")
            case "http://json-schema.org/draft/2019-09/schema" => return AbsoluteIri.of(
                "https://json-schema.org/draft/2019-09/schema")
            case "http://json-schema.org/draft/2020-12/schema" => return AbsoluteIri.of(
                "https://json-schema.org/draft/2020-12/schema")
            // cjlint-ignore -end !G.OTH.03
            case _ => return None
        }
    }
}
