package jsonschemavalidator

import std.unittest.testmacro.Assert
import std.unittest.testmacro.Configure
import std.unittest.testmacro.Fail
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import std.unittest.assertEqual
import std.unittest.fail
import std.unittest.Configuration
import std.unittest.DataStrategyProcessor
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.collection.HashMap
import stdx.encoding.json.JsonValue
import std.math.numeric.Decimal

public let FORMAT_INPUTS: Array<FormatInput> = [
    FormatInput.DateTime,
    FormatInput.Date,
    FormatInput.Time,
    FormatInput.Duration,
    FormatInput.Email,
    FormatInput.IdnEmail,
    FormatInput.Hostname,
    FormatInput.IdnHostname,
    FormatInput.Ipv4,
    FormatInput.Ipv6,
    FormatInput.Uri,
    FormatInput.UriReference,
    FormatInput.Iri,
    FormatInput.IriReference,
    FormatInput.Uuid,
    FormatInput.JsonPointer,
    FormatInput.RelativeJsonPointer,
    FormatInput.Regex
]

/**
 * Test for format validator.
 */
@Test
public class FormatValidatorTest {
    // cjlint-ignore -start !G.OTH.03
    // cjlint-ignore -start !G.FUN.01
    @TestCase
    public func unknownFormatNoVocab(): Unit {
        let schemaData = ##"{
  "format":"unknown"
}"##
        let schema = JsonSchemaFactory.getInstance(VersionFlag.V202012).getSchema(schemaData)
        let messages = schema.validate("\"hello\"", InputFormat.JSON) {
            executionContext: ExecutionContext => executionContext
                .getExecutionConfig()
                .setFormatAssertionsEnabled(true)
        }
        @Assert(messages.size, 0)
    }

    @TestCase
    public func unknownFormatNoVocabStrictTrue(): Unit {
        let schemaData = ##"{
  "format":"unknown"
}"##
        let config = SchemaValidatorsConfig.builder().strict("format", true).build()
        let schema = JsonSchemaFactory.getInstance(VersionFlag.V202012).getSchema(schemaData, config)
        let messages = schema.validate("\"hello\"", InputFormat.JSON) {
            executionContext: ExecutionContext => executionContext
                .getExecutionConfig()
                .setFormatAssertionsEnabled(true)
        }
        @Assert(messages.size, 1)
        if (let Some(message) <- messages.iterator().next()) {
            @Assert(message.getMessageKey(), "format.unknown")
        } else {
            @Fail("No message found")
        }
    }

    @TestCase
    public func unknownFormatAssertionsVocab(): Unit {
        let metaSchemaData = ##"{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "$id": "https://www.example.com/format-assertion/schema",
  "$vocabulary": {
    "https://json-schema.org/draft/2020-12/vocab/format-assertion": true,
    "https://json-schema.org/draft/2020-12/vocab/applicator": true,
    "https://json-schema.org/draft/2020-12/vocab/core": true
  },
  "allOf": [
    { "$ref": "https://json-schema.org/draft/2020-12/meta/applicator" },
    { "$ref": "https://json-schema.org/draft/2020-12/meta/core" }
  ]
}"##

        let schemaData = ##"{
  "$schema": "https://www.example.com/format-assertion/schema",
  "format":"unknown"
}"##
        let config = SchemaValidatorsConfig.builder().build()
        let schemaLoaders = HashMap<String, String>()
        schemaLoaders["https://www.example.com/format-assertion/schema"] = metaSchemaData
        let schema = JsonSchemaFactory
            .getInstance(VersionFlag.V202012,
                {
                    builder => builder.schemaLoaders(SchemaLoaders.builder().schemas(schemaLoaders))
                })
            .getSchema(schemaData, config)
        let messages = schema.validate("\"hello\"", InputFormat.JSON)
        @Assert(messages.size, 1)
        if (let Some(message) <- messages.iterator().next()) {
            @Assert(message.getMessageKey(), "format.unknown")
        } else {
            @Fail("No message found")
        }
    }

    @TestCase
    public func unknownFormatShouldCollectAnnotations(): Unit {
        let schemaData = ##"{
  "format":"unknown"
}"##
        let schema = JsonSchemaFactory.getInstance(VersionFlag.V202012).getSchema(schemaData)
        let outputUnit = schema.validate("\"hello\"", InputFormat.JSON, OutputFormats.HIERARCHICAL) {
            executionContext: ExecutionContext =>
            executionContext.getExecutionConfig().setAnnotationCollectionEnabled(true)
            executionContext.getExecutionConfig().setAnnotationCollectionFilter({keyword => true})
        }
        if (let Some(annotation) <- outputUnit.getAnnotations().getOrThrow().get("format")) {
            match (annotation) {
                case JsonNodeAnnotationValue.StringValue(value) => @Assert(value, "unknown")
                case _ => @Fail("Invalid annotation type: ${annotation}")
            }
        } else {
            @Fail("No annotation found")
        }
        @Assert(outputUnit.isValid(), true) // as no assertion vocab and assertions not enabled
    }

    @TestCase[formatInput in FORMAT_INPUTS]
    public func formatAssertions(formatInput: FormatInput): Unit {
        let formatSchema = ##"{
  "type": "string",
  "format": ""## + formatInput.getFormat() + ##""
}"##

        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let schema = factory.getSchema(formatSchema, config)
        let messages = schema.validate("\"inval!i:d^(abc]\"", InputFormat.JSON) {
            executionContext: ExecutionContext => executionContext
                .getExecutionConfig()
                .setFormatAssertionsEnabled(true)
        }
        @Assert(messages.isEmpty(), false)
    }

    /**
     * This tests that the changes to use message key doesn't cause a regression to
     * the existing message.
     */
    @TestCase
    public func patternFormatDeprecated(): Unit {
        let customMetaSchema = JsonMetaSchema
            .builder("https://www.example.com/schema", JsonMetaSchema.getV7())
            .format(PatternFormat("custom", "test", "must be test"))
            .build()

        let factory = JsonSchemaFactoryBuilder()
            .defaultMetaSchemaIri(customMetaSchema.getIri())
            .metaSchema(customMetaSchema)
            .build()
        let formatSchema = ##"{
  "type": "string",
  "format": "custom"
}"##
        let config = SchemaValidatorsConfig.builder().build()
        let schema = factory.getSchema(formatSchema, config)
        let messages = schema.validate("\"inval!i:d^(abc]\"", InputFormat.JSON) {
            executionContext => executionContext.getExecutionConfig().setFormatAssertionsEnabled(true)
        }
        @Assert(messages.isEmpty(), false)
        if (let Some(message) <- messages.iterator().next()) {
            @Assert(message.getMessage(), ": does not match the custom pattern must be test")
        } else {
            @Fail("No message found")
        }
    }

    @TestCase
    public func shouldAllowNumberFormat(): Unit {
        let customMetaSchema = JsonMetaSchema
            .builder("https://www.example.com/schema", JsonMetaSchema.getV7())
            .format(CustomNumberFormat(Decimal.parse("12345")))
            .build()

        let factory = JsonSchemaFactoryBuilder()
            .defaultMetaSchemaIri(customMetaSchema.getIri())
            .metaSchema(customMetaSchema)
            .build()
        let formatSchema = ##"{
  "type": "number",
  "format": "custom-number"
}"##
        let config = SchemaValidatorsConfig.builder().build()
        let schema = factory.getSchema(formatSchema, config)
        let messages = schema.validate("123451", InputFormat.JSON) {
            executionContext => executionContext.getExecutionConfig().setFormatAssertionsEnabled(true)
        }
        @Assert(messages.isEmpty(), false)
        if (let Some(message) <- messages.iterator().next()) {
            @Assert(message.getMessage(), ": does not match the custom-number pattern ")
        } else {
            @Fail("No message found")
        }

        let messages2 = schema.validate("12345", InputFormat.JSON) {
            executionContext => executionContext.getExecutionConfig().setFormatAssertionsEnabled(true)
        }
        @Assert(messages2.isEmpty(), true)
    }

    @TestCase
    public func draft7DisableFormat(): Unit {
        let schemaData = ##"{
  "format":"uri"
}"##
        let schema = JsonSchemaFactory.getInstance(VersionFlag.V7).getSchema(schemaData)
        let messages = schema.validate("\"hello\"", InputFormat.JSON) {
            executionContext => executionContext.getExecutionConfig().setFormatAssertionsEnabled(false)
        }
        @Assert(messages.size, 0)
    }
    // cjlint-ignore -end !G.FUN.01
    // cjlint-ignore -end !G.OTH.03

}

public class CustomNumberFormat <: Format {
    private let compare: Decimal

    public init(compare: Decimal) {
        this.compare = compare
    }

    public func matches(_: ExecutionContext, validationContext: ValidationContext, value: JsonValue): Bool {
        let nodeType = TypeFactory.getValueNodeType(value, validationContext.getConfig())
        if (nodeType != JsonType.NUMBER && nodeType != JsonType.INTEGER) {
            return true
        }

        if (let Some(number) <- value.tryAsDecimal()) {
            return number.compare(compare) == Ordering.EQ
        }
        return false
    }

    public func getName(): String {
        "custom-number"
    }
}

public enum FormatInput <: ToString {
    | DateTime
    | Date
    | Time
    | Duration
    | Email
    | IdnEmail
    | Hostname
    | IdnHostname
    | Ipv4
    | Ipv6
    | Uri
    | UriReference
    | Iri
    | IriReference
    | Uuid
    | JsonPointer
    | RelativeJsonPointer
    | Regex

    public func getFormat(): String {
        match (this) {
            case DateTime => "date-time"
            case Date => "date"
            case Time => "time"
            case Duration => "duration"
            case Email => "email"
            case IdnEmail => "idn-email"
            case Hostname => "hostname"
            case IdnHostname => "idn-hostname"
            case Ipv4 => "ipv4"
            case Ipv6 => "ipv6"
            case Uri => "uri"
            case UriReference => "uri-reference"
            case Iri => "iri"
            case IriReference => "iri-reference"
            case Uuid => "uuid"
            case JsonPointer => "json-pointer"
            case RelativeJsonPointer => "relative-json-pointer"
            case Regex => "regex"
        }
    }

    public func toString(): String {
        getFormat()
    }
}
