package jsonschemavalidatorbenchmarks

import jsonschemavalidatorbenchmarks.jobs.*

@Configure[
    warmup: Duration.second * 6,
    minDuration: Duration.second * 18,
    minBatches: 5,
    explicitGC: ExplicitGcType.Disabled
]
@Test
class CjBenchmarkTest {
    let mapByIntJob = AccessMapByIntKeyJob()
    let mapByStringJob = AccessMapByStringKeyJob()
    let inetJob = InetAddressValidatorJob()
    let domainJob = DomainValidatorJob()
    let parseFileJob = ParseJsonFromFileJob()
    let parseStringJob = ParseJsonFromStringJob()
    let regexJob = RegexPatternMatchingJob()
    let enumJob = EnumValidatorJob()
    let schemaDraft4Job = SchemaValidationDraft4Job()
    let schemaDraft6Job = SchemaValidationDraft6Job()
    let schemaDraft7Job = SchemaValidationDraft7Job()
    let schemaDraft201909Job = SchemaValidationDraft201909Job()
    let schemaDraft202012Job = SchemaValidationDraft202012Job()

    @Bench
    func accessMapByIntKey() {
        mapByIntJob.runIteration()
    }

    @Bench
    func accessMapByStringKey() {
        mapByStringJob.runIteration()
    }

    @Bench
    func domainValidation() {
        domainJob.runIteration()
    }

    @Bench
    func inetAddressValidation() {
        inetJob.runIteration()
    }

    @Bench
    func parseJsonFromFile() {
        parseFileJob.runIteration()
    }

    @Bench
    func parseJsonFromString() {
        parseStringJob.runIteration()
    }

    @Bench
    func regexPatternMatching() {
        regexJob.runIteration()
    }

    @Bench
    func enumValidation() {
        enumJob.runIteration()
    }

    @Bench
    func schemaValidateDraft4() {
        schemaDraft4Job.runIteration()
    }

    @Bench
    func schemaValidateDraft6() {
        schemaDraft6Job.runIteration()
    }

    @Bench
    func schemaValidateDraft7() {
        schemaDraft7Job.runIteration()
    }

    @Bench
    func schemaValidateDraft201909() {
        schemaDraft201909Job.runIteration()
    }

    @Bench
    func schemaValidateDraft202012() {
        schemaDraft202012Job.runIteration()
    }
}
