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
    let arrayListStringJob = ArrayListStringAllocationJob()
    let stringOpsJob = StringOperationsJob()
    let stringConcatenationJob = StringConcatenationJob()
    let stringReplaceJob = StringReplaceJob()
    let stringEqualsJob = StringEqualsJob()
    let schemaDraft4Job = SchemaValidationDraft4Job()
    let schemaDraft6Job = SchemaValidationDraft6Job()
    let schemaDraft7Job = SchemaValidationDraft7Job()
    let schemaDraft201909Job = SchemaValidationDraft201909Job()
    let schemaDraft202012Job = SchemaValidationDraft202012Job()

    @Bench
    func allocateArrayString() {
        arrayStringJob.runIteration()
    }

    @Bench
    func allocateArrayListString() {
        arrayListStringJob.runIteration()
    }

    // =========================
    // Access HashMap by Int key
    // =========================

    let accessStdHashMapByIntKeyJob = AccessStdHashMapByIntKeyJob()
    @Bench
    func accessStdHashMapByIntKey() {
        accessStdHashMapByIntKeyJob.runIteration()
    }

    let accessRobinHoodHashMapByIntKeyJob = AccessRobinHoodHashMapByIntKeyJob()
    @Bench
    func accessRobinHoodHashMapByIntKey() {
        accessRobinHoodHashMapByIntKeyJob.runIteration()
    }

    let accessRobinHoodHashMapV2ByIntKeyJob = AccessRobinHoodHashMapV2ByIntKeyJob()
    @Bench
    func accessRobinHoodV2HashMapByIntKey() {
        accessRobinHoodHashMapV2ByIntKeyJob.runIteration()
    }

    let accessCuckooHashMapByIntKeyJob = AccessCuckooHashMapByIntKeyJob()
    @Bench
    func accessCuckooHashMapByIntKey() {
        accessCuckooHashMapByIntKeyJob.runIteration()
    }

    let accessCuckooHashMapV2ByIntKeyJob = AccessCuckooHashMapV2ByIntKeyJob()
    @Bench
    func accessCuckooHashMapV2ByIntKey() {
        accessCuckooHashMapV2ByIntKeyJob.runIteration()
    }

    // =================================
    // Access HashMap by FCMP String key
    // =================================

    let accessStdHashMapByFCMPStringKeyJob = AccessStdHashMapByFCMPStringKeyJob()
    @Bench
    func accessStdHashMapByFCMPStringKey() {
        accessStdHashMapByFCMPStringKeyJob.runIteration()
    }

    let accessRobinHoodHashMapByFCMPStringKeyJob = AccessRobinHoodHashMapByFCMPStringKeyJob()
    @Bench
    func accessRobinHoodHashMapByFCMPStringKey() {
        accessRobinHoodHashMapByFCMPStringKeyJob.runIteration()
    }

    let accessRobinHoodHashMapV2ByFCMPStringKeyJob = AccessRobinHoodHashMapV2ByFCMPStringKeyJob()
    @Bench
    func accessRobinHoodHashMapV2ByFCMPStringKey() {
        accessRobinHoodHashMapV2ByFCMPStringKeyJob.runIteration()
    }

    let accessCuckooHashMapByFCMPStringKeyJob = AccessCuckooHashMapByFCMPStringKeyJob()
    @Bench
    func accessCuckooHashMapByFCMPStringKey() {
        accessCuckooHashMapByFCMPStringKeyJob.runIteration()
    }

    let accessCuckooHashMapV2ByFCMPStringKeyJob = AccessCuckooHashMapV2ByFCMPStringKeyJob()
    @Bench
    func accessCuckooHashMapV2ByFCMPStringKey() {
        accessCuckooHashMapV2ByFCMPStringKeyJob.runIteration()
    }

    // ========================
    // Map access by String key
    // ========================

    let accessStdHashMapByStringKeyJob = AccessStdHashMapByStringKeyJob()
    @Bench
    func accessStdHashMapByStringKey() {
        accessStdHashMapByStringKeyJob.runIteration()
    }

    // ========== String operations ==========

    @Bench
    func stringOperations() {
        stringOpsJob.runIteration()
    }

    @Bench
    func stringConcatenation() {
        stringConcatenationJob.runIteration()
    }

    @Bench
    func stringReplace() {
        stringReplaceJob.runIteration()
    }

    @Bench
    func stringEquals() {
        stringEqualsJob.runIteration()
    }

    // ========== Schema validation ==========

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

    // ====================================================================
    // Obsolete/commented out tests
    // ====================================================================

    // let arrayIntJob = ArrayIntAllocationJob()
    // let arrayFloatJob = ArrayFloatAllocationJob()
    // let arrayListIntJob = ArrayListIntAllocationJob()
    // let arrayListFloatJob = ArrayListFloatAllocationJob()
    // let inetJob = InetAddressValidatorJob()
    // let domainJob = DomainValidatorJob()
    // let parseFileJob = ParseJsonFromFileJob()
    // let parseStringJob = ParseJsonFromStringJob()
    // let regexJob = RegexPatternMatchingJob()
    // let enumJob = EnumValidatorJob()
    // let iterateMapEntriesJob = IterateMapEntriesJob()
    // let arrayRandomAccessJob = ArrayRandomAccessJob()
    // let arrayListRandomAccessJob = ArrayListRandomAccessJob()
    // let stringConcatenationPlusJob = StringConcatenationPlusJob()
    // let stringEqualsManyDuplicatesJob = StringEqualsManyDuplicatesJob()

    // @Bench
    // func arrayRandomAccess() {
    //     arrayRandomAccessJob.runIteration()
    // }

    // @Bench
    // func arrayListRandomAccess() {
    //     arrayListRandomAccessJob.runIteration()
    // }

    // @Bench
    // func iterateMapEntries() {
    //     iterateMapEntriesJob.runIteration()
    // }

    // @Bench
    // func stringEqualsManyDuplicates() {
    //     stringEqualsManyDuplicatesJob.runIteration()
    // }

    // @Bench
    // func stringConcatenationPlus() {
    //     stringConcatenationPlusJob.runIteration()
    // }

    // @Bench
    // func parseJsonFromFile() {
    //     parseFileJob.runIteration()
    // }

    // @Bench
    // func parseJsonFromString() {
    //     parseStringJob.runIteration()
    // }

    // @Bench
    // func domainValidation() {
    //     domainJob.runIteration()
    // }

    // @Bench
    // func inetAddressValidation() {
    //     inetJob.runIteration()
    // }

    // @Bench
    // func regexPatternMatching() {
    //     regexJob.runIteration()
    // }

    // @Bench
    // func enumValidation() {
    //     enumJob.runIteration()
    // }
}
