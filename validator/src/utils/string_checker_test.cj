package jsonschemavalidator.utils

import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Test

@Test
public class StringCheckerTest {
    
    @TestCase
    public func testIsInteger(): Unit {
        @Assert(StringChecker.isInteger(Option<String>.None), false)
        @Assert(StringChecker.isInteger(""), false)
        @Assert(StringChecker.isInteger(" "), false)
        @Assert(StringChecker.isInteger("123"), true)
        @Assert(StringChecker.isInteger("-123"), true)
        @Assert(StringChecker.isInteger("+123"), true)
        @Assert(StringChecker.isInteger(" 123 "), true)
        @Assert(StringChecker.isInteger("12.34"), false)
        @Assert(StringChecker.isInteger("abc"), false)
        @Assert(StringChecker.isInteger("12a"), false)
        @Assert(StringChecker.isInteger("+"), false)
        @Assert(StringChecker.isInteger("-"), false)
        @Assert(StringChecker.isInteger(" + "), false)
        @Assert(StringChecker.isInteger(" - "), false)
    }
    
    @TestCase
    public func testIsBoolean(): Unit {
        @Assert(StringChecker.isBoolean(Option<String>.None), false)
        @Assert(StringChecker.isBoolean(""), false)
        @Assert(StringChecker.isBoolean(" "), false)
        @Assert(StringChecker.isBoolean("true"), true)
        @Assert(StringChecker.isBoolean("false"), true)
        @Assert(StringChecker.isBoolean("TRUE"), false)
        @Assert(StringChecker.isBoolean("FALSE"), false)
        @Assert(StringChecker.isBoolean(" True "), false)
        @Assert(StringChecker.isBoolean("yes"), false)
        @Assert(StringChecker.isBoolean("no"), false)
        @Assert(StringChecker.isBoolean("1"), false)
        @Assert(StringChecker.isBoolean("0"), false)
    }
    
    @TestCase
    public func testIsNumeric(): Unit {
        @Assert(StringChecker.isNumeric(Option<String>.None), false)
        @Assert(StringChecker.isNumeric(""), false)
        @Assert(StringChecker.isNumeric(" "), false)
        @Assert(StringChecker.isNumeric("123"), true)
        @Assert(StringChecker.isNumeric("-123"), true)
        @Assert(StringChecker.isNumeric("+123"), true)
        @Assert(StringChecker.isNumeric("12.34"), true)
        @Assert(StringChecker.isNumeric("-12.34"), true)
        @Assert(StringChecker.isNumeric("+12.34"), true)
        @Assert(StringChecker.isNumeric(" 12.34 "), true)
        @Assert(StringChecker.isNumeric("12.34.56"), false) // Multiple decimal points
        @Assert(StringChecker.isNumeric("abc"), false)
        @Assert(StringChecker.isNumeric("12a"), false)
        @Assert(StringChecker.isNumeric("12.34a"), false)
        @Assert(StringChecker.isNumeric("+"), false)
        @Assert(StringChecker.isNumeric("-"), false)
        @Assert(StringChecker.isNumeric(" + "), false)
        @Assert(StringChecker.isNumeric(" - "), false)
        @Assert(StringChecker.isNumeric("+."), false)
        @Assert(StringChecker.isNumeric("-."), false)
        @Assert(StringChecker.isNumeric(" +. "), false)
        @Assert(StringChecker.isNumeric(" -. "), false)
        @Assert(StringChecker.isNumeric("."), false)
        @Assert(StringChecker.isNumeric(" . "), false)
        
        // Scientific notation tests
        @Assert(StringChecker.isNumeric("1.23E10"), true)
        @Assert(StringChecker.isNumeric("1.23e10"), true)
        @Assert(StringChecker.isNumeric("1.23E-10"), true)
        @Assert(StringChecker.isNumeric("1.23e-10"), true)
        @Assert(StringChecker.isNumeric("1.23E+10"), true)
        @Assert(StringChecker.isNumeric("1.23e+10"), true)
        @Assert(StringChecker.isNumeric("-1.23E10"), true)
        @Assert(StringChecker.isNumeric("+1.23E10"), true)
        @Assert(StringChecker.isNumeric("123E10"), true)
        @Assert(StringChecker.isNumeric("123e-10"), true)
        @Assert(StringChecker.isNumeric(" 1.23E10 "), true)
        
        // Invalid scientific notation
        @Assert(StringChecker.isNumeric("1.23E"), false) // Missing exponent
        @Assert(StringChecker.isNumeric("1.23e"), false) // Missing exponent
        @Assert(StringChecker.isNumeric("1.23E+"), false) // Missing exponent digits
        @Assert(StringChecker.isNumeric("1.23e-"), false) // Missing exponent digits
        @Assert(StringChecker.isNumeric("E10"), false) // Missing mantissa
        @Assert(StringChecker.isNumeric("e10"), false) // Missing mantissa
        @Assert(StringChecker.isNumeric("1.23E10.5"), false) // Decimal in exponent
        @Assert(StringChecker.isNumeric("1.23e10.5"), false) // Decimal in exponent
        @Assert(StringChecker.isNumeric("1.23E1E2"), false) // Multiple E
        @Assert(StringChecker.isNumeric("1.23e1e2"), false) // Multiple e
        @Assert(StringChecker.isNumeric("1.23Eabc"), false) // Non-numeric exponent
        @Assert(StringChecker.isNumeric("1.23eabc"), false) // Non-numeric exponent
    }
} 