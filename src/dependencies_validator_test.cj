package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import stdxlocal.encoding.json.JsonValue

@Test
public class DependenciesValidatorTest {

    /**
     * 对齐上游 1.5.4：arguments 取 propertyDeps.toString()（整表字符串），
     * 同一实例位置下多条缺失依赖的消息完全相同，由 Set 合并为 1 条。
     */
    @TestCase
    public func testPropertyDepsMessagesMergedLikeUpstream(): Unit {
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V7)
        let schema = factory.getSchema("{\"dependencies\":{\"a\":[\"c\"],\"b\":[\"d\"]}}")
        let messages = schema.validate("{\"a\":1,\"b\":2}")
        @Assert(messages.size, 1)
        for (m in messages) {
            @Assert(m.getMessage().contains("{a=[c], b=[d]}"), true)
        }
    }

    @TestCase
    public func testSinglePropertyDepsMessageArguments(): Unit {
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V7)
        let schema = factory.getSchema("{\"dependencies\":{\"a\":[\"c\"]}}")
        let messages = schema.validate("{\"a\":1}")
        @Assert(messages.size, 1)
        for (m in messages) {
            @Assert(m.getMessage().contains("{a=[c]}"), true)
        }
    }

    @TestCase
    public func testSatisfiedDependenciesProduceNoError(): Unit {
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V7)
        let schema = factory.getSchema("{\"dependencies\":{\"a\":[\"c\"],\"b\":[\"d\"]}}")
        let messages = schema.validate("{\"a\":1,\"b\":2,\"c\":3,\"d\":4}")
        @Assert(messages.size, 0)
    }

    @TestCase
    public func testFromJsonValueInstance(): Unit {
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V7)
        let schema = factory.getSchema("{\"dependencies\":{\"a\":[\"c\"]}}")
        let messages = schema.validate(JsonValue.fromStr("{\"a\":1}"))
        @Assert(messages.size, 1)
    }
}
