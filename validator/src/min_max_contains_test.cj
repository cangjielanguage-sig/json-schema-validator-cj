package jsonschemavalidator

import std.collection.ArrayList
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestSuite
import std.unittest.TestPackage
import std.unittest.UnitTestCase
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestBuilder
import std.unittest.testmacro.TestCase

@Test
public class MinMaxContainsTest <: AbstractJsonSchemaTest {
    @TestCase
    public func shouldReturnMinContainsKeyword(): Unit {
        assertValidatorType(
            "../test/resources/data/contains/min-contains.json",
            ValidatorTypeCodeValues.MIN_CONTAINS
        )
    }

    @TestCase
    public func shouldReturnContainsKeywordForMinContainsV7(): Unit {
        assertValidatorType(
            "../test/resources/data/contains/min-contains-v7.json",
            ValidatorTypeCodeValues.CONTAINS
        )
    }

    @TestCase
    public func shouldReturnMaxContainsKeyword(): Unit {
        assertValidatorType(
            "../test/resources/data/contains/max-contains.json",
            ValidatorTypeCodeValues.MAX_CONTAINS
        )
    }

    @TestCase
    public func shouldReturnContainsKeywordForMaxContainsV7(): Unit {
        assertValidatorType(
            "../test/resources/data/contains/max-contains-v7.json",
            ValidatorTypeCodeValues.CONTAINS
        )
    }
}
