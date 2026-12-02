package jsonschemavalidator

import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonKind
import stdxlocal.encoding.json.JsonObject
import stdxlocal.encoding.json.JsonArray
import std.core.IllegalArgumentException

/**
 * Strategy for applying default values during JSON Schema validation.
 * This class provides different strategies for how default values should be applied
 * to JSON documents during validation.
 */
public class ApplyDefaultsStrategy {

    /**
     * Empty strategy that doesn't apply any defaults.
     */
    public static let EMPTY_APPLY_DEFAULTS_STRATEGY: ApplyDefaultsStrategy = ApplyDefaultsStrategy(false, false, false)

    private let applyPropertyDefaults: Bool
    private let applyPropertyDefaultsIfNull: Bool
    private let applyArrayDefaults: Bool

    /**
     * Creates a new ApplyDefaultsStrategy with the specified settings.
     *
     * @param applyPropertyDefaults whether to apply property defaults
     * @param applyPropertyDefaultsIfNull whether to apply property defaults if null
     * @param applyArrayDefaults whether to apply array defaults
     * @throws IllegalArgumentException if applyPropertyDefaultsIfNull is true when applyPropertyDefaults is false
     */
    public init(applyPropertyDefaults: Bool, applyPropertyDefaultsIfNull: Bool, applyArrayDefaults: Bool) {
        if (!applyPropertyDefaults && applyPropertyDefaultsIfNull) {
            throw IllegalArgumentException(
                "applyPropertyDefaultsIfNull cannot be true when applyPropertyDefaults is false")
        }

        this.applyPropertyDefaults = applyPropertyDefaults
        this.applyPropertyDefaultsIfNull = applyPropertyDefaultsIfNull
        this.applyArrayDefaults = applyArrayDefaults
    }

    /**
     * Gets whether property defaults should be applied.
     *
     * @return true if property defaults should be applied, false otherwise
     */
    public func shouldApplyPropertyDefaults(): Bool {
        return applyPropertyDefaults
    }

    /**
     * Gets whether property defaults should be applied if the property is null.
     *
     * @return true if property defaults should be applied if null, false otherwise
     */
    public func shouldApplyPropertyDefaultsIfNull(): Bool {
        return applyPropertyDefaultsIfNull
    }

    /**
     * Gets whether array defaults should be applied.
     *
     * @return true if array defaults should be applied, false otherwise
     */
    public func shouldApplyArrayDefaults(): Bool {
        return applyArrayDefaults
    }
}
