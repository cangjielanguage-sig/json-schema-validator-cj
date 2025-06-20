package jsonschemavalidator

import stdx.encoding.url.URL

/**
 * Format for uri.
 */
public class UriFormat <: AbstractRFC3986Format {
    protected override func validate(url: URL): Bool {
        var result = url.isAbsoluteURL()
        if (result) {
            result = url.toString().isAscii()
            if (result) {
                if (let Some(query) <- url.rawQuery) {
                    if (query.contains('[') || query.contains(']')) {
                        result = false
                    }
                }
            }
        }
        return result
    }

    public override func getName(): String {
        "uri"
    }

    public override func getMessageKey(): String {
        "format.uri"
    }
}
