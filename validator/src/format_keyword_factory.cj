package jsonschemavalidator

import std.collection.Map
import stdx.FCMPString

/**
 * Factory for creating a format keyword.
 */
public interface FormatKeywordFactory {
    /**
     * Creates a format keyword.
     *
     * @param formats the formats
     * @return the format keyword
     */
    func newInstance(formats: Map<FCMPString, Format>): FormatKeyword
}
