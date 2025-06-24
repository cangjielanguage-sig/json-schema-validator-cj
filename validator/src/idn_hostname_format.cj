package jsonschemavalidator

/**
 * Format for idn-hostname.
 */
public class IdnHostnameFormat <: Format {
    public func matches(_: ExecutionContext, value: ?String): Bool {
        if (let Some(v) <- value) {
            if (v.isEmpty()) {
                return true
            }
            return RFC5892.isValid(v)
        }
        return true
    }

    public func getName(): String {
        return "idn-hostname"
    }

    public func getMessageKey(): String {
        return "format.idn-hostname"
    }
}
