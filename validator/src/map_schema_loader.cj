package jsonschemavalidator

import std.collection.Map
import std.collection.HashMap
import std.io.InputStream
import std.io.ByteBuffer

/**
 * MapSchemaLoader implements SchemaLoader using a map to store schema data by IRI.
 * Supports both static maps and dynamic functions for schema retrieval.
 */
public class MapSchemaLoader <: SchemaLoader {
    private let schemaFunction: (String) -> ?String

    /**
     * Constructor with a static map of IRI to schema data.
     */
    public init(schemas: Map<String, String>) {
        this.schemaFunction = {iri => schemas.get(iri)}
    }

    /**
     * Constructor with a function that returns schema data given IRI.
     */
    public init(schemaFunction: (String) -> ?String) {
        this.schemaFunction = schemaFunction
    }

    /**
     * Constructor with two mapping functions.
     * First maps IRI to an object, then maps object to schema data.
     */
    public init(mapIriToObject: (String) -> ?Any, mapObjectToData: (Any) -> String) {
        this.schemaFunction = {
            iri: String => if (let Some(obj) <- mapIriToObject(iri)) {
                mapObjectToData(obj)
            } else {
                Option<String>.None
            }
        }
    }

    /**
     * Load a schema by AbsoluteIri, returning an InputStreamSource.
     */
    public override func loadSchema(iri: AbsoluteIri): ?InputStreamSource {
        let iriString = iri.toString()
        let content = this.schemaFunction(iriString)
        // cjlint-ignore -start !G.VAR.02
        if (let Some(data) <- content) {
            // cjlint-ignore -end !G.VAR.02
            return {
                => ByteBuffer(data.toArray())
            }
        }
        return None
    }
}
