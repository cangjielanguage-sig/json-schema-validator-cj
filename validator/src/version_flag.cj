package jsonschemavalidator

import std.deriving.Derive
import std.core.Hashable
import std.core.Comparable
import std.core.ToString

/**
 * @brief Enumeration of JSON Schema versions.
 * 
 * This enum represents the different versions of JSON Schema specification
 * that are supported by the validator. Each version corresponds to a specific
 * draft of the JSON Schema specification.
 * 
 * @see JsonSchemaFactory
 * @see SchemaId
 */
@Derive[Hashable, Comparable, ToString]
public enum VersionFlag {
    | V4
    | V6
    | V7
    | V201909
    | V202012

    /**
     * @brief Gets the schema ID string for this version.
     * 
     * @return the schema ID corresponding to this version
     */
    public func getId(): String {
        return match (this) {
            case V4 => SchemaId.V4
            case V6 => SchemaId.V6
            case V7 => SchemaId.V7
            case V201909 => SchemaId.V201909
            case V202012 => SchemaId.V202012
        }
    }

    /**
     * @brief Gets the numeric flag value for this version.
     * 
     * Returns a bit flag value that can be used for version comparisons
     * and bitwise operations. Each version has a unique bit position.
     * 
     * @return the bit flag value for this version
     */
    public func getVersionFlagValue(): Int64 {
        return match (this) {
            case V4 => 1 << 0
            case V6 => 1 << 1
            case V7 => 1 << 2
            case V201909 => 1 << 3
            case V202012 => 1 << 4
        }
    }

    /**
     * @brief Creates a VersionFlag from a schema ID string.
     * 
     * @param id the schema ID string to convert
     * @return the corresponding VersionFlag, or None if the ID is not recognized
     */
    public static func fromId(id: String): Option<VersionFlag> {
        return match {
            case id == SchemaId.V4 => Option<VersionFlag>.Some(VersionFlag.V4)
            case id == SchemaId.V6 => Option<VersionFlag>.Some(VersionFlag.V6)
            case id == SchemaId.V7 => Option<VersionFlag>.Some(VersionFlag.V7)
            case id == SchemaId.V201909 => Option<VersionFlag>.Some(VersionFlag.V201909)
            case id == SchemaId.V202012 => Option<VersionFlag>.Some(VersionFlag.V202012)
            case _ => Option.None
        }
    }
}
