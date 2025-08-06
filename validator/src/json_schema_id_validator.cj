package jsonschemavalidator

import stdx.encoding.url.URL
import stdx.encoding.url.UrlSyntaxException

/**
 * Interface for validating JSON Schema IDs.
 * This interface provides methods for validating and handling schema identifiers
 * in JSON Schema documents.
 */
public interface JsonSchemaIdValidator {
    /**
     * Validates if the $id value is valid.
     *
     * @param id the $id or id
     * @param rootSchema true if this is a root schema
     * @param schemaLocation the schema location
     * @param resolvedSchemaLocation the schema location after resolving with the id
     * @param validationContext the validation context for instance to get the meta schema
     * @return true if valid
     */
    func validate(id: String, rootSchema: Bool, schemaLocation: SchemaLocation, resolvedSchemaLocation: SchemaLocation,
        validationContext: ValidationContext): Bool
}

/**
 * Implementation of JsonSchemaIdValidator.
 *
 * Note that this does not strictly follow the specification.
 *
 * This allows an $id that isn't an absolute-IRI on the root schema, but it must
 * resolve to an absolute-IRI given a base-IRI.
 *
 * This also allows non-empty fragments.
 */
public class DefaultJsonSchemaIdValidator <: JsonSchemaIdValidator {

    /**
     * Default instance of the validator.
     */
    public static let DEFAULT: JsonSchemaIdValidator = DefaultJsonSchemaIdValidator()

    public init() {
    }

    // cjlint-ignore -start !G.FUN.02
    public func validate(
        id: String,
        rootSchema: Bool,
        schemaLocation: SchemaLocation,
        resolvedSchemaLocation: SchemaLocation,
        validationContext: ValidationContext
    ): Bool {
        if (hasNoContext(schemaLocation)) {
            // The following are non-standard
            if (isFragment(id) || startsWithSlash(id)) {
                return true
            }
        }
        return isAbsoluteIri(resolvedSchemaLocation.getAbsoluteIri().toString())
    }
    // cjlint-ignore -end !G.FUN.02

    protected func startsWithSlash(id: String): Bool {
        id.startsWith("/")
    }

    protected func isFragment(id: String): Bool {
        id.startsWith("#")
    }

    protected func hasNoContext(schemaLocation: SchemaLocation): Bool {
        schemaLocation.toString().startsWith("#")
    }

    protected func isAbsoluteIri(iri: String): Bool {
        if (!iri.contains(":")) {
            return false // quick check
        }
        try {
            URL.parse(iri)
            return true
        } catch (e: UrlSyntaxException) {
            return false
        }
    }
}
