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
        match (result) {
            case Option<AbsoluteIri>.Some(mappedUri) => @Assert(mappedUri.toString(), "https://new-example.com/schema.json")
            case _ => @Fail("Expected non-null result for matching prefix")
        }
    }
} 