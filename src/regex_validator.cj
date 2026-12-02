package jsonschemavalidator

import std.regex.Regex
import std.regex.RegexFlag
import std.regex.MatchData

public class RegexValidator <: ToString {
    let regexs: Array<Regex>
    private var toStringValueCache: ?String = Option.None

    public init(patterns: Array<String>) {
        this.regexs = Array<Regex>(patterns.size, {i => Regex(patterns[i])})
    }

    public init(pattern: String) {
        this([pattern], caseSensitive: true)
    }

    public init(patterns: Array<String>, caseSensitive!: Bool = true) {
        regexs = Array<Regex>(patterns.size, {
            i => Regex(patterns[i], if (caseSensitive) {
                []
            } else {
                [RegexFlag.IgnoreCase]
            })
        })
    }

    public func isValid(value: Option<String>): Bool {
        match (value) {
            case Option<String>.Some(v: String) where !regexs.isEmpty() => for (i in 0..regexs.size) {
                let r = regexs[i]
                if (r.matches(v)) {
                    return true
                }
            }
            case _ => return false
        }

        return false
    }

    /**
     * Cangjie complains about method name "match", so it has a new name "match [as] Cangjie"
     */
    public func matchCj(value: Option<String>): Option<Array<String>> {
        match (value) {
            case Option<String>.Some(v: String) where !regexs.isEmpty() => for (i in 0..regexs.size) {
                let r = regexs[i]
                for (md in r.lazyFindAll(v, group: true)) {
                    if (md.groupCount() > 0) {
                        return Array<String>(md.groupCount(), {i => md.matchString(i + 1)})
                    }
                }
            }
            case _ => Option<Array<String>>.None
        }

        return Option<Array<String>>.None
    }

    public func validate(value: Option<String>): Option<String> {
        match (value) {
            case Option<String>.Some(v: String) where !regexs.isEmpty() => for (i in 0..regexs.size) {
                let r = regexs[i]
                for (md in r.lazyFindAll(v)) {
                    if (md.groupCount() > 0) {
                        return md.matchString()
                    }
                }
            }
            case _ => return Option<String>.None
        }

        return Option<String>.None
    }

    public func toString(): String {
        if (let Some(cached) <- toStringValueCache) {
            return cached
        }
        var str: String = regexs
            .iterator()
            .fold<String>("RegexValidator{patterns=", {str, regex => str + regex.string() + ","})
        str.trimEnd({ch => ch == r','})
        let result = str + "}"
        toStringValueCache = result
        return result
    }
}
