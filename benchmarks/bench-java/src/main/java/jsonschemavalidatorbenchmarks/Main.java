package jsonschemavalidatorbenchmarks;

import jsonschemavalidatorbenchmarks.jobs.*;

import java.io.IOException;

public class Main {
    public static void main(String[] args) throws IOException {
        BenchmarkRunner runner = new BenchmarkRunner();

        System.out.println("====================");
        runner.printResult("Parse JSON from file", runner.run(new ParseJsonFromFileJob(), 10000));

        System.out.println("====================");
        runner.printResult("Parse JSON from string", runner.run(new ParseJsonFromStringJob(), 10000));

        System.out.println("====================");
        runner.printResult("Inet Address Validator", runner.run(new InetAddressValidatorJob(), 10000));

        System.out.println("====================");
        runner.printResult("Regex pattern matching", runner.run(new RegexPatternMatchingJob(), 10000));

        System.out.println("====================");
        runner.printResult("Schema validation", runner.run(new SchemaValidationJob(), 10000));

        System.out.println("====================");
    }
} 