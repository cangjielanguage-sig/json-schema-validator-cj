package jsonschemavalidator

import stdx.encoding.url.URL

/**
 * Format for iri-reference.
 */
public class IriReferenceFormat <: AbstractRFC3986Format {
    protected func validate(url: URL): Bool {
        if (IPv6Format.PATTERN.matches(getAuthority(url))) {
            return false
        }

        if (let Some(query) <- url.rawQuery) {
            return !query.contains('[') && !query.contains(']')
        }
        return true
    }

    public func getName(): String {
        return "iri-reference"
    }

    public func getMessageKey(): String {
        return "format.iri-reference"
    }

    private static func getAuthority(url: URL): String {
        let user = url.userInfo.toString()
        let host = url.hostName
        let port = url.port
        let at = if (!user.isEmpty()) {
            "@"
        } else {
            String.empty
        }
        let colonPort = if (!port.isEmpty()) {
            ":" + port
        } else {
            String.empty
        }
        return user + at + host + colonPort
    }
}
