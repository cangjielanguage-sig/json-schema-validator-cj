package jsonschemavalidator.utils

import std.fs.File
import std.fs.OpenMode
import std.io.StringReader
import stdx.log.Logger
import stdx.log.LogLevel
import stdx.log.getGlobalLogger

public class FileUtil {
    private static let LOGGER: Logger = getGlobalLogger()

    /**
     * Truncates externally supplied text for logging so oversized or
     * unexpected content is never written to the log verbatim.
     *
     * @param text the raw text
     * @param maxRunes the maximum number of runes to keep
     * @return the truncated text with an ellipsis marker when cut
     */
    public static func truncateForLog(text: String, maxRunes: Int64): String {
        let runes = text.toRuneArray()
        if (runes.size <= maxRunes) {
            return text
        }
        let sb = StringBuilder()
        for (i in 0..maxRunes) {
            sb.append(runes[i])
        }
        sb.append("...(truncated, length=${runes.size})")
        return sb.toString()
    }

    /**
     * Read all text from a text file.
     *
     * @param path The path to the file.
     * @return The contents of the file.
     */
    public static func readAllText(path: String): ?String {
        try {
            try (file = File(path, OpenMode.Read)) {
                return StringReader(file).readToEnd()
            }
        // TODO: Remove cjling-ignore after fixing the Cangjie compiler issue
        // https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/84 // cjlint-ignore !G.OTH.03 documentation link
        // Cangjie: cjlint generates misleading warning for the catch block
        } catch (e: Exception) { // cjling-ignore !G.VAR.02 Prefer variable 'e' to follow the principle of minimizing scope.
            LOGGER.error("Error reading file ${truncateForLog(path, 128)}: ${e.message}")
        }
        None
    }
}
