package jsonschemavalidatorbenchmarks

import std.unittest.Configuration
import std.unittest.DataStrategyProcessor
import std.unittest.ExplicitGcType
import std.unittest.KeyExplicitGC
import std.unittest.KeyMeasurementInfo
import std.unittest.KeyMinBatches
import std.unittest.KeyMinDuration
import std.unittest.KeyWarmup
import std.unittest.Measurement
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.TimeNow
import std.unittest.testmacro.Bench
import std.unittest.testmacro.Configure
import std.unittest.testmacro.Test
import jsonschemavalidatorbenchmarks.jobs.*

@Configure[
    warmup: Duration.second * 1,
    minDuration: Duration.second * 4,
    minBatches: 5,
    explicitGC: ExplicitGcType.Heavy
]
@Test
class CjBenchmarkTest {
    let arrayStringJob = ArrayStringAllocationJob()
    let arrayIntJob = ArrayIntAllocationJob()
    let arrayFloatJob = ArrayFloatAllocationJob()
    let arrayListStringJob = ArrayListStringAllocationJob()
    let arrayListIntJob = ArrayListIntAllocationJob()
    let arrayListFloatJob = ArrayListFloatAllocationJob()
    let mapByIntJob = AccessMapByIntKeyJob()
    let mapByStringJob = AccessMapByStringKeyJob()
    let inetJob = InetAddressValidatorJob()
    let domainJob = DomainValidatorJob()
    let parseFileJob = ParseJsonFromFileJob()
    let parseStringJob = ParseJsonFromStringJob()
    let regexJob = RegexPatternMatchingJob()
    let enumJob = EnumValidatorJob()
    let stringOpsJob = StringOperationsJob()
    let iterateMapEntriesJob = IterateMapEntriesJob()
    let arrayRandomAccessJob = ArrayRandomAccessJob()
    let arrayListRandomAccessJob = ArrayListRandomAccessJob()
    let stringConcatenationJob = StringConcatenationJob()
    let stringConcatenationPlusJob = StringConcatenationPlusJob()
    let stringReplaceJob = StringReplaceJob()
    let stringEqualsJob = StringEqualsJob()
    let stringEqualsManyDuplicatesJob = StringEqualsManyDuplicatesJob()
    let stringEqualsLongJob = StringEqualsLongJob()
    let stringEqualsManyDuplicatesLongJob = StringEqualsManyDuplicatesLongJob()
    let schemaDraft4Job = SchemaValidationDraft4Job()
    let schemaDraft6Job = SchemaValidationDraft6Job()
    let schemaDraft7Job = SchemaValidationDraft7Job()
    let schemaDraft201909Job = SchemaValidationDraft201909Job()
    let schemaDraft202012Job = SchemaValidationDraft202012Job()
    let schemaInvalidDraft4Job = SchemaValidationInvalidDraft4Job()
    let schemaInvalidDraft6Job = SchemaValidationInvalidDraft6Job()
    let schemaInvalidDraft7Job = SchemaValidationInvalidDraft7Job()
    let schemaInvalidDraft201909Job = SchemaValidationInvalidDraft201909Job()
    let schemaInvalidDraft202012Job = SchemaValidationInvalidDraft202012Job()

    @Bench
    func allocateArrayString() {
        arrayStringJob.runIteration()
    }

    @Bench
    func allocateArrayInt() {
        arrayIntJob.runIteration()
    }

    @Bench
    func allocateArrayFloat() {
        arrayFloatJob.runIteration()
    }

    @Bench
    func allocateArrayListString() {
        arrayListStringJob.runIteration()
    }

    @Bench
    func allocateArrayListInt() {
        arrayListIntJob.runIteration()
    }

    @Bench
    func allocateArrayListFloat() {
        arrayListFloatJob.runIteration()
    }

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
    func stringOperations() {
        stringOpsJob.runIteration()
    }

    @Bench
    func iterateMapEntries() {
        iterateMapEntriesJob.runIteration()
    }

    @Bench
    func arrayRandomAccess() {
        arrayRandomAccessJob.runIteration()
    }

    @Bench
    func arrayListRandomAccess() {
        arrayListRandomAccessJob.runIteration()
    }

    @Bench
    func stringConcatenation() {
        stringConcatenationJob.runIteration()
    }

    @Bench
    func stringConcatenationPlus() {
        stringConcatenationPlusJob.runIteration()
    }

    @Bench
    func stringReplace() {
        stringReplaceJob.runIteration()
    }

    @Bench
    func stringEquals() {
        stringEqualsJob.runIteration()
    }

    @Bench
    func stringEqualsManyDuplicates() {
        stringEqualsManyDuplicatesJob.runIteration()
    }

    @Bench
    func stringEqualsLong() {
        stringEqualsLongJob.runIteration()
    }

    @Bench
    func stringEqualsManyDuplicatesLong() {
        stringEqualsManyDuplicatesLongJob.runIteration()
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

    @Bench
    func schemaValidateInvalidDraft4() {
        schemaInvalidDraft4Job.runIteration()
    }

    @Bench
    func schemaValidateInvalidDraft6() {
        schemaInvalidDraft6Job.runIteration()
    }

    @Bench
    func schemaValidateInvalidDraft7() {
        schemaInvalidDraft7Job.runIteration()
    }

    @Bench
    func schemaValidateInvalidDraft201909() {
        schemaInvalidDraft201909Job.runIteration()
    }

    @Bench
    func schemaValidateInvalidDraft202012() {
        schemaInvalidDraft202012Job.runIteration()
    }
}
