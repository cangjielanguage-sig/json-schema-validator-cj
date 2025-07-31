package jsonschemavalidator

import std.regex.Regex
import stdx.encoding.url.URL
import stdx.encoding.url.UrlSyntaxException

public abstract class AbstractRFC3986Format <: Format {
    private static let VALID: Regex = Regex(#"([A-Za-z0-9+-\.]*:)?\/\/|[A-Za-z0-9+-\.]+:"#)

    // cjlint-ignore -start !G.FUN.02
    public func matches(executionContext: ExecutionContext, value: ?String): Bool {
        // cjlint-ignore -end !G.FUN.02

        // cjlint-ignore -start !G.VAR.02
        if (let Some(v) <- value) {
            // cjlint-ignore -end !G.VAR.02
            try {
                let url = URL.parse(v)
                return validate(url)
            } catch (e: UrlSyntaxException) {
                return handleException(v, e)
            }
        }
        return false
    }

    /**
     * Determines if the url matches the format.
     */
    protected func validate(url: URL): Bool

    /**
     * Determines if the url matches the format.
     */
    // cjlint-ignore -start !G.FUN.02
    protected func handleException(input: String, e: UrlSyntaxException): Bool {
        VALID.matcher(input).fullMatch().isSome()
    }
    // cjlint-ignore -end !G.FUN.02
}
