package jsonschemavalidator

import stdx.encoding.url.URL

/**
 * Format for iri.
 */
public class IriFormat <: AbstractRFC3986Format {
    protected func validate(url: URL): Bool {
        let result = url.isAbsoluteURL()
        if (result) {
            if (IPv6Format.PATTERN.matches(getAuthority(url))) {
                return false
            }

            if (let Some(query) <- url.rawQuery) {
                if (query.contains('[') || query.contains(']')) {
                    return false
                }
            }
        }
        return result
    }

    public func getName(): String {
        return "iri"
    }

    public func getMessageKey(): String {
        return "format.iri"
    }

    private static func getAuthority(url: URL): String {
        let user = url.userInfo.toString()
        let host = url.host
        let at = if (!user.isEmpty()) {
            "@"
        } else {
            String.empty
        }
        return user + at + host
    }
}
