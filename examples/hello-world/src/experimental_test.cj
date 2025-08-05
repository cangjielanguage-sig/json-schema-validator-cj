package json_schema_validator_hello_world

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase

// TODO: Delete the test before release

@Test
public class ExperimentalTest {
    @TestCase
    public static func testCompareStrings(): Unit {
        let expected = "This is a test string"
        let actual = Some<String>("This is a test string")
        let exampleOutput = OutputUnit()
        exampleOutput.setSchemaLocation(actual.getOrThrow())
        let outputUnit = OutputUnit()
        if (let Some(schemaLocation) <- exampleOutput.getSchemaLocation()) {
            outputUnit.setSchemaLocation(schemaLocation)
        }
        if (let Some(schemaLocation) <- outputUnit.getSchemaLocation()) {
            println("%%${schemaLocation}%%")
            println("%%${expected}%%")
            if (schemaLocation != expected) {
                throw IllegalStateException("${schemaLocation} != ${expected}")
            }
            // if (true) {
            //     throw IllegalStateException("This is a test string")
            // }
        }
    }
}
