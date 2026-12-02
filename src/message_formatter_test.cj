package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase

@Test
public class MessageFormatterTest {

    @TestCase
    public func testBasicSubstitution(): Unit {
        @Assert(formatMessageTemplate("{0}: has an error with dependencies {1}", ["$", "{a=[c], b=[d]}"]),
            "$: has an error with dependencies {a=[c], b=[d]}")
    }

    @TestCase
    public func testArgContainingPlaceholderIsNotDoubleReplaced(): Unit {
        // 实参文本含 "{1}" 时不得被后续轮次二次替换（单趟扫描修复点）
        @Assert(formatMessageTemplate("value={0}, next={1}", ["{1}", "y"]), "value={1}, next=y")
    }

    @TestCase
    public func testUnmatchedPlaceholderKeptLiteral(): Unit {
        // 超出实参个数的占位符按字面保留（对齐 MessageFormat）
        @Assert(formatMessageTemplate("a={0} b={5}", ["x"]), "a=x b={5}")
    }

    @TestCase
    public func testLiteralBracesKept(): Unit {
        @Assert(formatMessageTemplate("no {args} here {}", ["x"]), "no {args} here {}")
    }
}
