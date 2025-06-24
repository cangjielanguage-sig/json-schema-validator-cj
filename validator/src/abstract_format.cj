package jsonschemavalidator

public abstract class AbstractFormat <: BaseFormat {

    public init(name: String, errorMessageDescription: String) {
        super(name, errorMessageDescription)
    }

    // cjlint-ignore -start !G.FUN.02
    public override func matches(executionContext: ExecutionContext, value: ?String): Bool {
        return matches(value)
    }
    // cjlint-ignore -end !G.FUN.02

    public func matches(value: ?String): Bool
}
