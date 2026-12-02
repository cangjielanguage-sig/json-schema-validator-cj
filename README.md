<div align="center">
<h1>json-schema-validator</h1>
</div>

<p align="center">
<img alt="" src="https://img.shields.io/badge/release-v1.0.0-blue" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/build-pass-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/cjc-v1.2.0-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/cjcov-90.2%25%20lines%20%2F%2069.6%25%20branches-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/project-open-brightgreen" style="display: inline-block;" />
</p>

## 介绍

json-schema-validator 是一个使用仓颉语言实现的 JSON Schema 校验库，包名 `jsonschemavalidator`，提供 JSON Schema 校验能力，支持自定义 Meta-Schema、词表（Vocabulary）、关键字（Keyword）与 Format。

典型使用流程：`JsonSchemaFactory.getInstance(版本)` 创建工厂 → `getSchema(...)` 加载 schema → `validate(...)` 校验数据并返回 `Set<ValidationMessage>`。

### 特性

- 🚀 多草案支持

  支持 JSON Schema Draft 4 / 6 / 7 / 2019-09 / 2020-12，按 schema 的 `$schema` 自动识别方言

- 🚀 引用解析

  支持 `$ref`、`$recursiveRef`（2019-09）、`$dynamicRef`（2020-12）及递归引用解析

- 🚀 格式断言全集

  内置 date-time、email、uri、iri、uuid、hostname、duration 等格式断言，可自定义扩展

- 🚀 可定制的校验器内核

  支持自定义 Meta-Schema、词表（Vocabulary）、关键字（Keyword）与 Format

- 🚀 默认值应用与遍历

  `walk` + `JsonSchemaWalkListener` 支持默认值应用（applyDefaults）、注解收集等数据遍历场景

- 🚀 多种输出格式

  内置 DEFAULT / BOOLEAN / FLAG / LIST / HIERARCHICAL / RESULT 六种 `OutputFormat`，支持自定义输出形态

## 软件架构

工程为单仓颉包 `jsonschemavalidator`（动态库形态）。核心链路：`JsonSchemaFactory` 按草案版本创建并缓存工厂，经 `SchemaLoaders`（URI → 加载器映射）与 `SchemaMappers`（前缀重定向）受控加载 schema，构建 `JsonSchema` 校验器树；`validate` 入口按关键字分发到各校验器执行断言，诊断经 `ValidationMessage` 输出，或经 `output` 子包格式化为 OpenAPI 风格的结果单元。

源码包含三个子包：`utils`（IRI/路径工具）、`walk`（遍历流程）、`output`（输出单元格式化）。

### 源码目录

```shell
json-schema-validator-cj
|-- src/                          # 库源码（校验器/格式断言/遍历/输出；output、utils、walk 子包）
|-- stdxlocal/                    # vendored stdx 依赖（定制标准库源码，来源与许可证见 README.OpenSource）
|-- doc/                          # 文档目录
|   |-- feature_api.md            # 接口说明文档
|   `-- json_schema_validator_architecture.png  # 架构图
|-- scripts/                      # 构建与检查脚本
|   |-- build-and-test.sh         # 构建并运行全部单元测试
|   `-- cjlint/config/            # cjlint 规则配置
|-- test/                         # 测试目录
|   |-- suite/                    # JSON-Schema-Test-Suite 官方用例（各草案）
|   `-- resources/                # 测试资源数据
|-- cjpm.toml                     # 库工程文件
|-- CHANGELOG.md                  # 版本变更记录
|-- LICENSE                       # Apache License 2.0
|-- README.OpenSource             # 开源软件说明
`-- README.md
```

### 接口说明

特性与接口说明详见 [特性文档](./doc/feature_api.md)。

## 使用说明

### 编译构建

```shell
# 编译库（产物 target/release/libjsonschemavalidator.so）
cjpm build

# 运行全部单元测试与官方套件用例
bash scripts/build-and-test.sh
```

> 注意：请勿直接执行 `cjpm test`。cjc 1.2.0 在 `-O2` 下编译测试目标会触发
> Internal Compiler Error（Interrupt signal (11)，Error Code: 13），
> `scripts/build-and-test.sh` 会在测试阶段临时改写 `compile-option` 并在结束后自动还原（失败时经 trap 还原）。

### 功能示例

#### 校验 JSON 数据

```cangjie
import jsonschemavalidator.*

main(): Int64 {
    // 1. 选择版本，创建工厂实例
    let factory = JsonSchemaFactory.getInstance(VersionFlag.V7)

    // 2. 加载 JSON Schema（字符串方式；生产环境推荐 SchemaLocation）
    let schema = factory.getSchema(
        """
        {
          "type": "object",
          "properties": {
            "name": {"type": "string"},
            "age": {"type": "integer", "minimum": 0}
          },
          "required": ["name"]
        }
        """)

    // 3. 校验数据
    let messages = schema.validate("""
        {"name": "x", "age": -1}
        """)

    // 4. 处理结果
    if (messages.size == 0) {
        println("校验通过")
    } else {
        for (message in messages) {
            // 输出: 错误: must have a minimum value of 0
            println("错误: ${message.getError()}")
            // 输出: 位置: /age
            println("位置: ${message.getInstanceLocation()?.toString() ?? ''}")
        }
    }
    return 0
}
```

更多用法（schema 加载器、URI 映射、walk 遍历、输出格式定制等）见 [feature_api.md 使用示例](./doc/feature_api.md)。

## 升级与行为变更

相对 master（60ca59d）存在以下破坏性/行为变更，升级前请完整阅读本节：

1. 公共 JSON 类型迁移至 `stdxlocal` 包：`import stdx.encoding.json.*` → `import stdxlocal.encoding.json.*`（编译期不兼容）。
2. 库形态 `static` → `dynamic`，使用方链接方式变化。
3. 2019-09 / 2020-12 方言默认不再断言 format（静默放宽校验），需要恢复断言请显式配置 `formatAssertionsEnabled(true)`。
4. `JsonSchema.getKeyword()` 删除；dependencies 消息参数改为 `propertyDeps.toString()` 并合并同实例位置消息，下游文案断言需调整。

## 约束与限制

在下述版本验证通过：

| 编号 | 依赖构建工具 | 版本号 |
|----|----|----|
| 1 | **cjc** | v1.2.0 |
| 2 | **stdx** | v1.2.0.1 |

注意事项：

1. 库为动态库形态，链接 `libjsonschemavalidator.so` 时需同时链接子包（`utils`/`walk`/`output`），并配置 `rpath-link` 解析运行时依赖。
2. `JsonSchema.withConfig` 对根 schema 存在已知限制，切换配置请使用 `getSchema(schema, config)`，详见 [API 已知限制](./doc/feature_api.md)。
3. 经自定义 `SchemaLoader` 加载远程/不可信 schema 时，建议配合 `SchemaMappers` 白名单映射，限制可加载的 URI 范围。
4. 递归深度上限：实例 JSON 解析嵌套深度 1000；`uniqueItems` 元素数默认上限 10000（`uniqueItemsMaxElements`）；$ref 求值链深度默认上限 1000（`refEvaluationDepthLimit`）。非环超长 $ref 链超限抛 `JsonSchemaException`（文案描述深度超限）；真环按 (schemaLocation, instanceLocation) 配对判定，文案为 `Circular $ref`。
5. 内置 HTTP(S) schema 加载器读/写超时各 5s；stdx `ClientBuilder` 暂不支持连接超时，DNS/TCP/TLS 阶段仍可能长时间阻塞，属已知残余风险。
6. `HttpServiceSupport` 为单元/一致性测试专用的本地 HTTP 文件服务（默认 `127.0.0.1:1234`），无鉴权、仅按请求路径回读本地文件，不适用于生产环境。

## 开源协议

本项目基于 [Apache License 2.0](./LICENSE)，请自由地享受和参与开源。

## 参与贡献

欢迎给我们提交 PR，欢迎给我们提交 Issue，欢迎参与任何形式的贡献。
