package jsonschemavalidator
import stdx.encoding.json.ToJson

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail
import std.collection.Set
import std.collection.HashSet
import std.collection.ArrayList
import std.sort.sort

@Test
public class VersionCodeTest {

    @TestCase
    public func testNoneVersionCode(): Unit {
        let versionCode = VersionCode.None
        let versions = versionCode.getVersions()
        
        @Assert(versions.size, 0)
        @Assert(versions.isEmpty(), true)
    }
    
    @TestCase
    public func testAllVersionsVersionCode(): Unit {
        let versionCode = VersionCode.AllVersions
        let versions = versionCode.getVersions()
        
        @Assert(versions.size, 5)
        @Assert(versions.contains(VersionFlag.V4), true)
        @Assert(versions.contains(VersionFlag.V6), true)
        @Assert(versions.contains(VersionFlag.V7), true)
        @Assert(versions.contains(VersionFlag.V201909), true)
        @Assert(versions.contains(VersionFlag.V202012), true)
    }
    
    @TestCase
    public func testMinV6VersionCode(): Unit {
        let versionCode = VersionCode.MinV6
        let versions = versionCode.getVersions()
        
        @Assert(versions.size, 4)
        @Assert(versions.contains(VersionFlag.V4), false)
        @Assert(versions.contains(VersionFlag.V6), true)
        @Assert(versions.contains(VersionFlag.V7), true)
        @Assert(versions.contains(VersionFlag.V201909), true)
        @Assert(versions.contains(VersionFlag.V202012), true)
    }
    
    @TestCase
    public func testMinV6MaxV7VersionCode(): Unit {
        let versionCode = VersionCode.MinV6MaxV7
        let versions = versionCode.getVersions()
        
        @Assert(versions.size, 2)
        @Assert(versions.contains(VersionFlag.V4), false)
        @Assert(versions.contains(VersionFlag.V6), true)
        @Assert(versions.contains(VersionFlag.V7), true)
        @Assert(versions.contains(VersionFlag.V201909), false)
        @Assert(versions.contains(VersionFlag.V202012), false)
    }
    
    @TestCase
    public func testMinV7VersionCode(): Unit {
        let versionCode = VersionCode.MinV7
        let versions = versionCode.getVersions()
        
        @Assert(versions.size, 3)
        @Assert(versions.contains(VersionFlag.V4), false)
        @Assert(versions.contains(VersionFlag.V6), false)
        @Assert(versions.contains(VersionFlag.V7), true)
        @Assert(versions.contains(VersionFlag.V201909), true)
        @Assert(versions.contains(VersionFlag.V202012), true)
    }
    
    @TestCase
    public func testMaxV7VersionCode(): Unit {
        let versionCode = VersionCode.MaxV7
        let versions = versionCode.getVersions()
        
        @Assert(versions.size, 3)
        @Assert(versions.contains(VersionFlag.V4), true)
        @Assert(versions.contains(VersionFlag.V6), true)
        @Assert(versions.contains(VersionFlag.V7), true)
        @Assert(versions.contains(VersionFlag.V201909), false)
        @Assert(versions.contains(VersionFlag.V202012), false)
    }
    
    @TestCase
    public func testMaxV201909VersionCode(): Unit {
        let versionCode = VersionCode.MaxV201909
        let versions = versionCode.getVersions()
        
        @Assert(versions.size, 4)
        @Assert(versions.contains(VersionFlag.V4), true)
        @Assert(versions.contains(VersionFlag.V6), true)
        @Assert(versions.contains(VersionFlag.V7), true)
        @Assert(versions.contains(VersionFlag.V201909), true)
        @Assert(versions.contains(VersionFlag.V202012), false)
    }
    
    @TestCase
    public func testMinV201909VersionCode(): Unit {
        let versionCode = VersionCode.MinV201909
        let versions = versionCode.getVersions()
        
        @Assert(versions.size, 2)
        @Assert(versions.contains(VersionFlag.V4), false)
        @Assert(versions.contains(VersionFlag.V6), false)
        @Assert(versions.contains(VersionFlag.V7), false)
        @Assert(versions.contains(VersionFlag.V201909), true)
        @Assert(versions.contains(VersionFlag.V202012), true)
    }
    
    @TestCase
    public func testMinV202012VersionCode(): Unit {
        let versionCode = VersionCode.MinV202012
        let versions = versionCode.getVersions()
        
        @Assert(versions.size, 1)
        @Assert(versions.contains(VersionFlag.V4), false)
        @Assert(versions.contains(VersionFlag.V6), false)
        @Assert(versions.contains(VersionFlag.V7), false)
        @Assert(versions.contains(VersionFlag.V201909), false)
        @Assert(versions.contains(VersionFlag.V202012), true)
    }
    
    @TestCase
    public func testV201909VersionCode(): Unit {
        let versionCode = VersionCode.V201909
        let versions = versionCode.getVersions()
        
        @Assert(versions.size, 1)
        @Assert(versions.contains(VersionFlag.V4), false)
        @Assert(versions.contains(VersionFlag.V6), false)
        @Assert(versions.contains(VersionFlag.V7), false)
        @Assert(versions.contains(VersionFlag.V201909), true)
        @Assert(versions.contains(VersionFlag.V202012), false)
    }
    
    @TestCase
    public func testV7VersionCode(): Unit {
        let versionCode = VersionCode.V7
        let versions = versionCode.getVersions()
        
        @Assert(versions.size, 1)
        @Assert(versions.contains(VersionFlag.V4), false)
        @Assert(versions.contains(VersionFlag.V6), false)
        @Assert(versions.contains(VersionFlag.V7), true)
        @Assert(versions.contains(VersionFlag.V201909), false)
        @Assert(versions.contains(VersionFlag.V202012), false)
    }
    
    @TestCase
    public func testAllVersionCodes(): Unit {
        let allVersionCodes = [
            VersionCode.None,
            VersionCode.AllVersions,
            VersionCode.MinV6,
            VersionCode.MinV6MaxV7,
            VersionCode.MinV7,
            VersionCode.MaxV7,
            VersionCode.MaxV201909,
            VersionCode.MinV201909,
            VersionCode.MinV202012,
            VersionCode.V201909,
            VersionCode.V7
        ]
        
        @Assert(allVersionCodes.size, 11)
        
        for (versionCode in allVersionCodes) {
            let versions = versionCode.getVersions()
            if (versionCode == VersionCode.None) {  
                @Assert(versions.isEmpty(), true)
            } else {
                @Assert(versions.isEmpty(), false)
            }
        }
    }
    
    @TestCase
    public func testVersionCodeEdgeCases(): Unit {
        // Test that None returns empty set
        let noneVersions = VersionCode.None.getVersions()
        @Assert(noneVersions.isEmpty(), true)
        
        // Test that single version codes return exactly one version
        let v7Versions = VersionCode.V7.getVersions()
        @Assert(v7Versions.size, 1)
        @Assert(v7Versions.contains(VersionFlag.V7), true)
        
        let v201909Versions = VersionCode.V201909.getVersions()
        @Assert(v201909Versions.size, 1)
        @Assert(v201909Versions.contains(VersionFlag.V201909), true)
    }
    
    @TestCase
    public func testVersionCodeConsistency(): Unit {
        // Test that calling getVersions() multiple times returns the same result
        let versionCode = VersionCode.MinV6
        let versions1 = versionCode.getVersions()
        let versions2 = versionCode.getVersions()
        
        @Assert(versions1.size, versions2.size)
        
        for (version in versions1) {
            @Assert(versions2.contains(version), true)
        }
        
        for (version in versions2) {
            @Assert(versions1.contains(version), true)
        }
    }
    
    @TestCase
    public func testVersionCodeBoundaries(): Unit {
        // Test boundary conditions for version ranges
        
        // MinV6 should include V6 and newer
        let minV6 = VersionCode.MinV6.getVersions()
        @Assert(minV6.contains(VersionFlag.V6), true)
        @Assert(minV6.contains(VersionFlag.V4), false)
        
        // MaxV7 should include V7 and older
        let maxV7 = VersionCode.MaxV7.getVersions()
        @Assert(maxV7.contains(VersionFlag.V7), true)
        @Assert(maxV7.contains(VersionFlag.V201909), false)
        
        // MinV201909 should include V201909 and newer
        let minV201909 = VersionCode.MinV201909.getVersions()
        @Assert(minV201909.contains(VersionFlag.V201909), true)
        @Assert(minV201909.contains(VersionFlag.V7), false)
    }
} 