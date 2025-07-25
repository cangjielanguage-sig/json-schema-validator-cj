package jsonschemavalidator

import std.collection.ArrayList
import std.collection.collectArray
import std.collection.forEach
import std.collection.map
import std.env.getStdOut
import std.fs.Path
import std.fs.File
import std.fs.Directory
import std.fs.FileInfo
import std.fs.OpenMode
import std.io.StringReader
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.TestTemplate
import std.unittest.assertEqual
import std.unittest.fail
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestSuite
import std.unittest.TestSuiteBuilder
import std.unittest.UnitTestCase
import stdx.encoding.json.JsonValue
import stdx.encoding.json.ToJson
import stdx.serialization.serialization.DataModel
import stdx.log.LogLevel
import stdx.log.Logger
import stdx.log.getGlobalLogger
import stdx.log.setGlobalLogger
import stdx.logger.SimpleLogger

/**
 * Factory for the JSON Schema test suites.
 * Provides common functionality for running JSON Schema compliance tests.
 */
public abstract class AbstractJsonSchemaSuiteTest {
    protected static let LOGGER: Logger = getGlobalLogger()

    protected prop name: String
    protected prop testParams: Array<TestSuiteParam>
    protected func initTestSuite(): TestSuite {
        (testParams |> internalInitTestSuite).build()
    }

    private let httpServiceSupport = HttpServiceSupport()

    private let unitTestCaseConfiguration = Configuration()

    private func beforeAll(): Unit {
        let logger = SimpleLogger(getStdOut())
        logger.level = LogLevel.DEBUG
        setGlobalLogger(logger)

        httpServiceSupport.start()
    }

    private func afterAll(): Unit {
        httpServiceSupport.stop()
    }

    /**
     * Builds a specific suite of test cases for validating JSON Schema implementations.
     *
     * @param suiteName The name of the test suite.
     * @param testSuiteParams The parameters for the test suite.
     * @return A test suite builder for the specified test suite.
     */
    protected func internalInitTestSuite(testSuiteParams: Array<TestSuiteParam>): TestSuiteBuilder {
        let builder = TestSuite.builder(name).configure(Configuration())
        testSuiteParams |>
            forEach {
            param: TestSuiteParam =>
            // println(param.toString())
            createTestCases(param) |>
                forEach {
                tc: TestCaseJson =>
                // println(tc.toString())
                tc.getTestSpecs() |>
                    forEach {
                    ts: TestSpecJson =>
                    // println(ts.toString())
                    builder.add(buildTestCase(param, tc, ts))
                    ()
                }
            }
        }
        builder
    }

    /**
     * Collects and returns all test cases defined in JSON files under the given base path.
     *
     * The method recursively searches for JSON files, skipping any files explicitly listed
     * in `skipFiles` (either by full path or filename). For each valid JSON file, it loads
     * the test source and extracts individual test cases.
     *
     * @param defaultVersion The default version flag (currently unused in this function).
     * @param basePath The root directory to begin the recursive search for test case JSON files.
     * @param skipFiles A list of file paths or names to exclude from processing.
     * @return An array of TestCaseJson instances aggregated from all discovered files.
     */
    private static func createTestCases(param: TestSuiteParam): Array<TestCaseJson> {
        let testCases = ArrayList<TestCaseJson>()

        let jsonFiles = findJsonFilesRecursively(param.testDir)
        for (jsonFile in jsonFiles) {
            if (needToSkipFile(jsonFile, param)) {
                LOGGER.debug("Skip file: ${jsonFile}")
                continue
            }

            let testSource = loadTestSourceFromJsonFile(jsonFile, false, String.empty)
            for (testCase in testSource.getTestCases()) {
                testCases.add(testCase)
            }
        }

        return testCases.toArray()
    }

    private static func needToSkipFile(fileName: String, param: TestSuiteParam): Bool {
        for (skipFile in param.skipFiles) {
            if (fileName.endsWith(skipFile)) {
                return true // Skip file
            }
        }
        return false // File is ok to proceed with it
    }

    /**
     * Executes a given test case and returns the result.
     *
     * For each test specification within the test case, the function logs execution details.
     *
     * @param testCase The test case to execute, including schema and input specifications.
     * @return The result of the test execution: either Succeeded or Failed.
     */
    private func runTestCase(schema: JsonSchema, testCase: TestCaseJson, testSpec: TestSpecJson): Unit {
        try {
            let errors = schema.validate(
                testSpec.getData(),
                OutputFormats.DEFAULT,
                {
                    executionContext: ExecutionContext, validationContext: ValidationContext =>
                    let path = testCase.getSource().getPath()
                    executionContext
                        .getExecutionConfig()
                        .setFormatAssertionsEnabled(
                            path.parent.toString().contains("/format/") || "ecmascript-regex.json" == path.fileName)
                }
            )
            if (testSpec.isValid()) {
                assertEqual("!errors.isEmpty()", "true", !errors.isEmpty(), true)
            } else {
                assertEqual("errors.isEmpty()", "true", errors.isEmpty(), true)
            }
        } catch (e: Exception) {
            fail(e.message)
        }
    }

    private func buildTestCase(param: TestSuiteParam, testCase: TestCaseJson, testSpec: TestSpecJson): UnitTestCase {
        //TODO:
        // if (testCase.isDisabled()) {
        //     return None
        // }

        let name = "${param.testName} - ${testCase.getDescription()} - ${testCase.getSource().getShortPathString()}"
        UnitTestCase.create(name, configuration: unitTestCaseConfiguration) {
            =>
            let validatorFactory = buildValidatorFactory(param.versionFlag, testCase)
            let configBuilder = SchemaValidatorsConfig.builder().build()
            //TODO(Damir): Add strictness to testCase and isCustomMessageSupported, readOnly, writeOnly to testCase's config
            // configBuilder.typeLoose
            // configBuilder.getStrictness() |> forEach {
            //     (key: String, value: Bool) =>
            //     if (key == "typeLoose") {
            //         configBuilder.strictness(value)
            //     }
            // }
            // configBuilder.readOnly
            // configBuilder.writeOnly
            let schema = validatorFactory.getSchema(testCase.getSchema(), configBuilder)
            runTestCase(schema, testCase, testSpec)
        }
    }

    private static func findJsonFilesRecursively(basePath: String): Array<String> {
        let resultFiles = ArrayList<String>()
        let fileInfos = Directory.readFrom(basePath)
        for (fileInfo in fileInfos) {
            if (fileInfo.isDirectory()) {
                let subDirFiles = findJsonFilesRecursively(fileInfo.path.toString())
                resultFiles.add(all: subDirFiles)
            } else if (fileInfo.isRegular()) {
                if (fileInfo.path.extensionName == "json") {
                    resultFiles.add(fileInfo.path.toString())
                }
            }
        }
        return resultFiles.toArray()
    }

    private static func loadTestSourceFromJsonFile(
        path: String,
        disabled: Bool,
        reason: String
    ): TestSourceJson {
        LOGGER.debug("Reading file: ${path}")
        let jsonText = File.readAllText(path).getOrThrow()
        let jsonValue = JsonValue.fromStr(jsonText)
        return TestSourceJsonFactory.create(jsonValue, path)
    }

    private func buildValidatorFactory(defaultVersion: VersionFlag, testCase: TestCaseJson): JsonSchemaFactory {
        // if (testCase.isDisabled()) {
        //     return None
        // }
        let specVersion: VersionFlag = SpecVersionDetector.detectVersion(
            testCase.getSchema(),
            testCase.getSpecification(),
            defaultVersion,
            false
        )
        let base = JsonSchemaFactory.getInstance(specVersion)
        JsonSchemaFactory
            .builder(base)
            .schemaMappers(
                SchemaMappers.builder().mapPrefix("https://", "http://").mapPrefix("http://json-schema.org", "resource:"))
            .build()
    }
}
