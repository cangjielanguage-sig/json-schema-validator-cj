# jsonschemavalidator 特性文档

## 介绍

jsonschemavalidator 是一个使用仓颉语言实现的 JSON Schema 校验库，包名 `jsonschemavalidator`，支持 JSON Schema Draft 4 / 6 / 7 / 2019-09 / 2020-12，覆盖 `$ref`/`$dynamicRef` 解析、格式断言、OpenAPI 3 discriminator、默认值应用（applyDefaults）等能力。

## 1 JsonSchemaFactory 类

库的主入口类：按指定版本创建（内部缓存）工厂实例并加载 schema，默认方言仅在输入未指定 `$schema` 时生效。校验执行与诊断消息分别由 JsonSchema（见 [3.1](#31-jsonschema)）与 ValidationMessage（见 [3.2](#32-validationmessage)）承担，校验配置类 SchemaValidatorsConfig 见 1.10。

```cangjie
/**
 * JsonSchema 工厂入口类
 *
 * 按版本创建并缓存工厂实例，提供 schema 加载、元 schema 访问
 * 与组件级创建入口。
 */
public class JsonSchemaFactory {
    // 工厂创建（见 1.1）
    public static func getInstance(versionFlag: VersionFlag): JsonSchemaFactory
    public static func getInstance(versionFlag: VersionFlag,
        builderCustomizer: ?(JsonSchemaFactoryBuilder) -> Unit): JsonSchemaFactory

    // 构建器入口（见 1.2）
    public static func builder(): JsonSchemaFactoryBuilder
    public static func builder(blueprint: JsonSchemaFactory): JsonSchemaFactoryBuilder

    // schema 加载：getSchema 共 13 个重载（见 1.3 ~ 1.7）

    // 元 schema 与组件访问（见 1.8）
    public func getMetaSchema(iri: String, config: SchemaValidatorsConfig): JsonMetaSchema
    public func getSchemaLoader(): SchemaLoader
    public func create(validationContext: ValidationContext, schemaLocation: SchemaLocation,
        jsonNode: JsonValue, config: SchemaValidatorsConfig): JsonSchema

    // 静态工具方法（见 1.9）
    public static func normalizeMetaSchemaUri(id: String): String
    public static func checkVersion(versionFlag: ?VersionFlag): ?JsonSchemaVersion
}
```

### 1.1 getInstance —— 工厂创建（2 个静态方法）

```cangjie
/**
 * 创建使用默认 schema 方言的工厂实例。
 * 当输入 schema 未指定 $schema 时，使用 versionFlag 对应的方言。
 */
public static func getInstance(versionFlag: VersionFlag): JsonSchemaFactory
```

```cangjie
/** 创建工厂实例，并通过 builderCustomizer 定制 JsonSchemaFactoryBuilder 配置。 */
public static func getInstance(
    versionFlag: VersionFlag,
    builderCustomizer: ?(JsonSchemaFactoryBuilder) -> Unit
): JsonSchemaFactory
```

### 1.2 builder —— 构建器入口（2 个静态方法）

构建器的完整配置方法见 [3.13 JsonSchemaFactoryBuilder](#313-jsonschemafactorybuilder)。

```cangjie
/** 创建一个全新的 JsonSchemaFactoryBuilder。 */
public static func builder(): JsonSchemaFactoryBuilder
```

```cangjie
/**
 * 以 blueprint 工厂的配置为初始值创建构建器，
 * 用于复制并修改现有工厂配置。
 */
public static func builder(blueprint: JsonSchemaFactory): JsonSchemaFactoryBuilder
```

```cangjie
// 以 2019-09 工厂为蓝本派生新配置
JsonSchemaFactory.builder(JsonSchemaFactory.getInstance(VersionFlag.V201909))
```

### 1.3 getSchema —— 字符串加载（4 个重载）

从字符串、输入流、URI（IRI）或已解析的 `JsonValue` 加载 schema（getSchema 共 13 个重载，见 1.3 ~ 1.7）；schema 无效时抛出 `InvalidSchemaException`（见 [2.3 InvalidSchemaException](#23-invalidschemaexception)）。

从 JSON 文本直接加载 schema。**注意**：此方式可能加载不可信内容，生产环境推荐使用 `SchemaLocation` 重载。

```cangjie
/**
 * 从 JSON 字符串加载 schema。
 * 警告：不推荐在生产环境使用（不可信内容）；建议使用 SchemaLocation 重载。
 */
public func getSchema(schema: String): JsonSchema

/** 从 JSON 字符串加载 schema，并指定校验配置。 */
public func getSchema(schema: String, config: SchemaValidatorsConfig): JsonSchema

/** 从字符串加载 schema，并按 inputFormat 解析（如 InputFormat.JSON）。 */
public func getSchema(schema: String, inputFormat: InputFormat): JsonSchema

/** 从字符串加载 schema，指定输入格式与校验配置。 */
public func getSchema(schema: String, inputFormat: InputFormat, config: SchemaValidatorsConfig): JsonSchema
```

### 1.4 getSchema —— 输入流加载（3 个重载）

从输入流加载 schema，适合文件、网络等来源。

```cangjie
/** 从 InputStream 加载 schema。 */
public func getSchema(schemaStream: InputStream): JsonSchema

/** 从 InputStream 加载 schema，并指定校验配置。 */
public func getSchema(schemaStream: InputStream, config: SchemaValidatorsConfig): JsonSchema

/** 从 InputStream 加载 schema，指定输入格式与校验配置。 */
public func getSchema(schemaStream: InputStream, inputFormat: InputFormat, config: SchemaValidatorsConfig): JsonSchema
```

### 1.5 getSchema —— 按 URI 加载（推荐方式，2 个重载）

按 URI（IRI）加载 schema，配合 `SchemaLoaders` / `SchemaMappers` 实现受控的远程/本地加载。

```cangjie
/** 按 schema URI 加载（推荐）。 */
public func getSchema(schemaUri: SchemaLocation): JsonSchema

/** 按 schema URI 加载，并指定校验配置。 */
public func getSchema(schemaUri: SchemaLocation, config: SchemaValidatorsConfig): JsonSchema
```

### 1.6 getSchema —— 由 JsonValue 构造（2 个重载）

从已解析的 `JsonValue` 构造 schema，位置默认为文档根 `SchemaLocation.DOCUMENT`。

```cangjie
/** 从 JsonValue 构造 schema（位置为 DOCUMENT）。 */
public func getSchema(jsonNode: JsonValue): JsonSchema

/** 从 JsonValue 构造 schema，并指定校验配置。 */
public func getSchema(jsonNode: JsonValue, config: SchemaValidatorsConfig): JsonSchema
```

### 1.7 getSchema —— 在指定 URI 下由 JsonValue 创建（2 个重载）

在指定 URI 下由 `JsonValue` 直接创建 schema（用于内存中构造带标识的 schema）。

```cangjie
/** 在 schemaUri 下由 JsonValue 创建 schema。 */
public func getSchema(schemaUri: SchemaLocation, jsonNode: JsonValue): JsonSchema

/** 在 schemaUri 下由 JsonValue 创建 schema，并指定校验配置。 */
public func getSchema(schemaUri: SchemaLocation, jsonNode: JsonValue, config: SchemaValidatorsConfig): JsonSchema
```

### 1.8 元 schema 与组件访问

```cangjie
/** 获取指定 IRI 的 meta-schema。 */
public func getMetaSchema(iri: String, config: SchemaValidatorsConfig): JsonMetaSchema

/** 获取工厂使用的 SchemaLoader。 */
public func getSchemaLoader(): SchemaLoader

/** 组件级创建入口：在 ValidationContext 中按位置与配置创建 schema。 */
public func create(
    validationContext: ValidationContext,
    schemaLocation: SchemaLocation,
    jsonNode: JsonValue,
    config: SchemaValidatorsConfig
): JsonSchema
```

### 1.9 静态工具方法（2 个方法）

```cangjie
/** 规范化 meta-schema URI（去掉尾部 # 等）。 */
public static func normalizeMetaSchemaUri(id: String): String

/** 将可选版本标识解析为对应的 JsonSchemaVersion（未知则返回 None）。 */
public static func checkVersion(versionFlag: ?VersionFlag): ?JsonSchemaVersion
```

### 1.10 SchemaValidatorsConfig 配置类

校验行为配置对象（不可变，经 `SchemaValidatorsConfigBuilder` 构建创建，Builder 方法见 [3.14 SchemaValidatorsConfigBuilder](#314-schemavalidatorsconfigbuilder)）。

#### 1.10.1 构造函数（静态工厂，2 个方法）

```cangjie
/** 新建 Builder（链式配置后 build() 出不可变配置）。 */
public static func builder(): SchemaValidatorsConfigBuilder

/** 由现有配置派生 Builder，便于在已有配置基础上修改。 */
public static func builder(config: SchemaValidatorsConfig): SchemaValidatorsConfigBuilder
```

#### 1.10.2 配置属性

配置属性由类常量与访问方法组成；全部属性经 Builder 设置，访问方法按主题分组如下。

```cangjie
public class SchemaValidatorsConfig {
    /** 全关键字 walk 监听器映射键。 */
    public static const ALL_KEYWORD: String = "jsonschemavalidator.AllKeywordWalkListener"

    /** $ref 预加载的最大嵌套深度默认值。 */
    public static const DEFAULT_PRELOAD_JSON_SCHEMA_REF_MAX_NESTING_DEPTH: Int64 = 40

    /** uniqueItems 校验的数组元素数上限默认值。 */
    public static const DEFAULT_UNIQUE_ITEMS_MAX_ELEMENTS: Int64 = 10000

    /** $ref 求值链深度上限默认值（与实例嵌套深度上限一致）。 */
    public static const DEFAULT_REF_EVALUATION_DEPTH_LIMIT: Int64 = 1000

    /** OpenAPI 3 discriminator 相关默认值。 */
    public static const DEFAULT_OPENAPI3_DISCRIMINATOR_FAIL_FAST: Bool = true
    public static const DEFAULT_OPENAPI3_DISCRIMINATOR_LOOKUP_FAIL_FAST: Bool = true
    public static const DEFAULT_OPENAPI3_DISCRIMINATOR_LOOKUP_FAIL_FAST_STRICT: Bool = false
    public static const DEFAULT_OPENAPI3_DISCRIMINATOR_LOOKUP_FAIL_FAST_STRICT_STRICT: Bool = false
    public static const DEFAULT_OPENAPI3_DISCRIMINATOR_LOOKUP_FAIL_FAST_STRICT_STRICT_STRICT: Bool = false
}
```

```cangjie
// —— 基础与错误消息 ——
public func getErrorMessageKeyword(): ?String    // "message"，None 表示未设置
public func getMessageSource(): MessageSource    // 消息来源
public func getStrictness(): HashMap<String, Bool>
public func isStrict(keyword: String): Bool                    // 按名称查询严格模式
public func isStrict(keyword: String, defaultValue: Bool): Bool // 查询严格模式（带默认值）
public func getPathType(): PathType              // 路径风格
public func isFailFast(): Bool

// —— 格式与类型 ——
public func isFormatAssertionsEnabled(): Bool    // 是否显式开启格式断言
public func getFormatAssertionsEnabled(): ?Bool  // None 表示遵循草案默认
public func isNullableKeywordEnabled(): Bool
public func isLosslessNarrowing(): Bool
public func isTypeLoose(): Bool

// —— OpenAPI 3 discriminator ——
public func isOpenApi3DiscriminatorFailFast(): Bool
public func isOpenApi3DiscriminatorLookupFailFast(): Bool
public func isOpenApi3DiscriminatorLookupFailFastStrict(): Bool
public func isOpenApi3DiscriminatorLookupFailFastStrictStrict(): Bool
public func isOpenApi3DiscriminatorLookupFailFastStrictStrictStrict(): Bool
public func isDiscriminatorKeywordEnabled(): Bool

// —— schema 加载与缓存 ——
public func isPreloadJsonSchemas(): Bool
public func getPreloadJsonSchemaRefMaxNestingDepth(): Int64
public func isCacheRefs(): Bool
public func getSchemaIdValidator(): ?JsonSchemaIdValidator
public func getUniqueItemsMaxElements(): Int64   // uniqueItems 校验的数组元素数上限
public func getRefEvaluationDepthLimit(): Int64  // $ref 求值链深度上限

// —— 访问模式与跨草案 ——
public func isReadOnly(): Bool
public func isWriteOnly(): Bool
public func isCrossDraftValidation(): Bool

// —— 默认值与执行配置 ——
public func getApplyDefaultsStrategy(): ApplyDefaultsStrategy
public func getExecutionConfig(): ExecutionConfig
```

#### 1.10.3 配置属性说明

`SchemaValidatorsConfig` 通过 `SchemaValidatorsConfig.builder()` 构建，默认值如下（源自 Builder 初始化）。默认值速查另见 [4 默认清单](#4-默认清单)。

##### 1.10.3.1 基础与错误消息

| 属性 | 类型 | 默认值 | 说明 |
|---|---|---|---|
| errorMessageKeyword | `String` | `"message"` | 错误消息对象中表示消息文本的字段名 |
| messageSource | `MessageSource` | `DefaultMessageSource.getInstance()` | 错误消息来源（默认内置消息；可自定义） |
| strictness | `HashMap<String, Bool>` | 空 Map | 按名称开启严格模式集合 |
| pathType | `PathType` | `PathType.JsonPointer` | 错误消息中实例路径风格：`JsonPointer` / `JsonPath` / `UriReference` |

##### 1.10.3.2 校验行为

| 属性 | 类型 | 默认值 | 说明 |
|---|---|---|---|
| failFast | `Bool` | `false` | 首个校验失败即终止 |
| typeLoose | `Bool` | `false` | 宽松类型匹配（如 `"5"` 视为整数） |
| losslessNarrowing | `Bool` | `false` | 无损收窄数值类型后再校验 |
| nullableKeywordEnabled | `Bool` | `true` | 启用 OpenAPI 风格 `nullable` 关键字 |
| discriminatorKeywordEnabled | `Bool` | `false` | 启用 OpenAPI 3 `discriminator` 关键字 |

##### 1.10.3.3 格式断言

| 属性 | 类型 | 默认值 | 说明 |
|---|---|---|---|
| formatAssertionsEnabled | `?Bool` | `None` | 显式开启/关闭 `format` 断言；`None` 时遵循草案默认（2020-12 需显式开启） |

##### 1.10.3.4 访问模式与跨草案校验

| 属性 | 类型 | 默认值 | 说明 |
|---|---|---|---|
| readOnly | `Bool` | `false` | `readOnly: true` 的属性出现在写实例中时报错 |
| writeOnly | `Bool` | `false` | `writeOnly: true` 的属性出现在读实例中时报错 |
| crossDraftValidation | `Bool` | `false` | 允许跨草案版本引用校验 |

##### 1.10.3.5 默认值应用（applyDefaults）

| 属性 | 类型 | 默认值 | 说明 |
|---|---|---|---|
| applyDefaultsStrategy | `ApplyDefaultsStrategy` | `ApplyDefaultsStrategy.EMPTY_APPLY_DEFAULTS_STRATEGY` | 三元组 `(applyPropertyDefaults, applyPropertyDefaultsIfNull, applyArrayDefaults)`；经 `walk` 过程把 schema 默认值写回数据；`applyPropertyDefaultsIfNull=true` 要求 `applyPropertyDefaults=true`，否则抛 `IllegalArgumentException` |

##### 1.10.3.6 OpenAPI 3 discriminator（fail-fast 细分）

| 属性 | 类型 | 默认值 | 说明 |
|---|---|---|---|
| openApi3DiscriminatorFailFast | `Bool` | `true`（常量） | discriminator 校验 fail-fast |
| openApi3DiscriminatorLookupFailFast | `Bool` | `true`（常量） | discriminator 查找 fail-fast |
| openApi3DiscriminatorLookupFailFastStrict | `Bool` | `false`（常量） | 严格查找 fail-fast |
| openApi3DiscriminatorLookupFailFastStrictStrict | `Bool` | `false`（常量） | 更严格查找 fail-fast |
| openApi3DiscriminatorLookupFailFastStrictStrictStrict | `Bool` | `false`（常量） | 最严格查找 fail-fast |

##### 1.10.3.7 schema 加载、缓存与执行配置

| 属性 | 类型 | 默认值 | 说明 |
|---|---|---|---|
| preloadJsonSchemas | `Bool` | `true` | 预加载 `$ref` 指向的 schema |
| preloadJsonSchemaRefMaxNestingDepth | `Int64` | `40`（常量） | 预加载最大嵌套深度 |
| cacheRefs | `Bool` | `true` | 缓存 `$ref` 解析结果 |
| schemaIdValidator | `?JsonSchemaIdValidator` | `None` | `$id` 合法性校验器 |
| uniqueItemsMaxElements | `Int64` | `10000`（常量 `DEFAULT_UNIQUE_ITEMS_MAX_ELEMENTS`） | `uniqueItems` 校验的数组元素数上限，超出时抛 `JsonSchemaException` 而不是扫描 |
| refEvaluationDepthLimit | `Int64` | `1000`（常量 `DEFAULT_REF_EVALUATION_DEPTH_LIMIT`） | $ref 求值链深度上限；真环按 (schemaLocation, instanceLocation) 配对判定（`Circular $ref`），非环超长链超出时抛 `JsonSchemaException` |
| executionConfig | `ExecutionConfig` | `ExecutionConfig()` | 执行配置（fail-fast、注解收集、调试等，可被 ExecutionContext 覆盖） |

##### 1.10.3.8 walk 监听器

| 属性 | 类型 | 默认值 | 说明 |
|---|---|---|---|
| itemWalkListeners | `ArrayList<JsonSchemaWalkListener>` | 空列表 | 数组项遍历回调 |
| propertyWalkListeners | `ArrayList<JsonSchemaWalkListener>` | 空列表 | 对象属性遍历回调 |
| keywordWalkListenersMap | `HashMap<String, List<JsonSchemaWalkListener>>` | 空 Map | 按关键字注册的遍历回调（`ALL_KEYWORD` 匹配全部） |
| walkListeners | `HashMap<String, ArrayList<JsonSchemaWalkListener>>` | 空 Map | 关键字 → 监听器列表视图 |
| itemWalkListenerRunner / propertyWalkListenerRunner / keywordWalkListenerRunner | `WalkListenerRunner` | `Default*WalkListenerRunner` | 监听器运行器（Builder 仅支持替换 property / keyword 两类） |

#### 1.10.4 配置方法 —— walk 监听器与运行器（7 个方法）

```cangjie
public func getArrayItemWalkListeners(): List<JsonSchemaWalkListener>
public func getKeywordWalkListenersMap(): HashMap<String, List<JsonSchemaWalkListener>>
public func getWalkListeners(): HashMap<String, ArrayList<JsonSchemaWalkListener>>
public func getWalkListeners(keyword: String): ArrayList<JsonSchemaWalkListener>
public func getItemWalkListenerRunner(): WalkListenerRunner
public func getPropertyWalkListenerRunner(): WalkListenerRunner
public func getKeywordWalkListenerRunner(): WalkListenerRunner
```

#### 1.10.5 比较运算符（2 个运算符）

```cangjie
public operator func ==(other: SchemaValidatorsConfig): Bool
public operator func !=(other: SchemaValidatorsConfig): Bool
```

## 2 异常类

### 2.1 异常层次

| 异常类 | 继承自 | 触发场景 |
|--------|--------|----------|
| JsonSchemaException | Exception | schema 处理过程错误（输入 JSON 非法、实例嵌套深度超限等） |
| InvalidSchemaException | JsonSchemaException | schema 本身非法（如 `$id` 校验失败、无效构造） |
| InvalidSchemaRefException | InvalidSchemaException | 引用的 schema 非法 |
| FailFastAssertionException | Exception | fail-fast 断言中断；用于流程控制，会在 validate 内部被捕获并转为输出结果 |

### 2.2 JsonSchemaException

处理 JsonSchema 过程中出错时抛出的基础异常类。

```cangjie
/**
 * Represents an error when processing the JsonSchema.
 *
 * 可由校验消息构造（异常消息取 message.getMessage()），也可由文本直接构造。
 */
public open class JsonSchemaException <: Exception {
    /** 由校验消息构造。 */
    public init(validationMessage: ValidationMessage)

    /** 由文本消息构造。 */
    public init(message: String)

    /** 获取携带的校验消息（以文本构造时返回 None）。 */
    public func getValidationMessage(): Option<ValidationMessage>

    /** 以单元素集合形式获取校验消息（无消息时返回空集合）。 */
    public func getValidationMessages(): HashSet<ValidationMessage>
}
```

### 2.3 InvalidSchemaException

使用非法 schema 时抛出的异常。

```cangjie
/**
 * Thrown when an invalid schema is used.
 */
public open class InvalidSchemaException <: JsonSchemaException {
    public init(message: ValidationMessage)
}
```

### 2.4 InvalidSchemaRefException

使用非法 schema 引用时抛出的异常。

```cangjie
/**
 * Thrown when an invalid schema ref is used.
 */
public class InvalidSchemaRefException <: InvalidSchemaException {
    public init(message: ValidationMessage)
}
```

### 2.5 FailFastAssertionException

fail-fast 断言中断时抛出的异常。它不继承 `JsonSchemaException`：仅用于流程控制，预期在特定位置被捕获；`JsonSchema` 的 validate 方法会在内部捕获它并把携带的消息传给输出格式化器（见示例 5.8）。

```cangjie
/**
 * Thrown when an assertion happens and the evaluation can fail fast.
 *
 * This doesn't extend off JsonSchemaException as it is used for flow control
 * and is intended to be caught in a specific place.
 */
public class FailFastAssertionException <: Exception {
    /** 由校验消息构造。 */
    public init(validationMessage: ValidationMessage)

    /** 获取携带的校验消息。 */
    public func getValidationMessage(): ValidationMessage

    /** 以单元素集合形式获取校验消息。 */
    public func getValidationMessages(): HashSet<ValidationMessage>
}
```

## 3 辅助类

除核心类与异常类外，库还提供位置与版本标识、输出格式、执行上下文、加载/映射器、各类构建器与引用持有者等辅助类型。

### 3.1 JsonSchema

schema 模型类，提供校验（validate）、遍历（walk）、配置切换与 schema 信息导航能力。

```cangjie
/**
 * JsonSchema 模型与校验/遍历入口类
 *
 * validate 校验数据并返回消息集合；walk 遍历数据实例并回调监听器；
 * withConfig 切换校验配置；导航方法支持子 schema 定位与引用解析。
 */
public class JsonSchema <: BaseJsonValidator & ToString {
    public func validate(jsonString: String): Set<ValidationMessage>
    public func validate(jsonValue: JsonValue): Set<ValidationMessage>
    public func validate(input: String, inputFormat: InputFormat): Set<ValidationMessage>
    public func walk(node: JsonValue, validate: Bool): ValidationResult
    public func withConfig(config: SchemaValidatorsConfig): JsonSchema
    public func initializeValidators(): Unit
    // 全部成员见下文各分组
}
```

**构造函数（3 个重载）**

构造函数主要供组件内部使用；应用代码通常经 `JsonSchemaFactory.getSchema(...)` 获得 schema 实例。

```cangjie
/**
 * 标准构造：按校验上下文、位置、评估路径与 schema 节点构造，
 * 并解析 $id（$id 非法时按配置的 SchemaIdValidator 抛出 InvalidSchemaException）。
 */
public init(
    validationContext: ValidationContext,
    schemaLocation: SchemaLocation,
    evaluationPath: JsonNodePath,
    schemaNode: JsonValue,
    parentSchema: ?JsonSchema,
    suppressSubSchemaRetrieval: Bool
)
```

```cangjie
/**
 * 关键字子 schema 构造：由关键字（如 additionalProperties）构造其值对应的子 schema。
 */
public init(
    schemaLocation: SchemaLocation,
    evaluationPath: JsonNodePath,
    schemaNode: JsonValue,
    parentSchema: ?JsonSchema,
    errorMessageType: ErrorMessageType,
    keyword: Keyword,
    validationContext: ValidationContext
)
```

```cangjie
/**
 * 完整状态构造：显式指定校验器列表、递归锚点、类型校验器等全部内部状态，
 * 用于 schema 复制等场景；evaluationParentSchema 为空时抛出 Exception
 * （即 withConfig 对根 schema 的已知限制根源）。
 */
public init(
    validators: Array<JsonValidator>,
    validatorsLoaded: Bool,
    recursiveAnchor: Bool,
    typeValidator: ?TypeValidator,
    id: ?String,
    suppressSubSchemaRetrieval: Bool,
    schemaNode: JsonValue,
    validationContext: ValidationContext,
    errorMessageType: ErrorMessageType,
    errorMessageKeyword: ?String,
    keyword: ?Keyword,
    parentSchema: ?JsonSchema,
    schemaLocation: SchemaLocation,
    evaluationPath: JsonNodePath,
    evaluationParentSchema: ?JsonSchema,
    errorMessage: ?Map<String, String>
)
```

**validate —— 基本校验（5 个重载）**

校验数据并返回全部校验失败消息。

```cangjie
/** 校验 JSON 字符串；格式非法时抛出 JsonSchemaException。 */
public func validate(jsonString: String): Set<ValidationMessage>
```

```cangjie
/** 校验 JsonValue 数据实例。 */
public func validate(jsonValue: JsonValue): Set<ValidationMessage>
```

```cangjie
/** 按 inputFormat 解析输入并校验（InputFormat.JSON / InputFormat.YAML）。 */
public func validate(input: String, inputFormat: InputFormat): Set<ValidationMessage>
```

```cangjie
/** 按 inputFormat 解析输入并校验，执行前经 executionCustomizer 定制上下文。 */
public func validate(
    input: String,
    inputFormat: InputFormat,
    executionCustomizer: (ExecutionContext) -> Unit
): Set<ValidationMessage>
```

```cangjie
/**
 * 核心递归校验入口：在 instanceLocation 位置、以 rootNode 为根，
 * 用给定执行上下文校验 jsonNode，消息累积至执行上下文（无返回值）。
 */
public func validate(
    executionContext: ExecutionContext,
    jsonNode: JsonValue,
    rootNode: JsonValue,
    instanceLocation: JsonNodePath
): Unit
```

**validate —— 输出格式版（6 个重载）**

通过 `OutputFormat<T>`（BOOLEAN / FLAG / LIST / HIERARCHICAL / RESULT / 自定义，见 [3.6 OutputFormat 接口](#36-outputformat-接口)）自定义返回结果形态。

```cangjie
/** 校验并以 outputFormat 指定的形态返回结果。 */
public func validate<T>(jsonValue: JsonValue, outputFormat: OutputFormat<T>): T

/** 同上，并允许通过 executionContextCustomizer 回调定制 ExecutionContext。 */
public func validate<T>(
    jsonValue: JsonValue,
    outputFormat: OutputFormat<T>,
    executionContextCustomizer: ?((ExecutionContext, ValidationContext) -> Unit)
): T

/** 解析字符串输入（inputFormat）后校验并格式化输出。 */
public func validate<T>(input: String, inputFormat: InputFormat, outputFormat: OutputFormat<T>): T

/** 解析字符串输入、格式化输出，并以简化回调定制执行上下文。 */
public func validate<T>(
    input: String,
    inputFormat: InputFormat,
    outputFormat: OutputFormat<T>,
    executionCustomizer: (ExecutionContext) -> Unit
): T

/** 校验指定根数据并以 outputFormat 返回，经回调定制执行上下文。 */
public func validate<T>(
    rootNode: JsonValue,
    format: OutputFormat<T>,
    executionContextCustomizer: (ExecutionContext, ValidationContext) -> Unit
): T

/** 在执行上下文中校验 jsonNode 并格式化输出，可定制上下文。 */
public func validate<T>(
    executionContext: ExecutionContext,
    jsonNode: JsonValue,
    outputFormat: OutputFormat<T>,
    executionContextCustomizer: ?((ExecutionContext, ValidationContext) -> Unit)
): T
```

**walk —— 数据遍历（15 个重载）**

深度遍历 schema 与数据实例（回调 `JsonSchemaWalkListener`），可选执行校验；用于默认值应用、注解收集等场景。

**基本遍历（2 个重载）**

```cangjie
/**
 * 遍历数据实例；validate 为 true 时同时执行校验。
 * 返回 ValidationResult（消息 + 执行上下文）。
 */
public func walk(node: JsonValue, validate: Bool): ValidationResult

/** 遍历数据实例并以 outputFormat 返回结果。 */
public func walk<T>(node: JsonValue, outputFormat: OutputFormat<T>, validate: Bool): T
```

**携带执行上下文遍历（5 个重载）**

```cangjie
/** 携带执行上下文遍历。 */
public func walk(executionContext: ExecutionContext, node: JsonValue, validate: Bool): ValidationResult

/** 携带执行上下文遍历，并以回调定制上下文。 */
public func walk(
    executionContext: ExecutionContext,
    node: JsonValue,
    validate: Bool,
    executionCustomizer: ?((ExecutionContext, ValidationContext) -> Unit)
): ValidationResult

/** 携带执行上下文遍历，并以简化回调定制上下文。 */
public func walk(
    executionContext: ExecutionContext,
    node: JsonValue,
    validate: Bool,
    executionCustomizer: (ExecutionContext) -> Unit
): ValidationResult

/** 携带执行上下文遍历并格式化输出，可定制上下文。 */
public func walk<T>(
    executionContext: ExecutionContext,
    node: JsonValue,
    outputFormat: OutputFormat<T>,
    validate: Bool,
    executionCustomizer: ?((ExecutionContext, ValidationContext) -> Unit)
): T

/** 携带执行上下文遍历、格式化输出，并以简化回调定制上下文。 */
public func walk<T>(
    executionContext: ExecutionContext,
    node: JsonValue,
    outputFormat: OutputFormat<T>,
    validate: Bool,
    executionCustomizer: (ExecutionContext) -> Unit
): T
```

**字符串输入遍历（7 个重载）**

```cangjie
/** 按 inputFormat 解析字符串后遍历。 */
public func walk(input: String, inputFormat: InputFormat, validate: Bool): ValidationResult

/** 解析字符串后遍历，并以回调定制上下文。 */
public func walk(
    input: String,
    inputFormat: InputFormat,
    validate: Bool,
    executionCustomizer: ?((ExecutionContext, ValidationContext) -> Unit)
): ValidationResult

/** 解析字符串后遍历，并以简化回调定制上下文。 */
public func walk(
    input: String,
    inputFormat: InputFormat,
    validate: Bool,
    executionCustomizer: (ExecutionContext) -> Unit
): ValidationResult

/** 携带执行上下文、解析字符串输入后遍历。 */
public func walk(executionContext: ExecutionContext, input: String, inputFormat: InputFormat, validate: Bool): ValidationResult

/** 携带执行上下文、解析字符串输入后遍历，并以回调定制上下文。 */
public func walk(
    executionContext: ExecutionContext,
    input: String,
    inputFormat: InputFormat,
    validate: Bool,
    executionCustomizer: ?((ExecutionContext, ValidationContext) -> Unit)
): ValidationResult

/** 携带执行上下文、解析字符串输入后遍历并格式化输出。 */
public func walk<T>(
    executionContext: ExecutionContext,
    input: String,
    inputFormat: InputFormat,
    outputFormat: OutputFormat<T>,
    validate: Bool
): T

/** 携带执行上下文、解析字符串输入、格式化输出，并以回调定制上下文。 */
public func walk<T>(
    executionContext: ExecutionContext,
    input: String,
    inputFormat: InputFormat,
    outputFormat: OutputFormat<T>,
    validate: Bool,
    executionCustomizer: ?((ExecutionContext, ValidationContext) -> Unit)
): T
```

**子树遍历（1 个重载）**

```cangjie
/** 自指定实例位置起对子树执行遍历校验，消息累积至执行上下文（无返回值）。 */
public func walk(
    executionContext: ExecutionContext,
    node: JsonValue,
    rootNode: JsonValue,
    instanceLocation: JsonNodePath,
    shouldValidateSchema: Bool
): Unit
```

**walkAtNode —— 从指定节点遍历**

从指定节点/位置开始遍历（配合 `validate(executionContext, ...)` 做子树级处理）。

```cangjie
/** 在 instanceLocation 处从 node 开始遍历；validate 为 false 时仅遍历回调、不执行校验。 */
public func walkAtNode(
    executionContext: ExecutionContext,
    node: JsonValue,
    rootNode: JsonValue,
    instanceLocation: JsonNodePath,
    validate: Bool
): ValidationResult
```

**withConfig / createExecutionContext / initializeValidators（3 个方法）**

```cangjie
/**
 * 返回应用了 config 的新 JsonSchema（推荐用此方法切换配置，
 * 而不是用新配置重新加载 schema）。
 */
public func withConfig(config: SchemaValidatorsConfig): JsonSchema

/** 创建 ExecutionContext，执行配置从校验上下文复制。 */
public func createExecutionContext(): ExecutionContext

/** 立即初始化各校验器内部的 JsonSchema（预热 $ref，避免首次校验开销）。 */
public func initializeValidators(): Unit
```

> **已知限制**：当前版本对通过 `getSchema(...)` 加载的根 schema 调用 `withConfig`
> 会抛出 `EvaluationParentSchema cannot be null`（内部要求 `evaluationParentSchema`
> 非空，见上文构造函数（完整状态构造））。切换配置请改用 `getSchema(schemaText, config)` 重新加载。

**schema 信息与导航（11 个方法）**

```cangjie
/** 获取 schema 的 $id。 */
public func getId(): ?String
/** 获取 schema 位置。 */
public func getSchemaLocation(): SchemaLocation
/** 是否为 schema 资源根（文档根或子 schema 资源根）。 */
public func isSchemaResourceRoot(): Bool
/** 是否具有递归锚点（$recursiveAnchor）。 */
public func isRecursiveAnchor(): Bool
/** 以当前 schema 为模板、以给定父 schema 与引用路径创建 schema。 */
public func fromRef(refEvaluationParentSchema: JsonSchema, refEvaluationPath: JsonNodePath): JsonSchema
/** 查找当前 schema 资源的根。 */
public func findSchemaResourceRoot(): JsonSchema
/** 按 JSON 指针片段获取子 schema。 */
public func getSubSchema(fragment: JsonNodePath): ?JsonSchema
/** 按片段获取被引用的 schema。 */
public func getRefSchema(fragment: JsonNodePath): JsonSchema
/** 获取本 schema 的校验器列表。 */
public func getValidators(): Array<JsonValidator>
/** 获取类型校验器。 */
public func getTypeValidator(): Option<TypeValidator>
/** 返回 schema 的字符串表示。 */
public func toString(): String
```

### 3.2 ValidationMessage

单条校验失败消息，携带类型、错误码、路径、位置、属性、参数与消息文本等完整诊断信息；不可变值对象，实现 `ToString & Hashable & Equatable & Serializable`。

**构造**

```cangjie
public class ValidationMessage <: ToString & Hashable & Equatable<ValidationMessage>
    & Serializable<ValidationMessage> {
    public init(
        messageType: ?String,           // 校验器类型，如 "required"、"type"
        code: ?String,                  // 错误码
        evaluationPath: ?JsonNodePath,  // schema 评估路径
        schemaLocation: ?SchemaLocation,// schema 位置
        instanceLocation: ?JsonNodePath,// 数据实例位置
        property: ?String,              // 属性名（如适用）
        arguments: ?Array<ToString>,    // 消息参数
        messageKey: ?String,            // 消息键
        messageSupplier: ?() -> String, // 惰性消息构造
        instanceNode: ?JsonValue,       // 出错的实例节点
        schemaNode: ?JsonValue          // 相关的 schema 节点
    )
}
```

**属性访问（10 个方法）**

```cangjie
public func getType(): ?String                  // 校验器类型
public func getCode(): ?String                  // 错误码
public func getEvaluationPath(): ?JsonNodePath  // schema 评估路径
public func getSchemaLocation(): ?SchemaLocation// schema 位置
public func getInstanceLocation(): ?JsonNodePath// 实例位置
public func getProperty(): ?String              // 属性名
public func getArguments(): ?Array<ToString>    // 消息参数
public func getMessageKey(): ?String            // 消息键
public func getInstanceNode(): ?JsonValue       // 实例节点
public func getSchemaNode(): ?JsonValue         // schema 节点
```

**消息工具（2 个方法）**

```cangjie
/** 完整格式化消息（含路径上下文），用于展示。 */
public func getMessage(): String

/** 仅错误描述本身（不含路径前缀），用于自定义格式化。 */
public func getError(): String
```

**比较、序列化与反序列化（4 个成员）**

```cangjie
public func toString(): String                                  // 等价 getMessage()
public func hashCode(): Int64
public operator func ==(other: ValidationMessage): Bool         // 按字段相等比较
public func serialize(): DataModel                              // 序列化（Serializable）

/** 从 DataModel 反序列化。 */
public static func deserialize(dataModel: DataModel): ValidationMessage
```

### 3.3 SchemaLocation

schema 在（IRI, JSON 指针）二维空间中的位置标识，不可变，实现 `Hashable & Equatable & ToString`。

```cangjie
public class SchemaLocation <: Hashable & Equatable<SchemaLocation> & ToString {
    /** 文档根位置（空 IRI + 空指针）。 */
    public static let DOCUMENT: SchemaLocation

    public init(absoluteIri: AbsoluteIri, jsonPointer: JsonNodePath)

    /** 由 IRI 与指针片段构造。 */
    public static func of(iri: String, pointer: String): SchemaLocation

    /** 由带或不带 #fragment 的 IRI 字符串构造。 */
    public static func of(iriWithFragment: String): SchemaLocation
}
```

```cangjie
public func getAbsoluteIri(): AbsoluteIri   // 绝对 IRI 部分
public func getJsonPointer(): JsonNodePath  // 指针片段
public func getFragment(): String           // "#/..." 片段
public func toString(): String
public func append(segment: FCMPString): SchemaLocation  // 追加属性段
public func append(index: Int64): SchemaLocation         // 追加数组下标段
public func parent(): SchemaLocation                     // 父位置
public func hashCode(): Int64
public func resolve(absoluteIriReferenceOrFragment: String): SchemaLocation // 解析 $ref
// 另有静态方法：resolveStatic(schemaLocation, absoluteIriReferenceOrFragment): String
```

### 3.4 VersionFlag

支持的 JSON Schema 版本标识。

```cangjie
public enum VersionFlag {
    | V4 | V6 | V7 | V201909 | V202012

    /** 获取版本标识字符串。 */
    public func getId(): String

    /** 获取版本数值。 */
    public func getVersionFlagValue(): Int64

    /** 由 $schema 标识字符串反查版本（未知返回 None）。 */
    public static func fromId(id: String): Option<VersionFlag>
}
```

> 各枚举值与 `$schema` 标识的对应关系见 [4 默认清单](#4-默认清单)。

### 3.5 InputFormat

输入数据格式。

| 枚举值 | 说明 |
|---|---|
| `JSON` | JSON 数据格式（完整支持）。 |
| `YAML` | YAML 数据格式。仓颉 STDX 暂未提供 YAML 解析，**当前尚未支持**，此处仅预留枚举值。 |

```cangjie
public enum InputFormat {
    | JSON
    | YAML
}
```

### 3.6 OutputFormat 接口

校验结果的格式化契约：`customize` 在校验前定制执行上下文（默认空实现，ValidationContext 仅供只读参考）；`format` 将结果格式化为 `T`。

```cangjie
public interface OutputFormat<T> {
    /** 校验前定制执行上下文；validationContext 为共享对象，仅供只读参考。 */
    func customize(executionContext: ExecutionContext, validationContext: ValidationContext): Unit

    /** 将校验结果格式化为 T。 */
    func format(
        jsonSchema: JsonSchema,
        validationMessages: Set<ValidationMessage>,
        executionContext: ExecutionContext,
        validationContext: ValidationContext
    ): T
}
```

### 3.7 输出格式实现类与 OutputFormats

库内置 6 个实现，预置常量经 `OutputFormats` 访问；自定义输出格式可实现 `OutputFormat<T>` 接口（见 3.5）。

| 类 | `OutputFormats` 常量 | 结果类型 | 行为 |
|---|---|---|---|
| `DefaultOutputFormat` | `DEFAULT` | `Set<ValidationMessage>` | 原样返回消息，关闭注解收集以提升性能 |
| `BooleanOutputFormat` | `BOOLEAN` | `Bool` | 无错误返回 `true`，否则 `false` |
| `FlagOutputFormat` | `FLAG` | `OutputFlag` | 返回 `VALID` / `INVALID` 标记 |
| `ListOutputFormat` | `LIST` | `OutputUnit` | 扁平错误列表（OpenAPI output: list） |
| `HierarchicalOutputFormat` | `HIERARCHICAL` | `OutputUnit` | 嵌套树状结构（OpenAPI output: hierarchical） |
| `ResultOutputFormat` | `RESULT` | `ValidationResult` | 消息 + 执行上下文 + 收集器上下文 |

```cangjie
// LIST / HIERARCHICAL 支持自定义断言错误映射
public init()                                                    // 默认构造
public init(assertionMapper: (ValidationMessage) -> AssertionErrorValue)
```

预置输出格式常量集合：

```cangjie
public class OutputFormats {
    public static let DEFAULT: DefaultOutputFormat
    public static let BOOLEAN: BooleanOutputFormat
    public static let FLAG: FlagOutputFormat
    public static let LIST: ListOutputFormat
    public static let HIERARCHICAL: HierarchicalOutputFormat
    public static let RESULT: ResultOutputFormat
}
```

### 3.8 OutputUnit 与 OutputFlag

OpenAPI 风格输出单元与校验标记。`OutputUnit` 字段：valid、instanceLocation、evaluationPath、schemaLocation、errors、annotations、droppedAnnotations、details（嵌套单元）。

```cangjie
public class OutputUnit <: ToString & Hashable & Equatable<OutputUnit>
    & Serializable<OutputUnit> {
    public func isValid(): Bool
    public func setValid(valid: Bool): Unit
    public func getInstanceLocation(): ?String
    public func setInstanceLocation(instanceLocation: ?String): Unit
    public func getEvaluationPath(): ?String
    public func setEvaluationPath(evaluationPath: String): Unit
    public func getSchemaLocation(): ?String
    public func setSchemaLocation(schemaLocation: ?String): Unit
    public func getErrors(): ?HashMap<String, AssertionErrorValue>
    public func setErrors(errors: HashMap<String, AssertionErrorValue>): Unit
    public func getAnnotations(): ?HashMap<String, JsonNodeAnnotationValue>
    public func setAnnotations(annotations: HashMap<String, JsonNodeAnnotationValue>): Unit
    public func getDroppedAnnotations(): ?HashMap<String, JsonNodeAnnotationValue>
    public func setDroppedAnnotations(droppedAnnotations: HashMap<String, JsonNodeAnnotationValue>): Unit
    public func getDetails(): ?ArrayList<OutputUnit>
    public func setDetails(details: ArrayList<OutputUnit>): Unit
    public operator func ==(other: OutputUnit): Bool
    public func hashCode(): Int64
    public func serialize(): DataModel
    /** 从 DataModel 反序列化。 */
    public static func deserialize(dataModel: DataModel): OutputUnit
    public func toString(): String
}

public class OutputFlag <: ToString & Hashable & Equatable<OutputFlag> {
    public init(valid: Bool)   // VALID / INVALID
    public func isValid(): Bool
}
```

### 3.9 ValidationResult

校验/遍历结果聚合：消息集合、执行上下文与收集器上下文。

```cangjie
public class ValidationResult {
    public init(validationMessages: Set<ValidationMessage>, executionContext: ExecutionContext)

    public func getValidationMessages(): Set<ValidationMessage>
    public func getExecutionContext(): ExecutionContext
    public func getCollectorContext(): CollectorContext
}
```

### 3.10 ExecutionContext

单次校验/遍历的执行状态：校验结果、注解、收集器上下文、执行配置与 discriminator 上下文。

```cangjie
public class ExecutionContext {
    // —— 构造（4 个重载）——
    public init()
    public init(collectorContext: CollectorContext)
    public init(executionConfig: ExecutionConfig)
    public init(executionConfig: ExecutionConfig, collectorContext: ?CollectorContext)

    // —— 结果与注解访问 ——
    public func getAnnotations(): JsonNodeAnnotations  // 校验期间收集的注解
    public func getResults(): JsonNodeResults          // 实例级校验结果
    public func getValidationErrors(): Set<ValidationMessage> // 累积的错误消息
    public func hasErrors(): Bool
    public func hasNoErrors(): Bool

    // —— 配置、收集器与状态管理 ——
    public func getExecutionConfig(): ExecutionConfig
    public func setExecutionConfig(executionConfig: ExecutionConfig): Unit
    public func getCollectorContext(): CollectorContext
    public func setCollectorContext(collectorContext: CollectorContext): Unit
    public func restoreState(executionContext: ExecutionContext): Unit // 恢复另一上下文状态
    public func copy(): ExecutionContext                                // 深拷贝当前上下文
    public func resetFrom(source: ExecutionContext): Unit               // 从源上下文重置
    public func enterRefEvaluation(chainKey: String): Bool              // 进入一层 $ref 评估；chainKey 已在求值链上（真环）返回 true
    public func leaveRefEvaluation(chainKey: String): Unit              // 退出一层 $ref 评估
    public func getRefEvaluationDepth(): Int64                          // 当前 $ref 评估深度

    // —— fail-fast 与 discriminator 上下文 ——
    public func isFailFast(): Bool
    public func setFailFast(failFast: Bool): Unit   // 首个错误即终止（执行期开关）
    public func getCurrentDiscriminatorContext(): ?DiscriminatorContext
    public func enterDiscriminatorContext(ctx: DiscriminatorContext, instanceLocation: JsonNodePath): Unit
    public func leaveDiscriminatorContextImmediately(instanceLocation: JsonNodePath): Unit
}
```

### 3.11 SchemaLoader 与 SchemaLoaders

自定义 schema 加载器：按 IRI 返回惰性输入流工厂；返回 `None` 表示无法处理该 URI（交给下一个加载器）。

```cangjie
/** 惰性输入流工厂：调用时才产生 InputStream。 */
type InputStreamSource = () -> InputStream

public interface SchemaLoader {
    /** 按 IRI 加载；返回 None 表示不处理该 URI。 */
    func loadSchema(uri: AbsoluteIri): ?InputStreamSource
}
```

`SchemaLoader` 有序列表，`getSchema(schemaUri)` 按 URI 加载时依次尝试；支持在 Builder 中直接注册内存内 schema 文本。

```cangjie
public class SchemaLoaders {
    public init()
    public func add(loader: SchemaLoader): Unit
    public func getAt(index: Int): ?SchemaLoader
    public func removeAt(index: Int): ?SchemaLoader
    public func clear(): Unit
    public func size(): Int
    public func getLoaders(): List<SchemaLoader>
    public func toString(): String
    public static func builder(): SchemaLoadersBuilder
}
```

### 3.12 SchemaMapper 与 SchemaMappers

URI 映射器：在加载前把 schema URI（含 `$id`/`$ref` 目标）规范化或重定向到实际可加载地址。

```cangjie
public interface SchemaMapper {
    /** 将 uri 映射为实际加载地址。 */
    func map(uri: String): String
}
```

`SchemaMapper` 有序列表，按注册顺序依次映射。

```cangjie
public class SchemaMappers {
    public init()
    public func add(mapper: SchemaMapper): Unit
    public func getAt(index: Int): ?SchemaMapper
    public func removeAt(index: Int): ?SchemaMapper
    public func clear(): Unit
    public func size(): Int
    public func getMappers(): List<SchemaMapper>
    public func isEmpty(): Bool
    public func toString(): String
    public static func builder(): SchemaMappersBuilder
}
```

### 3.13 JsonSchemaFactoryBuilder

工厂构建器（由 `JsonSchemaFactory.builder()` 或 `getInstance(versionFlag, builderCustomizer)` 获得），链式配置加载器、映射器、方言与缓存后 `build()` 出厂。

```cangjie
/** 自定义 JSON 解析器（JSON 文本 -> JsonValue）。 */
public func jsonNodeReader(jsonNodeReader: JsonNodeReader): JsonSchemaFactoryBuilder

/** 注册自定义 SchemaLoader 构建器。 */
public func schemaLoaders(builder: SchemaLoadersBuilder): JsonSchemaFactoryBuilder

/** 注册自定义 SchemaMapper 构建器。 */
public func schemaMappers(builder: SchemaMappersBuilder): JsonSchemaFactoryBuilder
```

/** 未指定 $schema 时使用的默认方言 IRI。 */
public func defaultMetaSchemaIri(defaultMetaSchemaIri: String): JsonSchemaFactoryBuilder

/** 设置 meta-schema 工厂。 */
public func metaSchemaFactory(jsonMetaSchemaFactory: JsonMetaSchemaFactory): JsonSchemaFactoryBuilder

/** 注册单个/一组自定义 meta-schema（扩展关键字、词汇表）。 */
public func metaSchema(jsonMetaSchema: JsonMetaSchema): JsonSchemaFactoryBuilder
public func metaSchemas(jsonMetaSchemas: Collection<JsonMetaSchema>): JsonSchemaFactoryBuilder

/** 开启 schema 缓存（默认开启）。 */
public func enableSchemaCache(enableSchemaCache: Bool): JsonSchemaFactoryBuilder

/** 构建 JsonSchemaFactory。 */
public func build(): JsonSchemaFactory
```

### 3.14 SchemaValidatorsConfigBuilder

校验配置构建器，链式设置后 `build()` 出不可变 `SchemaValidatorsConfig`（属性默认值见 [1.10.3 配置属性说明](#1103-配置属性说明) 与 [4 默认清单](#4-默认清单)）。

```cangjie
// 类未定义显式 init：全部字段有默认值，可无参构造，
// 通常经 SchemaValidatorsConfig.builder() 创建

// —— 基础与行为配置 ——
/** 设置错误消息关键字；传 None 表示禁用。 */
public func errorMessageKeyword(keyword: ?String): SchemaValidatorsConfigBuilder
public func messageSource(messageSource: MessageSource): SchemaValidatorsConfigBuilder
/** 按关键字设置严格模式（如 format 断言严格性）。 */
public func strict(keyword: String, strict: Bool): SchemaValidatorsConfigBuilder
public func pathType(pathType: PathType): SchemaValidatorsConfigBuilder
public func failFast(failFast: Bool): SchemaValidatorsConfigBuilder
public func formatAssertionsEnabled(enabled: ?Bool): SchemaValidatorsConfigBuilder
public func nullableKeywordEnabled(nullableKeywordEnabled: Bool): SchemaValidatorsConfigBuilder
public func losslessNarrowing(losslessNarrowing: Bool): SchemaValidatorsConfigBuilder
public func typeLoose(typeLoose: Bool): SchemaValidatorsConfigBuilder

// —— 加载、访问模式与高级配置 ——
public func preloadJsonSchemas(preloadJsonSchemas: Bool): SchemaValidatorsConfigBuilder
public func preloadJsonSchemaRefMaxNestingDepth(depth: Int64): SchemaValidatorsConfigBuilder
public func cacheRefs(cacheRefs: Bool): SchemaValidatorsConfigBuilder
public func schemaIdValidator(validator: ?JsonSchemaIdValidator): SchemaValidatorsConfigBuilder
public func readOnly(readOnly: Bool): SchemaValidatorsConfigBuilder
public func writeOnly(writeOnly: Bool): SchemaValidatorsConfigBuilder
public func crossDraftValidation(crossDraftValidation: Bool): SchemaValidatorsConfigBuilder
public func discriminatorKeywordEnabled(discriminatorKeywordEnabled: Bool): SchemaValidatorsConfigBuilder
public func applyDefaultsStrategy(strategy: ApplyDefaultsStrategy): SchemaValidatorsConfigBuilder
public func uniqueItemsMaxElements(max: Int64): SchemaValidatorsConfigBuilder
public func refEvaluationDepthLimit(limit: Int64): SchemaValidatorsConfigBuilder

// —— OpenAPI 3 discriminator 与执行配置 ——
public func openApi3DiscriminatorFailFast(failFast: Bool): SchemaValidatorsConfigBuilder
public func openApi3DiscriminatorLookupFailFast(failFast: Bool): SchemaValidatorsConfigBuilder
public func openApi3DiscriminatorLookupFailFastStrict(failFast: Bool): SchemaValidatorsConfigBuilder
public func openApi3DiscriminatorLookupFailFastStrictStrict(failFast: Bool): SchemaValidatorsConfigBuilder
public func openApi3DiscriminatorLookupFailFastStrictStrictStrict(failFast: Bool): SchemaValidatorsConfigBuilder
public func executionConfig(config: ExecutionConfig): SchemaValidatorsConfigBuilder

// —— walk 监听器、运行器与构建 ——
/** 注册关键字级 walk 监听器；keyword 传 SchemaValidatorsConfig.ALL_KEYWORD 可监听全部关键字。 */
public func walkListener(keyword: String, listener: JsonSchemaWalkListener): SchemaValidatorsConfigBuilder

/** 注册数组项/对象属性 walk 监听器。 */
public func itemWalkListener(listener: JsonSchemaWalkListener): SchemaValidatorsConfigBuilder
public func propertyWalkListener(listener: JsonSchemaWalkListener): SchemaValidatorsConfigBuilder

/** 设置关键字级 walk 监听器映射（HashMap<关键字, 监听器列表>）。 */
public func keywordWalkListener(keywordWalkListenersMap: HashMap<String, List<JsonSchemaWalkListener>>): SchemaValidatorsConfigBuilder

/** 为全部关键字注册 walk 监听器（等效 walkListener(ALL_KEYWORD, listener)）。 */
public func keywordWalkListener(listener: JsonSchemaWalkListener): SchemaValidatorsConfigBuilder

/** 为指定关键字注册 walk 监听器。 */
public func keywordWalkListener(keyword: String, listener: JsonSchemaWalkListener): SchemaValidatorsConfigBuilder

/** 替换监听器运行器（高级用法）。 */
public func propertyWalkListenerRunner(runner: WalkListenerRunner): SchemaValidatorsConfigBuilder
public func keywordWalkListenerRunner(runner: WalkListenerRunner): SchemaValidatorsConfigBuilder

/** 构建不可变 SchemaValidatorsConfig。 */
public func build(): SchemaValidatorsConfig
```

### 3.15 SchemaLoadersBuilder

```cangjie
public init()
public init(copy: SchemaLoadersBuilder)
public func withBuilder(builder: SchemaLoadersBuilder): SchemaLoadersBuilder // 复制另一构建器状态

/** 追加自定义 SchemaLoader。 */
public func add(schemaLoader: SchemaLoader): SchemaLoadersBuilder

/** 注册内存内 schema 文本：Map<IRI, 文本>。 */
public func schemas(schemas: Map<String, String>): SchemaLoadersBuilder

/** 回调式注册：(IRI) -> ?String，返回 None 表示不处理。 */
public func schemas(schemas: (String) -> ?String): SchemaLoadersBuilder

/** 两段式对象映射：IRI -> 中间对象 -> schema 文本（如反序列化 YAML/压缩包等）。 */
public func schemas<T>(
    mapIriToObject: (String) -> ?Any,
    mapObjectToData: (Any) -> String
): SchemaLoadersBuilder

public func build(): SchemaLoaders
```

```cangjie
let loaders = SchemaLoaders.builder()
    .add(customLoader)
    .schemas(schemaMap)
    .build()
```

### 3.16 SchemaMappersBuilder

```cangjie
public init()
public init(copy: SchemaMappersBuilder)
public func withBuilder(builder: SchemaMappersBuilder): SchemaMappersBuilder

/** 追加自定义 SchemaMapper。 */
public func add(schemaMapper: SchemaMapper): SchemaMappersBuilder

/** 前缀映射：将以 source 开头的 URI 重写为 replacement 开头。 */
public func mapPrefix(source: String, replacement: String): SchemaMappersBuilder

/** 全量映射：Map<源 URI, 目标 URI>。 */
public func mappings(mappings: Map<String, String>): SchemaMappersBuilder

/** 回调式映射：(URI) -> ?String，None 表示不处理。 */
public func mappings(mappings: (String) -> ?String): SchemaMappersBuilder

/** 带条件测试的回调式映射。 */
public func mappings(test: (String) -> Bool, mappings: (String) -> ?String): SchemaMappersBuilder

public func build(): SchemaMappers
```

### 3.17 ValidationMessageBuilder 与 ValidationMessageBuilderSupport

流式构造 `ValidationMessage`（`ValidationMessageBuilder` 继承泛型支持类，setter 全部返回自身类型）。

```cangjie
public class ValidationMessageBuilder <: ValidationMessageBuilderSupport<ValidationMessageBuilder> {
    public func self(): ValidationMessageBuilder
}

public abstract class ValidationMessageBuilderSupport<T> {
    public open func self(): T
    public func setType(mType: String): T
    public func setCode(code: String): T
    public func setInstanceLocation(instanceLocation: JsonNodePath): T
    public func setSchemaLocation(schemaLocation: SchemaLocation): T
    public func setEvaluationPath(evaluationPath: JsonNodePath): T
    public func setProperty(property: String): T
    public func setArguments(arguments: Array<ToString>): T
    public func setMessage(message: String): T
    public func setMessageSupplier(messageSupplier: () -> String): T
    public func setMessageFormatter(messageFormatter: ?MessageFormatter): T
    public func setMessageKey(messageKey: String): T
    public func setInstanceNode(instanceNode: JsonValue): T
    public func setSchemaNode(schemaNode: ?JsonValue): T
    public open func build(): ValidationMessage
}
```

```cangjie
let message = ValidationMessageBuilder()
    .setType("required").setCode("required")
    .setInstanceLocation(path).setSchemaLocation(location)
    .setMessage("'id' is a required property")
    .build()
```

### 3.18 JsonSchemaRef 与 CachedJsonSchemaRef

延迟引用 `JsonSchema` 的持有者（用于递归/循环引用）；`CachedJsonSchemaRef` 在其上增加一次性缓存。

```cangjie
public class JsonSchemaRef {
    public init(supplier: JsonSchemaRefSupplier)  // 供给函数：() -> ?JsonSchema
    public func getSchema(): ?JsonSchema          // 每次向供给函数取值
}

public class CachedJsonSchemaRef <: JsonSchemaRef {
    public init(supplier: JsonSchemaRefSupplier)
    public init(schemaRef: JsonSchemaRef)         // 包装现有引用
    public func getSchema(): ?JsonSchema          // 首次加载后缓存
}
```

### 3.19 版本注册组件：JsonSchemaVersion / JsonMetaSchema / JsonMetaSchemaFactory

版本体系由 `VersionFlag`（枚举）、`JsonSchemaVersion`（版本接口）、`JsonMetaSchema`（方言：关键字集、词汇表、`$id`/锚点读取）与 `JsonMetaSchemaFactory`（方言工厂）组成；内置 Draft 4/6/7/2019-09/2020-12 五套版本实现，可用 `JsonSchemaFactoryBuilder.metaSchema(...)` 注入自定义方言。

```cangjie
/** JSON Schema 版本接口：提供该版本的 meta-schema 实例。 */
public interface JsonSchemaVersion {
    func getInstance(): JsonMetaSchema
}

/** meta-schema（方言）：关键字集合、词汇表与 $id/锚点解析。 */
public class JsonMetaSchema <: ToString {
    public func getIdKeyword(): String
    public func readId(schemaNode: JsonValue): Option<String>
    public func readAnchor(schemaNode: JsonValue): Option<String>
    public func readDynamicAnchor(schemaNode: JsonValue): Option<String>
    public func getIri(): String
    public func getKeywords(): HashMap<String, Keyword>
    public func getVocabularies(): HashMap<String, Bool>
    public func getSpecification(): ?VersionFlag
    public func newValidator(validationContext: ValidationContext, schemaLocation: SchemaLocation,
        jsonNode: JsonValue, parentSchema: JsonSchema): JsonValidator
    // 另有：getIdKeywordWrapper(): FCMPString、toString()、hashCode()、==（静态成员见下）
}

/** meta-schema 工厂接口（可自定义并注入 JsonSchemaFactoryBuilder.metaSchemaFactory）。 */
public interface JsonMetaSchemaFactory {
    func getMetaSchema(iri: String, schemaFactory: JsonSchemaFactory,
        config: SchemaValidatorsConfig): JsonMetaSchema
}
/** 默认实现：DefaultJsonMetaSchemaFactory（内置五套草案方言）。 */
```

**JsonMetaSchema 静态成员**：内置五套草案方言可直接经静态工厂获取；自定义方言经构建器组装。

```cangjie
public class JsonMetaSchema <: ToString {
    /** $anchor 关键字包装键。 */
    public static let ANCHOR_WRAPPER: FCMPString
    /** $dynamicAnchor 关键字包装键。 */
    public static let DYNAMIC_ANCHOR_WRAPPER: FCMPString

    /** 获取内置 Draft 4 / 6 / 7 / 2019-09 / 2020-12 方言实例。 */
    public static func getV4(): JsonMetaSchema
    public static func getV6(): JsonMetaSchema
    public static func getV7(): JsonMetaSchema
    public static func getV201909(): JsonMetaSchema
    public static func getV202012(): JsonMetaSchema

    /** 创建方言构建器（方法见下 JsonMetaSchemaBuilder）。 */
    public static func builder(iri: String): JsonMetaSchemaBuilder
    public static func builder(iri: String, blueprint: JsonMetaSchema): JsonMetaSchemaBuilder
    public static func builder(blueprint: JsonMetaSchema): JsonMetaSchemaBuilder

    public operator func ==(another: JsonMetaSchema): Bool
    public func hashCode(): Int64
}
```

**JsonMetaSchemaBuilder**：方言构建器，经 `JsonMetaSchema.builder(...)` 获得，组装自定义关键字、词汇表与格式后 `build()` 出 `JsonMetaSchema`。

```cangjie
public class JsonMetaSchemaBuilder {
    /** 以方言 IRI 创建构建器。 */
    public init(iri: String)

    public func formatKeywordFactory(aformatKeywordFactory: ?FormatKeywordFactory): JsonMetaSchemaBuilder
    public func vocabularyFactory(avocabularyFactory: ?VocabularyFactory): JsonMetaSchemaBuilder
    public func unknownKeywordFactory(aunknownKeywordFactory: ?KeywordFactory): JsonMetaSchemaBuilder

    /** 经回调定制格式表（Map<格式名, Format>）。 */
    public func formats(customizer: (Map<String, Format>) -> Unit): JsonMetaSchemaBuilder
    /** 经回调定制关键字表（Map<关键字名, Keyword>）。 */
    public func keywords(customizer: (Map<String, Keyword>) -> Unit): JsonMetaSchemaBuilder

    public func keyword(akeyword: Keyword): JsonMetaSchemaBuilder
    public func keywords<K>(akeywords: Collection<K>): JsonMetaSchemaBuilder where K <: Keyword
    public func format(aformat: Format): JsonMetaSchemaBuilder
    public func formats<T>(aformats: Collection<T>): JsonMetaSchemaBuilder where T <: Format

    public func vocabulary(avocabulary: String): JsonMetaSchemaBuilder
    public func vocabulary(avocabulary: String, required: Bool): JsonMetaSchemaBuilder
    public func vocabularies(vocabularies: Map<String, Bool>): JsonMetaSchemaBuilder
    public func vocabularies(acustomizer: (Map<String, Bool>) -> Unit): JsonMetaSchemaBuilder

    public func specification(aspecification: ?VersionFlag): JsonMetaSchemaBuilder
    public func idKeyword(aidKeyword: String): JsonMetaSchemaBuilder
    public func build(): JsonMetaSchema
    // 另有别名词法：addKeyword / addKeywords<T> / addFormat / addFormats<T>
}
```

## 4 默认清单

以下清单与库内置默认值一一对应，供快速查阅。

**配置属性默认值**

`SchemaValidatorsConfig` 各属性默认值速查（完整说明见 [1.10.3 配置属性说明](#1103-配置属性说明)）。

| 属性 | 默认值 |
|---|---|
| errorMessageKeyword | `"message"` |
| messageSource | `DefaultMessageSource.getInstance()` |
| strictness | 空 Map |
| pathType | `PathType.JsonPointer` |
| failFast | `false` |
| typeLoose | `false` |
| losslessNarrowing | `false` |
| nullableKeywordEnabled | `true` |
| discriminatorKeywordEnabled | `false` |
| formatAssertionsEnabled | `None`（遵循草案默认，2020-12 需显式开启） |
| readOnly / writeOnly | `false` |
| crossDraftValidation | `false` |
| applyDefaultsStrategy | `ApplyDefaultsStrategy.EMPTY_APPLY_DEFAULTS_STRATEGY` |
| openApi3DiscriminatorFailFast / openApi3DiscriminatorLookupFailFast | `true`（常量） |
| openApi3DiscriminatorLookupFailFastStrict / ...StrictStrict / ...StrictStrictStrict | `false`（常量） |
| preloadJsonSchemas | `true` |
| preloadJsonSchemaRefMaxNestingDepth | `40`（常量 `DEFAULT_PRELOAD_JSON_SCHEMA_REF_MAX_NESTING_DEPTH`） |
| cacheRefs | `true` |
| schemaIdValidator | `None` |
| uniqueItemsMaxElements | `10000`（常量 `DEFAULT_UNIQUE_ITEMS_MAX_ELEMENTS`） |
| refEvaluationDepthLimit | `1000`（常量 `DEFAULT_REF_EVALUATION_DEPTH_LIMIT`） |
| executionConfig | `ExecutionConfig()` |
| itemWalkListeners / propertyWalkListeners | 空列表 |
| keywordWalkListenersMap / walkListeners | 空 Map |
| itemWalkListenerRunner / propertyWalkListenerRunner / keywordWalkListenerRunner | `Default*WalkListenerRunner`（Builder 可替换 property / keyword 两类） |

**版本与 $schema 映射**

| 枚举值 | 版本 | `$schema` 标识 |
|---|---|---|
| `V4` | Draft 4 | `http://json-schema.org/draft-04/schema#` |
| `V6` | Draft 6 | `http://json-schema.org/draft-06/schema#` |
| `V7` | Draft 7 | `http://json-schema.org/draft-07/schema#` |
| `V201909` | 2019-09 | `https://json-schema.org/draft/2019-09/schema` |
| `V202012` | 2020-12 | `https://json-schema.org/draft/2020-12/schema` |

**内置 meta-schema URI（SchemaId 常量）**

内置方言 URI 注册表 `SchemaId`，与 `JsonSchemaFactory.normalizeMetaSchemaUri` 配套使用：

```cangjie
public class SchemaId {
    public static const V4: String = "http://json-schema.org/draft-04/schema#"
    public static const V6: String = "http://json-schema.org/draft-06/schema#"
    public static const V7: String = "http://json-schema.org/draft-07/schema#"
    public static const V201909: String = "https://json-schema.org/draft/2019-09/schema"
    public static const V202012: String = "https://json-schema.org/draft/2020-12/schema"
    public static const OPENAPI_3_0: String = "https://spec.openapis.org/oas/3.0/dialect"
    public static const OPENAPI_3_1: String = "https://spec.openapis.org/oas/3.1/dialect/base"
}
```

## 5 示例

以下示例中的 `JsonValue` 来自 STDX 的 `encoding.json` 包（仓库测试中使用本地垫片 `stdxlocal.encoding.json.JsonValue`，对外使用标准 `import encoding.json.*`）。

### 5.1 基本校验（最小可用）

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
            println("错误: ${message.getError()}")
            println("位置: ${message.getInstanceLocation()?.toString() ?? ''}")
        }
    }
    return 0
}
// 输出: 错误: must have a minimum value of 0
// 位置: /age
```

### 5.2 版本选择与 $schema 反查

```cangjie
import jsonschemavalidator.*

main(): Int64 {
    // 直接指定版本常量（V4 / V6 / V7 / V201909 / V202012）
    let factory202012 = JsonSchemaFactory.getInstance(VersionFlag.V202012)
    let factory7 = JsonSchemaFactory.getInstance(VersionFlag.V7)

    // 版本仅作为默认方言：schema 内显式声明 $schema 时优先生效
    let schema = factory202012.getSchema(
        """
            {"$schema": "https://json-schema.org/draft/2020-12/schema", "type": "string"}
            """)

    // 由 $schema 标识字符串反查版本
    match (VersionFlag.fromId("https://json-schema.org/draft/2020-12/schema")) {
        case Some(flag) => println("版本: ${flag.getId()}")   // 输出: 版本: https://json-schema.org/draft/2020-12/schema
        case None => println("未知版本")
    }

    // 以现有工厂为蓝本派生新工厂（例如追加自定义 meta-schema 后重建）
    let derived = JsonSchemaFactory.builder(factory7).build()
    println("派生工厂创建成功")
    return 0
}
```

### 5.3 SchemaLocation 加载与自定义 SchemaLoader

```cangjie
import jsonschemavalidator.*
import std.collection.*

main(): Int64 {
    let userSchema = """
        {"type": "object", "properties": {"id": {"type": "string"}}}
        """

    // 通过 Builder 注册内存内 schema 文本（Map<IRI, 文本>）；工厂 Builder 消费 SchemaLoadersBuilder
    let loaders = SchemaLoaders.builder()
        .schemas(HashMap<String, String>([
            ("https://example.com/schemas/user.json", userSchema)
        ]))

    // getInstance 的 builderCustomizer 回调注入 loaders
    let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012,
        { builder: JsonSchemaFactoryBuilder => builder.schemaLoaders(loaders) })

    // 按 URI 加载（推荐方式）
    let schema = factory.getSchema(SchemaLocation.of("https://example.com/schemas/user.json"))
    println(schema.validate("""
        {"id": "a1"}
        """).size)   // 输出: 0
    return 0
}
```

### 5.4 URI 重定向（SchemaMappers）

```cangjie
import jsonschemavalidator.*
import std.collection.*

main(): Int64 {
    let schemaText = """
        {"type": "object", "properties": {"name": {"type": "string"}}}
        """

    // 注册内存内 schema 文本，使示例可独立运行（工厂 Builder 消费 SchemaLoadersBuilder）
    let loaders = SchemaLoaders.builder()
        .schemas(HashMap<String, String>([
            ("https://example.com/schemas/main.json", schemaText)
        ]))

    // 将旧域名前缀重定向到新地址；也可用 .add(SchemaMapper) 完全自定义
    // （工厂 Builder 消费 Builder 类型，无需先 build）
    let mappers = SchemaMappers.builder()
        .mapPrefix("http://old.example.com/schemas/", "https://example.com/schemas/")

    let factory = JsonSchemaFactory.getInstance(VersionFlag.V7,
        { builder: JsonSchemaFactoryBuilder =>
            builder.schemaLoaders(loaders).schemaMappers(mappers) })

    // $ref / $id 指向 http://old.example.com/schemas/... 时会先经 mapper 重写，再经 loader 加载
    let schema = factory.getSchema(SchemaLocation.of("https://example.com/schemas/main.json"))
    println(schema.validate("""
        {"name": "a"}
        """).size)   // 输出: 0
    return 0
}
```

### 5.5 格式断言（format）

```cangjie
import jsonschemavalidator.*

main(): Int64 {
    // 2020-12 中 format 默认仅是注解；显式开启断言
    let config = SchemaValidatorsConfig.builder()
        .formatAssertionsEnabled(true)
        .build()

    let schema = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        .getSchema("""
            {"type": "string", "format": "email"}
            """, config)

    let messages = schema.validate("\"not-an-email\"")
    for (message in messages) { println(message.getError()) }
    // 消息文案以消息源为准
    // 输出: must be a valid RFC 5321 Mailbox
    return 0
}
```

### 5.6 自定义路径类型（PathType）

```cangjie
import jsonschemavalidator.*

main(): Int64 {
    // 错误消息中的实例路径风格：JsonPointer（默认）、JsonPath、UriReference
    let config = SchemaValidatorsConfig.builder()
        .pathType(PathType.JsonPath)
        .build()

    let schema = JsonSchemaFactory.getInstance(VersionFlag.V7)
        .getSchema("""
            {"type": "object", "properties": {"a": {"type": "integer"}}}
            """, config)

    let messages = schema.validate("""
        {"a": "x"}
        """)
    for (message in messages) { println(message.getInstanceLocation()) }
    // JsonPath 风格输出: $['a']   （JsonPointer 风格则为: $.a）
    return 0
}
```

### 5.7 应用默认值（ApplyDefaultsStrategy）

```cangjie
import jsonschemavalidator.*
import stdxlocal.encoding.json.*

main(): Int64 {
    let config = SchemaValidatorsConfig.builder()
        // (应用属性默认值, null 值也填充, 应用数组默认值)
        .applyDefaultsStrategy(ApplyDefaultsStrategy(true, true, false))
        .build()

    let schema = JsonSchemaFactory.getInstance(VersionFlag.V7).getSchema(
        """
        {
            "type": "object",
            "properties": {"limit": {"type": "integer", "default": 10}}
        }""", config)

    // 默认值经 walk 过程写回实例
    let node = JsonValue.fromStr("""
        {}
        """)
    let result = schema.walk(node, true)
    println(result.getValidationMessages().size)   // 输出: 0
    return 0
}
```

### 5.8 fail-fast 与 ExecutionContext

```cangjie
import jsonschemavalidator.*
import std.collection.*
import stdxlocal.encoding.json.*

main(): Int64 {
    let schemaText = """
        {"type": "object", "minProperties": 2, "required": ["id"]}
        """

    // 方式一：配置级 fail-fast（构建 schema 时指定配置）
    let strictConfig = SchemaValidatorsConfig.builder().failFast(true).build()
    let strictSchema = JsonSchemaFactory.getInstance(VersionFlag.V7)
        .getSchema(schemaText, strictConfig)

    // 方式二：执行级 fail-fast（单次校验生效），经 executionCustomizer 定制上下文
    let data = JsonValue.fromStr("""
        {"x": "not-an-integer"}
        """)
    let messages = strictSchema.validate<Set<ValidationMessage>>(data,
        OutputFormats.DEFAULT,
        { context: ExecutionContext, _ => context.setFailFast(true) })

    println(messages.size <= 1)   // fail-fast 下错误数不超过 1
    return 0
}
```

### 5.9 输出格式（BOOLEAN / FLAG / LIST / HIERARCHICAL / RESULT）

```cangjie
import jsonschemavalidator.*
import jsonschemavalidator.output.OutputFlag
import stdxlocal.encoding.json.*

main(): Int64 {
    let schema = JsonSchemaFactory.getInstance(VersionFlag.V7)
        .getSchema("""
            {"type": "object", "required": ["id"]}
            """)
    let data = JsonValue.fromStr("""
        {"name": "n"}
        """)

    let valid = schema.validate<Bool>(data, OutputFormats.BOOLEAN)
    println(valid)   // 输出: false

    let flag = schema.validate<OutputFlag>(data, OutputFormats.FLAG)
    println(flag.isValid())   // 输出: false

    // LIST：扁平 OpenAPI output unit；HIERARCHICAL：嵌套树
    let unit = schema.validate<OutputUnit>(data, OutputFormats.LIST)
    println(unit.isValid())   // 输出: false

    // RESULT：消息 + 执行上下文
    let result = schema.validate<ValidationResult>(data, OutputFormats.RESULT)
    println(result.getValidationMessages().size > 0)   // 输出: true
    return 0
}
```

### 5.10 walk 遍历与监听器

```cangjie
import jsonschemavalidator.*
import jsonschemavalidator.walk.WalkFlow
import std.collection.*

// 实现 JsonSchemaWalkListener：遍历到 properties 时打印属性名
class LoggingPropertyListener <: JsonSchemaWalkListener {
    public func onWalkStart(walkEvent: WalkEvent): WalkFlow {
        // 可通过 walkEvent 获取关键字、节点、路径等信息
        println("onWalkStart")
        return WalkFlow.CONTINUE   // 返回 WalkFlow.SKIP 可跳过当前子树
    }
    public func onWalkEnd(walkEvent: WalkEvent, validationMessages: Set<ValidationMessage>): Unit {
        // 回调结束；validationMessages 为该节点校验结果（如开启校验）
    }
}

main(): Int64 {
    let config = SchemaValidatorsConfig.builder()
        .propertyWalkListener(LoggingPropertyListener())
        .walkListener(SchemaValidatorsConfig.ALL_KEYWORD, LoggingPropertyListener())
        .build()

    let schema = JsonSchemaFactory.getInstance(VersionFlag.V7)
        .getSchema("""
            {"type": "object", "properties": {"a": {"type": "string"}}}
            """, config)

    let result = schema.walk("""
        {"a": "x"}
        """, InputFormat.JSON, true)
    println(result.getValidationMessages().size)   // 输出: 0
    return 0
}
```
