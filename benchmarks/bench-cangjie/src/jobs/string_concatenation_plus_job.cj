package jsonschemavalidatorbenchmarks.jobs

import std.collection.ArrayList

public class StringConcatenationPlusJob <: BenchmarkJob {
    let baseString: String
    let symbols: ArrayList<String> = ArrayList<String>()

    public init() {
        // Base string for concatenation
        baseString = "The quick brown fox jumps over the lazy dog"

        // List of symbols to concatenate with base string
        let symbolArray = [
            "A",
            "B",
            "C",
            "D",
            "E",
            "F",
            "G",
            "H",
            "I",
            "J",
            "K",
            "L",
            "M",
            "N",
            "O",
            "P",
            "Q",
            "R",
            "S",
            "T",
            "U",
            "V",
            "W",
            "X",
            "Y",
            "Z",
            "0",
            "1",
            "2",
            "3",
            "4",
            "5",
            "6",
            "7",
            "8",
            "9",
            "!",
            "@",
            "#",
            "$",
            "%",
            "^",
            "&",
            "*",
            "(",
            ")",
            "-",
            "_",
            "+",
            "=",
            "[",
            "]",
            "{",
            "}",
            "|",
            "\\",
            ":",
            ";",
            "\"",
            "'",
            "<",
            ">",
            ",",
            ".",
            "?",
            "/",
            "~",
            "`",
            "a",
            "b",
            "c",
            "d",
            "e",
            "f",
            "g",
            "h",
            "i",
            "j",
            "k",
            "l",
            "m",
            "n",
            "o",
            "p",
            "q",
            "r",
            "s",
            "t",
            "u",
            "v",
            "w",
            "x",
            "y",
            "z",
            "α",
            "β",
            "γ",
            "δ",
            "ε",
            "ζ"
        ]

        var i = 0
        while (i < symbolArray.size) {
            symbols.add(symbolArray[i])
            i++
        }
    }

    public override func runIteration(): Unit {
        // Concatenate base string with each symbol using + operator
        var i = 0
        while (i < symbols.size) {
            let symbol = symbols[i]
            let result = baseString + symbol
            // Consume result to prevent optimization
            if (result.isEmpty()) {
                throw IllegalStateException("Concatenation result is empty!")
            }
            if (result.size != baseString.size + symbol.size) {
                throw IllegalStateException("Concatenation length mismatch!")
            }
            i++
        }
    }
}
