package jsonschemavalidatorbenchmarks.jobs;

import java.util.ArrayList;


public class StringConcatenationJob implements BenchmarkJob {

    private final String baseString;
    private final ArrayList<String> symbols = new ArrayList<>();
    private int totalLength;

    public StringConcatenationJob() {
        // Base string for concatenation
        baseString = "The quick brown fox jumps over the lazy dog";

        // List of symbols to concatenate with base string
        String[] symbolArray = {
                "A", "B", "C", "D", "E", "F", "G", "H", "I", "J",
                "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T",
                "U", "V", "W", "X", "Y", "Z", "0", "1", "2", "3",
                "4", "5", "6", "7", "8", "9", "!", "@", "#", "$",
                "%", "^", "&", "*", "(", ")", "-", "_", "+", "=",
                "[", "]", "{", "}", "|", "\\", ":", ";", "\"", "'",
                "<", ">", ",", ".", "?", "/", "~", "`", "a", "b",
                "c", "d", "e", "f", "g", "h", "i", "j", "k", "l",
                "m", "n", "o", "p", "q", "r", "s", "t", "u", "v",
                "w", "x", "y", "z", "α", "β", "γ", "δ", "ε", "ζ"
        };

        for (String symbol : symbolArray) {
            symbols.add(symbol);
        }
    }

    @Override
    public void runIteration() {
        // Concatenate base string with each symbol
        totalLength = 0;
        for (String symbol : symbols) {
            String result = baseString + symbol;
            totalLength += result.length();
            if (result == null || result.isEmpty()) {
                throw new IllegalStateException("Concatenation result is null or empty!");
            }
            if (result.length() != baseString.length() + symbol.length()) {
                throw new IllegalStateException("Concatenation length mismatch!");
            }
        }
    }

    public int getTotalLength() {
        return totalLength;
    }
}
