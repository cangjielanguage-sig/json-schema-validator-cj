package jsonschemavalidator

public class IPv6AwareEmailValidator <: EmailValidator {
    public init(allowLocal: Bool, allowTld: Bool) {
        super(allowLocal, allowTld)
    }

    protected override func isValidDomain(domain: String): Bool {
        let processedDomain = if (domain.startsWith("[IPv6:")) {
            domain.replace("IPv6:", String.empty)
        } else {
            domain
        }

        return super.isValidDomain(processedDomain)
    }
}
