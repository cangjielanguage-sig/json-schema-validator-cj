package jsonschemavalidator

import std.collection.Set
import std.collection.HashSet
import std.deriving.Derive
import std.core.Hashable
import std.core.Comparable

/**
 * Predefined sets of JSON Schema version flags for common version combinations.
 * These constants provide convenient access to frequently used version flag sets
 * without having to manually construct them each time.
 */
public let FLAGS_EMPTY_VERSIONS: HashSet<VersionFlag> = HashSet<VersionFlag>()

/**
 * Set containing all supported JSON Schema versions: V4, V6, V7, V201909, V202012.
 * Used when validation should support all available JSON Schema versions.
 */
public let FLAGS_ALL_VERSIONS: HashSet<VersionFlag> = HashSet<VersionFlag>([VersionFlag.V4, VersionFlag.V6, VersionFlag.V7, VersionFlag.V201909, VersionFlag.V202012])

/**
 * Set containing JSON Schema versions V6 and newer: V6, V7, V201909, V202012.
 * Excludes the older V4 version, suitable for modern JSON Schema validation.
 */
public let FLAGS_MIN_V6: HashSet<VersionFlag> = HashSet<VersionFlag>([VersionFlag.V6, VersionFlag.V7, VersionFlag.V201909, VersionFlag.V202012])

/**
 * Set containing JSON Schema versions between V6 and V7: V6, V7.
 * Covers the transition period between JSON Schema draft versions.
 */
public let FLAGS_MIN_V6_MAX_V7: HashSet<VersionFlag> = HashSet<VersionFlag>([VersionFlag.V6, VersionFlag.V7])

/**
 * Set containing JSON Schema versions V7 and newer: V7, V201909, V202012.
 * Excludes older versions, suitable for current JSON Schema standards.
 */
public let FLAGS_MIN_V7: HashSet<VersionFlag> = HashSet<VersionFlag>([VersionFlag.V7, VersionFlag.V201909, VersionFlag.V202012])

/**
 * Set containing JSON Schema versions up to V7: V4, V6, V7.
 * Excludes newer versions, suitable for legacy JSON Schema validation.
 */
public let FLAGS_MAX_V7: HashSet<VersionFlag> = HashSet<VersionFlag>([VersionFlag.V4, VersionFlag.V6, VersionFlag.V7])

/**
 * Set containing JSON Schema versions up to V201909: V4, V6, V7, V201909.
 * Covers all versions up to the 2019-09 draft, excluding V202012.
 */
public let FLAGS_MAX_V201909: HashSet<VersionFlag> = HashSet<VersionFlag>([VersionFlag.V4, VersionFlag.V6, VersionFlag.V7, VersionFlag.V201909])

/**
 * Set containing JSON Schema versions V201909 and newer: V201909, V202012.
 * Covers the most recent JSON Schema draft versions.
 */
public let FLAGS_MIN_V201909: HashSet<VersionFlag> = HashSet<VersionFlag>([VersionFlag.V201909, VersionFlag.V202012])

/**
 * Set containing only the latest JSON Schema version: V202012.
 * Used when validation should only support the most recent standard.
 */
public let FLAGS_MIN_V202012: HashSet<VersionFlag> = HashSet<VersionFlag>([VersionFlag.V202012])

/**
 * Set containing only JSON Schema version V201909.
 * Used when validation should be restricted to the 2019-09 draft.
 */
public let FLAGS_V201909: HashSet<VersionFlag> = HashSet<VersionFlag>([VersionFlag.V201909])

/**
 * Set containing only JSON Schema version V7.
 * Used when validation should be restricted to draft-07.
 */
public let FLAGS_V7: HashSet<VersionFlag> = HashSet<VersionFlag>([VersionFlag.V7])

/**
 * Enumeration representing different JSON Schema version code patterns.
 * 
 * This enum provides predefined version code patterns that map to specific sets
 * of JSON Schema version flags. It simplifies the process of selecting appropriate
 * version combinations for JSON Schema validation based on common use cases.
 * 
 * Each enum value corresponds to a specific set of version flags that represent
 * different version ranges or specific versions of the JSON Schema specification.
 * 
 * <h3>Usage Examples:</h3>
 * <pre>
 * // Get all supported versions
 * let allVersions = VersionCode.AllVersions.getVersions()
 * 
 * // Get only modern versions (V6 and newer)
 * let modernVersions = VersionCode.MinV6.getVersions()
 * 
 * // Get only the latest version
 * let latestVersion = VersionCode.MinV202012.getVersions()
 * </pre>
 * 
 * <h3>Version Mapping:</h3>
 * <ul>
 *   <li><strong>V4:</strong> JSON Schema Draft 04</li>
 *   <li><strong>V6:</strong> JSON Schema Draft 06</li>
 *   <li><strong>V7:</strong> JSON Schema Draft 07</li>
 *   <li><strong>V201909:</strong> JSON Schema Draft 2019-09</li>
 *   <li><strong>V202012:</strong> JSON Schema Draft 2020-12</li>
 * </ul>
 */
@Derive[Hashable, Comparable]
public enum VersionCode {
    /**
     * Represents no JSON Schema versions.
     * Returns an empty set of version flags.
     * 
     * <p>Use this when no version validation is required or when
     * version-specific behavior should be disabled.</p>
     * 
     * @return empty set of version flags
     */
    | None
    
    /**
     * Represents all supported JSON Schema versions.
     * Includes V4, V6, V7, V201909, and V202012.
     * 
     * <p>Use this when maximum compatibility is required and all
     * JSON Schema versions should be supported.</p>
     * 
     * @return set containing all version flags
     */
    | AllVersions
    
    /**
     * Represents JSON Schema versions V6 and newer.
     * Includes V6, V7, V201909, and V202012.
     * 
     * <p>Use this for modern JSON Schema validation that excludes
     * the older V4 draft but supports all newer versions.</p>
     * 
     * @return set containing V6, V7, V201909, V202012
     */
    | MinV6
    
    /**
     * Represents JSON Schema versions between V6 and V7.
     * Includes only V6 and V7.
     * 
     * <p>Use this when targeting the transition period between
     * JSON Schema draft versions 6 and 7.</p>
     * 
     * @return set containing V6, V7
     */
    | MinV6MaxV7
    
    /**
     * Represents JSON Schema versions V7 and newer.
     * Includes V7, V201909, and V202012.
     * 
     * <p>Use this for current JSON Schema standards that exclude
     * older drafts but support modern versions.</p>
     * 
     * @return set containing V7, V201909, V202012
     */
    | MinV7
    
    /**
     * Represents JSON Schema versions up to V7.
     * Includes V4, V6, and V7.
     * 
     * <p>Use this for legacy JSON Schema validation that supports
     * older drafts but excludes newer versions.</p>
     * 
     * @return set containing V4, V6, V7
     */
    | MaxV7
    
    /**
     * Represents JSON Schema versions up to V201909.
     * Includes V4, V6, V7, and V201909.
     * 
     * <p>Use this when supporting all versions up to the 2019-09
     * draft but excluding the latest V202012 version.</p>
     * 
     * @return set containing V4, V6, V7, V201909
     */
    | MaxV201909
    
    /**
     * Represents JSON Schema versions V201909 and newer.
     * Includes V201909 and V202012.
     * 
     * <p>Use this for recent JSON Schema standards that support
     * the most current draft versions.</p>
     * 
     * @return set containing V201909, V202012
     */
    | MinV201909
    
    /**
     * Represents only the latest JSON Schema version.
     * Includes only V202012.
     * 
     * <p>Use this when validation should be restricted to the
     * most recent JSON Schema standard only.</p>
     * 
     * @return set containing only V202012
     */
    | MinV202012
    
    /**
     * Represents only JSON Schema version V201909.
     * Includes only V201909.
     * 
     * <p>Use this when validation should be restricted to the
     * 2019-09 draft specifically.</p>
     * 
     * @return set containing only V201909
     */
    | V201909
    
    /**
     * Represents only JSON Schema version V7.
     * Includes only V7.
     * 
     * <p>Use this when validation should be restricted to the
     * draft-07 version specifically.</p>
     * 
     * @return set containing only V7
     */
    | V7
    
    /**
     * Returns the set of version flags associated with this version code.
     * 
     * <p>This method maps each enum value to its corresponding set of
     * VersionFlag values, providing a convenient way to retrieve the
     * version flags for validation purposes.</p>
     * 
     * @return a Set containing the VersionFlag values for this version code
     */
    public func getVersions(): Set<VersionFlag> {
        match (this) {
            case VersionCode.None => FLAGS_EMPTY_VERSIONS
            case VersionCode.AllVersions => FLAGS_ALL_VERSIONS
            case VersionCode.MinV6 => FLAGS_MIN_V6
            case VersionCode.MinV6MaxV7 => FLAGS_MIN_V6_MAX_V7
            case VersionCode.MinV7 => FLAGS_MIN_V7
            case VersionCode.MaxV7 => FLAGS_MAX_V7
            case VersionCode.MaxV201909 => FLAGS_MAX_V201909
            case VersionCode.MinV201909 => FLAGS_MIN_V201909
            case VersionCode.MinV202012 => FLAGS_MIN_V202012
            case VersionCode.V201909 => FLAGS_V201909
            case VersionCode.V7 => FLAGS_V7
        }
    }
}
    