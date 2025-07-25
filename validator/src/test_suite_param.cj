package jsonschemavalidator


/**
 * Represents the configuration for a JSON Schema test suite.
 */
public struct TestSuiteParam <: ToString {
    let testName: String
    let versionFlag: VersionFlag
    let testDir: String
    let skipFiles: Array<String>
    let skipByDescriptions: Array<String>

    init(testName: String, versionFlag: VersionFlag, testDir: String, skipByFiles!: Array<String> = [], skipByDescriptions!: Array<String> = []) {
        this.testName = testName
        this.versionFlag = versionFlag
        this.testDir = testDir
        this.skipFiles = skipByFiles
        this.skipByDescriptions = skipByDescriptions
    }

    public override func toString(): String {
        "TestSuiteParam(testName: ${testName}, versionFlag: ${versionFlag}, testDir: ${testDir}, skipFiles: ${skipFiles}, skipByDescriptions: ${skipByDescriptions})"
    }
}

