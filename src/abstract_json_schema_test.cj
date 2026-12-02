package jsonschemavalidator

import std.unittest.assertEqual
import std.unittest.fail
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestSuite
import std.unittest.TestSuiteBuilder
import std.unittest.UnitTestCase
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail
import std.unittest.testmacro.TestTemplate
import stdxlocal.encoding.json.JsonValue
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager
import std.fs.File
import jsonschemavalidator.utils.FileUtil

@TestTemplate
public abstract class AbstractJsonSchemaTest {
    private static let SCHEMA: FCMPString = StringCacheManager.intern("$schema")

    private static const DEFAULT_VERSION_FLAG = VersionFlag.V202012

    private static const ASSERT_MSG_ERROR_CODE = "Validation result should contain {0} error code"

    private static const ASSERT_MSG_TYPE = "Validation result should contain {0} type"

    protected func validate(dataPath: String) {
        let dataNode = getJsonNodeFromPath(dataPath)
        getJsonSchemaFromDataNode(dataNode).validate(dataNode)
    }

    // cjlint-ignore -start !G.ITF.04
    protected func assertValidatorType(filename: String, typeCode: String) {
        let errorMessageType = ValidatorTypeCodeValues.getErrorMessageType(typeCode)
        let validationMessages = validate(filename)
        var foundCode = false
        for (message in validationMessages) {
            if (message.getCode().getOrThrow() == errorMessageType.getErrorCode()) {
                foundCode = true
                break
            }
        }
        if (!foundCode) {
            @Fail(DefaultMessageSource
                .getInstance()
                .getMessage(ASSERT_MSG_ERROR_CODE, [errorMessageType.getErrorCode()]))
        }
        var foundType = false
        for (message in validationMessages) {
            if (message.getType().getOrThrow() == errorMessageType.getErrorCodeValue()) {
                foundType = true
                break
            }
        }
        if (!foundType) {
            @Fail(DefaultMessageSource
                .getInstance()
                .getMessage(ASSERT_MSG_TYPE, [errorMessageType.getErrorCode()]))
        }
    }
    // cjlint-ignore -end !G.ITF.04

    /**
     * Resolve a JSON Schema from a data node referencing it via "$schema".
     *
     * @throws IllegalArgumentException if no "$schema" is present in the document
     */
    private func getJsonSchemaFromDataNode(dataNode: JsonValue): JsonSchema {
        if (let Some(schemaPath) <- dataNode.asObject().get(SCHEMA)) {
            let path = schemaPath.asString().getValue()
            let node = getJsonNodeFromPath(path)
            return getJsonSchema(node)
        }
        throw IllegalArgumentException("No schema found on document to test")
    }

    private func getJsonNodeFromPath(path: String): JsonValue {
        JsonValue.fromStr(FileUtil.readAllText(path).getOrThrow())
    }

    private func getJsonSchema(node: JsonValue): JsonSchema {
        JsonSchemaFactory
            .getInstance(SpecVersionDetector.detectOptionalVersion(node, false) ?? DEFAULT_VERSION_FLAG)
            .getSchema(node)
    }
}
