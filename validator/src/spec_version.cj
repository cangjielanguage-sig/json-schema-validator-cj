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
    public static const V4: VersionFlag = VersionFlag.V4
    public static const V6: VersionFlag = VersionFlag.V6
    public static const V7: VersionFlag = VersionFlag.V7
    public static const V201909: VersionFlag = VersionFlag.V201909
    public static const V202012: VersionFlag = VersionFlag.V202012
}
