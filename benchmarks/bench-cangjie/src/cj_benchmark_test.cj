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
    let mapByStringJob = AccessMapByStringKeyJob()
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

    @Bench
    func accessMapByStringKey() {
        mapByStringJob.runIteration()
    }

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

    let builtInHashMapAccessByIntKeyJob = BuiltinHashMapAccessByIntKeyJob()
    @Bench
    func builtInHashMap_AccessByIntKey() {
        builtInHashMapAccessByIntKeyJob.runIteration()
    }

    let stdHashMapAccessByIntKeyJob = StdHashMapAccessByIntKeyJob()
    @Bench
    func stdHashMap_AccessByIntKey() {
        stdHashMapAccessByIntKeyJob.runIteration()
    }

    let builtinHashMapIteratorByIntKeyJob = BuiltinHashMapIteratorByIntKeyJob()
    @Bench
    func builtinHashMap_IteratorByIntKey() {
        builtinHashMapIteratorByIntKeyJob.runIteration()
    }

    let stdHashMapIteratorByIntKeyJob = StdHashMapIteratorByIntKeyJob()
    @Bench
    func stdHashMap_IteratorByIntKey() {
        stdHashMapIteratorByIntKeyJob.runIteration()
    }

    let stdHashMapForeachByIntKeyJob = StdHashMapForeachByIntKeyJob()
    @Bench
    func stdHashMap_ForeachByIntKey() {
        stdHashMapForeachByIntKeyJob.runIteration()
    }

    // ====================================================================
    // Obsolete tests with the latest Cangjie vs Java resuts (Linux x86-64)
    // ====================================================================

    //                 Case                 |                           Cangjie                           |                          Java                          |  Ratio
    //                                      |   Mean  |   P50   |   P95   |   P99    | Err (μs) | Err (%) |  Mean  |  P50   |  P95   |  P99   | Err (μs) | Err (%) | C/J (×)
    // -------------------------------------+---------+---------+---------+----------+----------+---------+--------+--------+--------+--------+----------+---------+--------
    // Allocate Array of Int64              | 1.321   | 1.323   | 2.017   | 10.252   | 0.007    | 0.501   | 0.837  | 0.834  | 0.846  | 0.846  | 0.020    | 2.417   | 1.578
    // Allocate Array of Float64            | 1.317   | 1.323   | 1.679   | 2.289    | 0.009    | 0.703   | 0.829  | 0.830  | 0.843  | 0.843  | 0.038    | 4.552   | 1.588
    // Allocate ArrayList of Int64          | 4.535   | 4.550   | 4.978   | 6.672    | 0.006    | 0.138   | 3.175  | 2.881  | 3.773  | 3.773  | 1.288    | 40.583  | 1.428
    // Allocate ArrayList of Float64        | 1.896   | 1.899   | 3.851   | 5.725    | 0.010    | 0.516   | 4.265  | 4.041  | 4.769  | 4.769  | 1.081    | 25.334  | 0.445
    // Access map (int keys)                | 1.473   | 1.495   | 1.580   | 2.193    | 0.022    | 1.445   | 1.167  | 1.151  | 1.279  | 1.279  | 0.175    | 15.015  | 1.262
    // Array random access                  | 0.039   | 0.039   | 0.042   | 0.048    | 0.000    | 0.154   | 0.053  | 0.055  | 0.055  | 0.055  | 0.010    | 19.355  | 0.742
    // ArrayList random access              | 0.059   | 0.059   | 0.060   | 0.064    | 0.000    | 0.114   | 0.105  | 0.105  | 0.106  | 0.106  | 0.000    | 0.270   | 0.557
    // Iterate map entries                  | 0.297   | 0.299   | 0.309   | 0.334    | 0.002    | 0.741   | 1.268  | 1.259  | 1.308  | 1.308  | 0.059    | 4.636   | 0.235
    // String equals many duplicates        | 12.654  | 12.606  | 13.200  | 14.748   | 0.025    | 0.197   | 6.056  | 6.107  | 6.117  | 6.117  | 0.243    | 4.014   | 2.090
    // String concatenation (interpolation) | 2.772   | 2.783   | 3.314   | 3.511    | 0.008    | 0.301   |        |        |        |        |          |         |
    // Parse JSON (file)                    | 379.654 | 415.170 | 524.870 | 3743.796 | 20.417   | 4.918   | 93.692 | 93.603 | 94.304 | 94.304 | 1.036    | 1.105   | 4.052
    // Parse JSON (string)                  | 289.909 | 279.879 | 387.960 | 1787.384 | 11.463   | 4.096   | 80.504 | 80.720 | 83.947 | 83.947 | 6.291    | 7.815   | 3.601
    // Regex pattern matching               | 25.049  | 25.063  | 25.577  | 26.276   | 0.037    | 0.146   | 20.756 | 20.771 | 21.688 | 21.688 | 1.608    | 7.749   | 1.207
    // Domain validation                    | 17.291  | 19.330  | 88.197  | 98.089   | 0.762    | 3.941   | 4.963  | 4.913  | 5.070  | 5.070  | 0.232    | 4.677   | 3.484
    // Inet address validation              | 17.999  | 22.612  | 120.727 | 156.047  | 2.003    | 8.859   | 2.552  | 2.553  | 2.598  | 2.598  | 0.085    | 3.327   | 7.054
    // Enum validation                      | 25.961  | 25.652  | 41.248  | 61.476   | 0.244    | 0.952   | 1.825  | 1.826  | 1.845  | 1.845  | 0.053    | 2.891   | 14.228
    // -------------------------------------+---------+---------+---------+----------+----------+---------+--------+--------+--------+--------+----------+---------+--------
    //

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
    // func allocateArrayInt() {
    //     arrayIntJob.runIteration()
    // }

    // @Bench
    // func allocateArrayFloat() {
    //     arrayFloatJob.runIteration()
    // }

    // @Bench
    // func allocateArrayListInt() {
    //     arrayListIntJob.runIteration()
    // }

    // @Bench
    // func allocateArrayListFloat() {
    //     arrayListFloatJob.runIteration()
    // }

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
