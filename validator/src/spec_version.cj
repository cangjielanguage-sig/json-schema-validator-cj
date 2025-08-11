package jsonschemavalidator

/**
 * @brief Utility class providing static constants for JSON Schema versions.
 * 
 * This class provides convenient access to predefined VersionFlag constants
 * for all supported JSON Schema specification versions. It serves as a
 * convenient alternative to using VersionFlag enum values directly.
 * 
 * @see VersionFlag
 * @see JsonSchemaFactory
 */
class SpecVersion {
    static public let V4: VersionFlag = VersionFlag.V4
    static public let V6: VersionFlag = VersionFlag.V6
    static public let V7: VersionFlag = VersionFlag.V7
    static public let V201909: VersionFlag = VersionFlag.V201909
    static public let V202012: VersionFlag = VersionFlag.V202012
}
