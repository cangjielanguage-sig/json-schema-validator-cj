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
        // https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/84
        // Cangjie: cjlint generates misleading warning for the catch block
        } catch (e: Exception) { // cjling-ignore !G.VAR.02 Prefer variable 'e' to follow the principle of minimizing scope.
            LOGGER.error("Error reading file ${path}: ${e.message}")
        }
        None
    }
}
