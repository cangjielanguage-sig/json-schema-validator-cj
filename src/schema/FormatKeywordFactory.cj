package jsonschemavalidator.schema

import std.collection.Map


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
    func newInstance(formats: Map<String, Format>): FormatKeyword
}