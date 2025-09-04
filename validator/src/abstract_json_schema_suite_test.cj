package jsonschemavalidator

import std.collection.ArrayList
import std.collection.collectArray
import std.collection.filter
import std.collection.flatten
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
import std.unittest.assertEqual
import std.unittest.fail
import std.unittest.Configuration
import std.unittest.KeySkip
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
import jsonschemavalidator.testing.TestSpecJson
import jsonschemavalidator.testing.TestCaseJson
import jsonschemavalidator.testing.TestSourceJson
import jsonschemavalidator.testing.TestSourceJsonFactory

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

    private func beforeAll(): Unit {
        let logger = SimpleLogger(getStdOut())
        logger.level = LogLevel.ERROR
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
        builder.beforeAll({
            => beforeAll()
        }).afterAll({
            => afterAll()
        })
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
    public static func createTestCases(param: TestSuiteParam): Array<TestCaseJson> {
        findJsonFilesRecursively(param.testDir) |>
            filter {
            f: String =>
            let nts = needToSkipByFile(f, param)
            if (nts) {
                LOGGER.debug("TestCase is skipped by file: ${f}")
            }
            !nts
        } |> map {
            f: String => TestSourceJsonFactory.load(f).getTestCases()
        } |> flatten |>
            filter {
            tc: TestCaseJson =>
            let nts = needToSkipByDescription(tc.getDescription(), param)
            if (nts) {
                LOGGER.debug("TestCase is skipped by description: ${tc.getDescription()}")
            }
            !nts
        } |> collectArray
    }

    // cjlint-ignore -start !G.FUN.01
    private static func needToSkipTestCase(
        testCaseName: String,
        param: TestSuiteParam,
        testCase: TestCaseJson,
        testSpec: TestSpecJson
    ): Bool {
        for (skipTest in param.skipTests) {
            let skipFileName = Path(param.testDir).join(skipTest.fileName).normalize().toString()
            if (testCase.getFileName().endsWith(skipFileName)) {
                // Test file is in the skip list
                if (skipTest.testCases.size == 0) {
                    // Skip the test file completely
                    LOGGER.debug("Test file is skipped: ${testCaseName}")
                    return true
                }
                for (skipTestCase in skipTest.testCases) {
                    if (skipTestCase.description == testCase.getDescription()) {
                        if (skipTestCase.specDescriptions.size == 0) {
                            // Skip the test case completely
                            LOGGER.debug("Test case is skipped: ${testCaseName}")
                            return true
                        }
                        for (skipSpecDescriptions in skipTestCase.specDescriptions) {
                            if (skipSpecDescriptions == testSpec.getDescription()) {
                                // Skip the test spec
                                LOGGER.debug("Test spec is skipped: ${testCaseName}")
                                return true
                            }
                        }
                    }
                }
            }
        }
        if (testCase.isDisabled()) {
            LOGGER.debug("TestCase is disabled: ${testCaseName}")
            return true
        }
        if (testSpec.isDisabled()) {
            LOGGER.debug("TestSpec is disabled: ${testCaseName}")
            return true
        }
        if (needToSkipByDescription(testSpec.getDescription(), param)) {
            LOGGER.debug("TestSpec is skipped by description: ${testCaseName}")
            return true
        }

        return false
    }
    // cjlint-ignore -end !G.FUN.01

    public static func needToSkipByDescription(description: String, param: TestSuiteParam): Bool {
        for (skipDescription in param.skipByDescriptions) {
            if (description.contains(skipDescription)) {
                return true
            }
        }
        return false
    }

    private static func needToSkipByFile(fileName: String, param: TestSuiteParam): Bool {
        for (skipFile in param.skipFiles) {
            let skipFileName = Path(skipFile).normalize().toString()
            if (fileName.endsWith(skipFileName)) {
                return true // Skip file
            }
        }

        for (skipTest in param.skipTests) {
            let skipFileName = Path(param.testDir).join(skipTest.fileName).normalize().toString()
            if (fileName.endsWith(skipFileName)) {
                if (skipTest.testCases.size == 0) { // No test cases - skip the test file completely
                    LOGGER.debug("Test file is skipped: ${fileName}")
                    return true
                }
            }
        }

        return false // File is ok to proceed with it
    }

    private static func isAssertionsEnabled(testCase: TestCaseJson): Bool {
        let fileName = testCase.getSource().getPath().fileName
        let parentDir = testCase.getSource().getPath().parent.fileName
        return parentDir == "format" || fileName == "ecmascript-regex.json" || fileName == "uuid.json"
    }

    /**
     * Executes a given test case and returns the result.
     *
     * For each test specification within the test case, the function logs execution details.
     *
     * @param testCase The test case to execute, including schema and input specifications.
     * @return The result of the test execution: either Succeeded or Failed.
     */
    public static func runTestCase(schema: JsonSchema, testCase: TestCaseJson, testSpec: TestSpecJson): Unit {
        try {
            let errors = schema.validate(
                testSpec.getData(),
                OutputFormats.DEFAULT,
                {
                    executionContext: ExecutionContext, _: ValidationContext => executionContext
                        .getExecutionConfig()
                        .setFormatAssertionsEnabled(isAssertionsEnabled(testCase))
                }
            )
            if (testSpec.isValid()) {
                assertEqual("errors.isEmpty()", "true", true, errors.isEmpty())
            } else {
                assertEqual("errors.isEmpty()", "false", false, errors.isEmpty())
            }
        } catch (e: Exception) {
            fail(e.message)
        }
    }

    private func buildTestCase(param: TestSuiteParam, testCase: TestCaseJson, testSpec: TestSpecJson): UnitTestCase {
        let configuration = Configuration()
        let name = "${param.testName} - ${testCase.getSource().getShortPathString()} - testCase(${testCase.getDescription()}) - testSpec(${testSpec.getDescription()})"

        if (needToSkipTestCase(name, param, testCase, testSpec)) {
            configuration.set(KeySkip.skip, true) // Mark a test case as skipped
            return UnitTestCase.create(name, configuration: configuration) {=> ()}
        }

        UnitTestCase.create(name, configuration: configuration) {
            =>
            let schema = buildSchema(param, testCase, testSpec)
            runTestCase(schema, testCase, testSpec)
        }
    }

    public static func buildSchema(param: TestSuiteParam, testCase: TestCaseJson, testSpec: TestSpecJson): JsonSchema {
        // cjlint-ignore -start !G.VAR.02
        let configBuilder = SchemaValidatorsConfig.builder()
        // cjlint-ignore -end !G.VAR.02

        if (let Some(config) <- testSpec.getConfig()) {
            if (let Some(isCustomMessageSupported) <- config.tryBoolField("isCustomMessageSupported")) {
                configBuilder.errorMessageKeyword(if (isCustomMessageSupported) {
                    "message"
                } else {
                    None
                })
            }
            if (let Some(readOnly) <- config.tryBoolField("readOnly")) {
                configBuilder.readOnly(readOnly)
            }
            if (let Some(writeOnly) <- config.tryBoolField("writeOnly")) {
                configBuilder.writeOnly(writeOnly)
            }
        }
        let validatorFactory = buildValidatorFactory(param.versionFlag, testCase)
        let testCaseFileUri = SchemaLocation.of(
            "classpath:/" + Path("${testCase.getSource().getShortPathString()}")
                .normalize()
                .toString()
                .replace("\\", "/"))
        return validatorFactory.getSchema(testCaseFileUri, testCase.getSchema(), configBuilder.build())
    }

    private static func findJsonFilesRecursively(basePath: String): Array<String> {
        let resultFiles = ArrayList<String>()
        if (basePath.endsWith(".json")) {
            return [basePath]
        }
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

    private static func buildValidatorFactory(defaultVersion: VersionFlag, testCase: TestCaseJson): JsonSchemaFactory {
        let specVersion: VersionFlag = SpecVersionDetector.detectVersion(
            testCase.getSchema(),
            testCase.getSpecification(),
            defaultVersion,
            false
        )
        let base = JsonSchemaFactory.getInstance(specVersion)
        // cjlint-ignore -start !G.OTH.03
        JsonSchemaFactory
            .builder(base)
            .schemaLoaders(SchemaLoaders.builder().add(LocalhostUriSchemaLoader()))
            .schemaMappers(SchemaMappers.builder().mapPrefix("https://", "http://"))
            .build()
        // cjlint-ignore -end !G.OTH.03
    }
}
