package issue_83_contains_vs_binary_search

import std.collection.ArrayList
import std.collection.HashSet
import std.core.Ordering
import std.fs.File
import std.fs.OpenMode
import std.io.StringReader
import std.unittest.Configuration
import std.unittest.DataStrategyProcessor
import std.unittest.ExplicitGcType
import std.unittest.KeyBaseline
import std.unittest.KeyBatchSize
import std.unittest.KeyWarmup
import std.unittest.KeyMeasurement
import std.unittest.KeyMeasurementInfo
import std.unittest.KeyMinBatches
import std.unittest.Measurement
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.TimeNow
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Bench
import std.unittest.testmacro.Configure
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase

@Test
@Configure[
    warmup: Duration.second,
    minBatches: 20,
    batchSize: 10000..20000,
    baseline: "linearHit"
]
public class HitBenchmarkTest {
    private let hitLine = "iBvlPHyJVpQ"

    @TestCase
    @Bench
    public func linearHit(): Unit {
        @Assert(true, TestLines.ARRAY.contains(hitLine))
    }

    @TestCase
    @Bench
    public func binaryHit(): Unit {
        @Assert(true, binarySearch(TestLines.ARRAY, hitLine))
    }

    @TestCase
    @Bench
    public func hashSetHit(): Unit {
        @Assert(true, TestLines.SET.contains(hitLine))
    }
}

@Test
@Configure[
    warmup: Duration.second,
    minBatches: 20,
    batchSize: 10000..20000,
    baseline: "linearHitFirst"
]
public class HitFirstBenchmarkTest {
    private let firstHitLine = "00ZYNSDY"

    @TestCase
    @Bench
    public func linearHitFirst(): Unit {
        @Assert(true, TestLines.ARRAY.contains(firstHitLine))
    }

    @TestCase
    @Bench
    public func binaryHitFirst(): Unit {
        @Assert(true, binarySearch(TestLines.ARRAY, firstHitLine))
    }

    @TestCase
    @Bench
    public func hashSetHitFirst(): Unit {
        @Assert(true, TestLines.SET.contains(firstHitLine))
    }
}

@Test
@Configure[
    warmup: Duration.second,
    minBatches: 20,
    batchSize: 10000..20000,
    baseline: "linearMiss"
]
public class MissBenchmarkTest {
    private let missingLine = "__Cangjie__"

    @TestCase
    @Bench
    public func linearMiss(): Unit {
        @Assert(false, TestLines.ARRAY.contains(missingLine))
    }

    @TestCase
    @Bench
    public func binaryMiss(): Unit {
        @Assert(false, binarySearch(TestLines.ARRAY, missingLine))
    }

    @TestCase
    @Bench
    public func hashSetMiss(): Unit {
        @Assert(false, TestLines.SET.contains(missingLine))
    }
}

@OverflowWrapping
private func binarySearch(arr: Array<String>, key: String): Bool {
    var lo = 0
    var hi = arr.size - 1
    while (lo <= hi) {
        let mid = lo + ((hi - lo) >> 1)
        match (arr[mid].compare(key)) {
            case Ordering.EQ => return true
            case Ordering.LT => lo = mid + 1
            case Ordering.GT => hi = mid - 1
        }
    }
    false
}

class TestLines {
    protected static var ARRAY: Array<String> = []

    protected static var SET: HashSet<String> = HashSet<String>()

    static init() {
        try (file = File("./sorted_random_strings.txt", OpenMode.Read)) {
            ARRAY = StringReader(file).readToEnd().split("\n")
            SET = HashSet<String>(ARRAY)
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }
}
