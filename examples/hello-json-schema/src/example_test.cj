package hellojsonschema

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import jsonschemavalidator.DomainValidator

@Test
public class ExampleTest {
    @TestCase
    public static func testValidDomains(): Unit {
        let isValid = DomainValidator.getInstance(false).isValid("www.apache.org" /* cjlint-ignore !G.OTH.03 */) // cjlint-ignore !G.VAR.02
        println("Domain validation result: ${isValid}")
        @Expect(isValid, true)
    }    
}
