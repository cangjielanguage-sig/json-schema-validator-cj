package jsonschemavalidator


/**
 * Represents the configuration for a JSON Schema test suite.
 */
public struct TestSuiteParam <: ToString {
    let testName: String
    let versionFlag: VersionFlag
    let testDir: String
    let skipFiles: Array<String>

    init(testName: String, versionFlag: VersionFlag, testDir: String, skipFiles: Array<String>) {
        this.testName = testName
        this.versionFlag = versionFlag
        this.testDir = testDir
        this.skipFiles = skipFiles
    }

    public override func toString(): String {
        "TestSuiteParam(testName: ${testName}, versionFlag: ${versionFlag}, testDir: ${testDir}, skipFiles: ${skipFiles})"
    }
}

