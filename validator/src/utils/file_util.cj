package jsonschemavalidator.utils

import std.fs.File
import std.fs.OpenMode
import std.io.StringReader

public class FileUtil {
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
        // cjlint-ignore -start !G.VAR.02
        } catch (e: Exception) {
            // cjlint-ignore -end !G.VAR.02
            println("Error reading file ${path}: ${e.message}")
        }
        None
    }
}
