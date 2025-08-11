package jsonschemavalidator

import stdx.encoding.url.URL

/**
 * Format for uri-reference.
 */
public class UriReferenceFormat <: AbstractRFC3986Format {
    protected override func validate(url: URL): Bool {
        var result = url.toString().isAscii()
        if (result) {
            if (let Some(query) <- url.rawQuery) {
                if (query.contains('[') || query.contains(']')) {
                    return false
                }
            }
        }
        return result
    }

    public override func getName(): String {
        return "uri-reference"
    }

    public override func getMessageKey(): String {
        return "format.uri-reference"
    }
}
