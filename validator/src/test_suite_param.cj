package jsonschemavalidator

import std.fs.Path
import std.collection.ArrayList

/**
 * Represents the configuration for a JSON Schema test suite.
 */
public struct TestSuiteParam <: ToString {
    let testName: String
    let versionFlag: VersionFlag
    let testDir: String
    let skipTests: ArrayList<SkipFile>
    let skipFiles: ArrayList<String>
    let skipByDescriptions: ArrayList<String>

    init(
        testName: String,
        versionFlag: VersionFlag,
        testDir: String,
        skipTests!: ArrayList<SkipFile> = ArrayList<SkipFile>(),
        skipByFiles!: ArrayList<String> = ArrayList<String>(),
        skipByDescriptions!: ArrayList<String> = ArrayList<String>()
    ) {
        this.testName = testName
        this.versionFlag = versionFlag
        this.testDir = testDir.replace("/", Path.Separator)
        this.skipTests = skipTests
        this.skipFiles = skipByFiles
        this.skipByDescriptions = skipByDescriptions
    }

    public override func toString(): String {
        "TestSuiteParam(testName: ${testName}, versionFlag: ${versionFlag}, testDir: ${testDir}, skipFiles: ${skipFiles}, skipByDescriptions: ${skipByDescriptions})"
    }
}

public struct SkipFile {
    let fileName: String
    let testCases: Array<SkipTestCase>

    init(fileName: String, testCases: Array<SkipTestCase>) {
        this.fileName = fileName.replace("/", Path.Separator)
        this.testCases = testCases
    }
}

public struct SkipTestCase {
    let description: String
    let specDescriptions: Array<String>

    init(description: String, specs!: Array<String> = []) {
        this.description = description
        this.specDescriptions = specs
    }
}
