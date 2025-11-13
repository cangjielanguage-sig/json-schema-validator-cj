package jsonschemavalidatorbenchmarks;

import jsonschemavalidatorbenchmarks.jobs.*;

import java.io.IOException;

public class Main {
    public static void main(String[] args) throws IOException {
        BenchmarkRunner runner = new BenchmarkRunner();

        System.out.println("====================");
        runner.printResult("Access Map by Int Key", runner.run(new AccessMapByIntKeyJob(), 60000, 120000));
        System.out.println("====================");
        runner.printResult("Access Map by String Key", runner.run(new AccessMapByStringKeyJob(), 60000, 120000));
        System.out.println("====================");
        runner.printResult("Parse JSON from file", runner.run(new ParseJsonFromFileJob(), 1500, 3000));
        System.out.println("====================");
        runner.printResult("Parse JSON from string", runner.run(new ParseJsonFromStringJob(), 1500, 3000));
        System.out.println("====================");
        runner.printResult("Inet Address Validator", runner.run(new InetAddressValidatorJob(), 1500, 3000));
        System.out.println("====================");
        runner.printResult("Regex pattern matching", runner.run(new RegexPatternMatchingJob(), 1500, 3000));
        System.out.println("====================");
        runner.printResult("Schema validation", runner.run(new SchemaValidationJob(), 1500, 3000));
        System.out.println("====================");
    }
}
