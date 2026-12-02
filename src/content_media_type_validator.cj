package jsonschemavalidator

import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonObject
import std.collection.Set
import std.collection.HashSet
import stdx.encoding.base64.fromBase64String
import std.regex.Regex
import std.unicode.UnicodeStringExtension
import stdxlocal.StringCacheManager

public class ContentMediaTypeValidator <: BaseJsonValidator {
    private static let TOKEN_AT_START = Regex("^[0-9A-Za-z!#$%&'*+.^_`|~-]+")

    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => ContentMediaTypeValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.CONTENT_MEDIA_TYPE),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }

    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.CONTENT_MEDIA_TYPE,
        NEW_INSTANCE
    )

    private let contentMediaType: String

    /**
     * Constructor.
     *
     * @param schemaLocation    the schema location
     * @param evaluationPath    the evaluation path
     * @param schemaNode        the schema node
     * @param parentSchema      the parent schema
     * @param validationContext the validation context
     */
    public init(
        errorMessageType: ErrorMessageType,
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: ?JsonSchema,
        validationContext: ValidationContext
    ) {
        super(schemaLocation, evaluationPath, schemaNode, parentSchema, errorMessageType, VALIDATOR_KEYWORD,
            validationContext)
        contentMediaType = schemaNode.tryAsString() ?? String.empty
    }

    private func matches(value: String): Bool {
        if (contentMediaType == "application/json") {
            // Validate content
            let encodingOpt = if (let Some(parentSchemaNode) <- parentSchema?.getSchemaNode()) {
                parentSchemaNode.tryStringField(CONTENT_ENCODING_WRAPPER)
            } else {
                Option<String>.None
            }

            var dataOpt: Option<String> = Option<String>.Some(value)
            match (encodingOpt) {
                case Option<String>.Some(enc: String) where enc == "base64" => match (fromBase64String(value)) {
                    case Option<Array<UInt8>>.None => return false
                    case Option<Array<UInt8>>.Some(decoded: Array<UInt8>) => try {
                        dataOpt = String.fromUtf8(decoded)
                    } catch (_: Exception) {
                        dataOpt = Option<String>.None
                    }
                }
                case _ => ()
            }

            // Strict: require base64 -> valid UTF-8 -> valid JSON
            match (dataOpt) {
                case Option<String>.Some(d: String) => try {
                    JsonValue.fromStr(d)
                } catch (_: Exception) {
                    return false
                }
                case Option<String>.None => return false
            }
            return true
        } else {
            // The media-type scanners below walk the schema author supplied
            // value by byte index; a value containing multi-byte characters
            // makes those slices throw on invalid UTF-8 boundaries. Non-ASCII
            // bytes are never legal in a media type (RFC 2045 token), so a
            // non-ASCII media type deterministically fails to match here
            // instead of relying on the slicing exception (SEC-L1: schema
            // defects must not escape validate(), and a validator bug must
            // not silently mark an instance invalid through a catch-all).
            if (!contentMediaType.isAscii()) {
                return false
            }
            try {
                if (!validateMediaTypeHeader(contentMediaType)) {
                    return false
                }
                // find first ';' if any, then validate parameters deterministically
                var idx: Int64 = 0
                while (idx < contentMediaType.size && contentMediaType[idx..idx + 1] != ";") {
                    idx += 1
                }
                if (idx >= contentMediaType.size) {
                    return true
                }
                let params = contentMediaType[idx + 1..]
                return validateParams(params)
            } catch (_: Exception) {
                return false
            }
        }
    }

    // Matches a token at the given offset and returns the absolute index after it, or -1
    private static func readToken(input: String, offset: Int64): Int64 {
        let len = matchAtStart(TOKEN_AT_START, input, offset)
        if (len > 0) {
            offset + len
        } else {
            -1
        }
    }

    // Validates allowed top-level types per RFC with vendor extension (x-...)
    private static func isValidTopLevelType(t: String): Bool {
        // Restrict to IANA-registered top-level types
        t == "application" || t == "audio" || t == "font" || t == "image" || t == "message" || t == "model" || t ==
            "multipart" || t == "text" || t == "video"
    }

    /**
     * Validates media type header in the form: type "/" subtype [; params]
     * Examples of valid values:
     * - application/json
     * - application/json; charset=utf-8
     * - application/json; charset="utf-8"
     * - text/plain; charset=utf-8; format=flowed
     * - application/example; title="hello\\"world"
     */
    private static func validateMediaTypeHeader(header: String): Bool {
        var i: Int64 = 0
        let typeEnd = readToken(header, i)
        if (i >= typeEnd) {
            return false
        }
        let topLevelType = header[i..typeEnd]
        if (!isValidTopLevelType(topLevelType)) {
            return false
        }
        i = typeEnd
        if (i >= header.size || header[i..i + 1] != "/") {
            return false
        }
        i += 1
        let subEnd = readToken(header, i)
        if (i >= subEnd) {
            return false
        }
        i = subEnd
        // allow optional linear whitespace before ';' or end
        while (i < header.size) {
            let ch = header[i..i + 1]
            if (ch == " " || ch == "\t") {
                i += 1
            } else {
                break
            }
        }
        if (i >= header.size) {
            return true
        }
        // optional parameters begin with ';'
        if (header[i..i + 1] == ";") {
            return true
        }
        false
    }

    // Skips spaces and tabs from the offset
    private static func skipSpaces(input: String, offset: Int64): Int64 {
        var i = offset
        while (i < input.size) {
            let ch = input[i..i + 1]
            if (ch == " " || ch == "\t") {
                i += 1
            } else {
                break
            }
        }
        i
    }

    // If regex matches at start of substring, returns matched length; otherwise -1
    private static func matchAtStart(regex: Regex, input: String, offset: Int64): Int64 {
        let sub = input[offset..]
        if (let Some(md) <- regex.find(sub)) {
            let pos = md.matchPosition()
            if (pos.start == 0) {
                return pos.end
            }
        }
        -1
    }

    /**
     * Parses a quoted-string supporting backslash escapes.
     * Returns index after closing quote or -1 if malformed.
     * Examples:
     * - "utf-8"
     * - "hello\\"world"
     */
    private static func parseQuoted(input: String, offset: Int64): Int64 {
        var i = offset
        if (i >= input.size || input[i..i + 1] != "\"") {
            return -1
        }
        i += 1
        while (i < input.size) {
            let ch = input[i..i + 1]
            if (ch == "\\") {
                i += 1
                if (i >= input.size) {
                    return -1
                }
                // Escaped char must be ASCII for safety
                let esc = input[i..i + 1]
                if (!esc.isAscii()) {
                    return -1
                }
                i += 1
                continue
            }
            if (ch == "\"") {
                return i + 1
            }
            i += 1
        }
        -1
    }

    /**
     * Tail-recursive parameter parser that validates name=value pairs separated by ';'.
     * Guarantees progress and enforces an upper bound on pairs to avoid pathological inputs.
     */
    private static func parseParamsAt(s: String, startIndex: Int64, pairCount: Int64): Bool {
        if (pairCount > 128) {
            return false
        }
        var index = skipSpaces(s, startIndex)
        // parameter name
        let nameEnd = readToken(s, index)
        if (nameEnd < 0) {
            return false
        }
        index = nameEnd
        index = skipSpaces(s, index)
        // '=' required
        if (index >= s.size || s[index..index + 1] != "=") {
            return false
        }
        index += 1
        index = skipSpaces(s, index)
        if (index >= s.size) {
            return false
        }
        // value: token or quoted
        if (s[index..index + 1] == "\"") {
            let qEnd = parseQuoted(s, index)
            if (qEnd < 0) {
                return false
            }
            index = qEnd
        } else {
            let valEnd = readToken(s, index)
            if (valEnd < 0) {
                return false
            }
            index = valEnd
        }
        index = skipSpaces(s, index)
        if (index >= s.size) {
            return true
        }
        if (s[index..index + 1] != ";") {
            return false
        }
        index += 1
        if (index <= startIndex) {
            return false
        }
        parseParamsAt(s, index, pairCount + 1)
    }

    /**
     * Validates parameter list: name=value pairs separated by ';'.
     * Value can be an unquoted token or a quoted-string.
     * Leading/trailing spaces around name, '=' and value are tolerated.
     * Examples of valid parameter lists:
     * - charset=utf-8
     * - charset="utf-8"
     * - charset=utf-8; format=flowed
     * - title="hello\\"world"; version=1
     *
     * Robustness: guarantees progress each loop to avoid infinite cycles and
     * enforces a reasonable maximum number of parameter pairs.
     */
    private static func validateParams(paramString: String): Bool {
        parseParamsAt(paramString, 0, 0)
    }

    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        logDebug(executionContext, node, rootNode, instanceLocation)

        // Ignore non-strings
        let nodeType = TypeFactory.getValueNodeType(node)
        if (nodeType != JsonType.STRING) {
            return
        }

        if (collectAnnotations(executionContext)) {
            putAnnotation(executionContext) {
                annotationBuilder => annotationBuilder
                    .setInstanceLocation(instanceLocation)
                    .setValue(JsonNodeAnnotationValue.ValueOfString(contentMediaType))
            }
        }

        if (let Some(value) <- node.tryAsString()) {
            if (!matches(value)) {
                executionContext
                    .getValidationErrors()
                    .add(
                        message()
                            .setInstanceNode(node)
                            .setInstanceLocation(instanceLocation)
                            .setFailFast(executionContext.isFailFast())
                            .setArguments([contentMediaType])
                            .build())
            }
        }
    }
}
