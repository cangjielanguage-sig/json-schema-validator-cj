package json_schema_validator

import std.collection.ArrayList
import std.collection.HashMap
import std.fs.Path
import json_schema_validator.exceptions.JsonSchemaException


public class SpecVersionDetector {
    
    static private let SUPPORTED_VERSIONS = HashMap<String, VersionFlag>()
    static private const SCHEMA_TAG: String = "$schema";

    static init() {
        SUPPORTED_VERSIONS.add("draft4", VersionFlag.V4)
        SUPPORTED_VERSIONS.add("draft6", VersionFlag.V6)
        SUPPORTED_VERSIONS.add("draft7", VersionFlag.V7)
        SUPPORTED_VERSIONS.add("draft2019-09", VersionFlag.V201909)
        SUPPORTED_VERSIONS.add("draft2020-12", VersionFlag.V202012)
    }

    /**
     * Detects schema version based on the schema tag: if the schema tag is not present, throws
     * {@link JsonSchemaException} with the corresponding message, otherwise - returns the detected spec version.
     *
     * @param jsonNode JSON Node to read from
     * @return Spec version if present, otherwise throws an exception
     */
    static public func detect(jsonNode: JsonNode): VersionFlag {
        detectOptionalVersion(jsonNode, true).getOrThrow{
            JsonSchemaException("'" + SCHEMA_TAG + "' tag is not present")
        }
    }

    /**
     * Detects schema version based on the schema tag: if the schema tag is not present, returns an empty {@link
     * Optional} value, otherwise - returns the detected spec version wrapped into {@link Optional}.
     *
     * @param jsonNode JSON Node to read from
     * @param throwIfUnsupported whether to throw an exception if the version is not supported
     * @return Spec version if present, otherwise empty
     * @throws JsonSchemaException
     */
    static public func detectOptionalVersion(jsonNode: JsonNode, throwIfUnsupported: Bool): Option<VersionFlag> {
        let schemaTagNode: Option<JsonNode> = jsonNode.get(SCHEMA_TAG)
        if (schemaTagNode.isNone()) {
            return Option<VersionFlag>.None
        } 

        let schemaTagValue: String = schemaTagNode.getOrThrow().asText()
        let schemaUri: String = JsonSchemaFactory.normalizeMetaSchemaUri(schemaTagValue)
        let schemaVersion = VersionFlag.fromId(schemaUri)

        if (schemaVersion.isSome()) {
            return schemaVersion
        } else {
            if (throwIfUnsupported) {
                throw JsonSchemaException("'" + schemaTagValue + "' is unrecognizable schema")
            } else {
                return Option<VersionFlag>.None
            }
        }
    }

    // For 2019-09 and later published drafts, implementations that are able to
    // detect the draft of each schema via $schema SHOULD be configured to do so
    public static func detectVersion(jsonNode: JsonNode, specification: Path, defaultVersion: VersionFlag, throwIfUnsupported: Bool): VersionFlag {
        let versionFlags = ArrayList<Option<VersionFlag>>([detectOptionalVersion(jsonNode, throwIfUnsupported), detectVersionFromPath(specification)])
        let nonEmptyVersionFlags = versionFlags.iterator().filter({ optionVersionFlag: Option<VersionFlag> => optionVersionFlag.isSome() })
        return nonEmptyVersionFlags.first().getOrDefault({ => Option<VersionFlag>.Some(defaultVersion) }).getOrThrow()
    }
    
    static public func detectOptionalVersion(schemaUri: String): Option<VersionFlag> {
        return VersionFlag.fromId(schemaUri)
    }
    
    // For draft-07 and earlier, draft-next, and implementations unable to
    // detect via $schema, implementations MUST be configured to expect the
    // draft matching the test directory name
    static public func detectVersionFromPath(path: Path): Option<VersionFlag> {
        
        func findSchemaVersionByPathElement(pathElement: Path): Option<VersionFlag> {
            if (pathElement.isEmpty() || pathElement.fileName.isEmpty()) {
                return Option<VersionFlag>.None
            }

            //println("base path = ${path.parent}, filename = ${path.fileName}")

            let versionFlag: Option<VersionFlag> = SUPPORTED_VERSIONS.get(path.fileName)
            if (versionFlag.isSome()) {
                return versionFlag
            } else {
                return findSchemaVersionByPathElement(pathElement.parent)
            }
        }
    
        return findSchemaVersionByPathElement(path)
    }

}