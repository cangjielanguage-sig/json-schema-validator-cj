package jsonschemavalidator.resource

import std.unittest.*
import std.unittest.testmacro.*
import jsonschemavalidator.AbsoluteIri

@Test
public class PrefixSchemaMapperTest {
    
    @TestCase
    public func testPrefixMatching(): Unit {
        let mapper = PrefixSchemaMapper("http://example.com/", "https://new-example.com/")
        let inputUri = AbsoluteIri.of("http://example.com/schema.json")
        let result = mapper.map(inputUri)
        @Assert(result?.toString(), "https://new-example.com/schema.json")
    }
} 