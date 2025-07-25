package jsonschemavalidator

public enum TestResultKind <: Equatable<TestResultKind> {
    | Skipped
    | Succeeded
    | Failed

    public operator func ==(other: TestResultKind): Bool {
        match ((this, other)) {
            case (Skipped, Skipped) => true
            case (Succeeded, Succeeded) => true
            case (Failed, Failed) => true
            case _ => false
        }
    }
}
