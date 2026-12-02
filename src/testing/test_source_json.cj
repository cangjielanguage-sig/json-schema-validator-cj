package jsonschemavalidator.testing

import std.collection.ArrayList
import stdxlocal.encoding.json.JsonValue
import std.fs.Path

/**
 * Represents a collection of test cases loaded from a JSON file.
 *
 * ../test/suite/tests/draft2020-12/fooBar.json
 */
public class TestSourceJson {
    private let testCases: Array<TestCaseJson>
    private let path: Path

    public func getPath(): Path {
        path
    }

    public func getShortPathString(): String {
        "${path.parent.fileName}${Path.Separator}${path.fileName}"
    }

    public func getTestCases(): Array<TestCaseJson> {
        testCases
    }

    public init(
        testCases: Array<TestCaseJson>,
        path: String
    ) {
        this.testCases = testCases
        this.path = Path(path)
        if (this.testCases.isEmpty()) {
            return
        }
        for (testCase in this.testCases) {
            testCase.setSource(this)
        }
    }
}
