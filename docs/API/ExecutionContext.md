# ExecutionContext

`ExecutionContext` is the context for validation execution, providing configuration options.

This class stores the execution context for validation runs including configuration settings, collector context, and validation results. It provides access to execution configuration and manages validation state.

## Constructors

### `init()`

```cangjie
public init()
```

Creates an execution context with default configuration.

### `init(collectorContext: CollectorContext)`

```cangjie
public init(collectorContext: CollectorContext)
```

Creates an execution context with a collector context.

**Parameters:**
- `collectorContext: CollectorContext` - the collector context to use

### `init(executionConfig: ExecutionConfig)`

```cangjie
public init(executionConfig: ExecutionConfig)
```

Creates an execution context with an execution configuration.

**Parameters:**
- `executionConfig: ExecutionConfig` - the execution configuration to use

### `init(executionConfig: ExecutionConfig, collectorContext: ?CollectorContext)`

```cangjie
public init(executionConfig: ExecutionConfig, collectorContext: ?CollectorContext)
```

Creates an execution context with execution configuration and optional collector context.

**Parameters:**
- `executionConfig: ExecutionConfig` - the execution configuration to use
- `collectorContext: ?CollectorContext` - the collector context to use, or None for default

## Configuration Methods

### `getExecutionConfig(): ExecutionConfig`

Gets the execution configuration.

**Returns:**
- `ExecutionConfig` - the execution configuration

### `setExecutionConfig(executionConfig: ExecutionConfig): Unit`

Sets the execution configuration.

**Parameters:**
- `executionConfig: ExecutionConfig` - the execution configuration to set

## Collector Context Methods

### `getCollectorContext(): CollectorContext`

Gets the collector context.

**Returns:**
- `CollectorContext` - the collector context, creating a new one if none exists

### `setCollectorContext(collectorContext: CollectorContext): Unit`

Sets the collector context.

**Parameters:**
- `collectorContext: CollectorContext` - the collector context to set

## Annotations and Results

### `getAnnotations(): JsonNodeAnnotations`

Gets the JSON node annotations.

**Returns:**
- `JsonNodeAnnotations` - the JSON node annotations, creating new ones if none exist

### `getResults(): JsonNodeResults`

Gets the JSON node results.

**Returns:**
- `JsonNodeResults` - the JSON node results, creating new ones if none exist

## Fail-Fast Control

### `isFailFast(): Bool`

Determines if the validator should immediately throw a fail fast exception if an error has occurred.

**Returns:**
- `Bool` - true if fail fast is enabled, false otherwise

### `setFailFast(failFast: Bool): Unit`

Sets if the validator should immediately throw a fail fast exception if an error has occurred.

**Parameters:**
- `failFast: Bool` - true to enable fail fast, false to disable

## Discriminator Context Management

### `getCurrentDiscriminatorContext(): ?DiscriminatorContext`

Gets the current discriminator context from the stack.

**Returns:**
- `?DiscriminatorContext` - the current discriminator context, or None if stack is empty

### `enterDiscriminatorContext(ctx: DiscriminatorContext, _: JsonNodePath): Unit`

Enters a new discriminator context by pushing it onto the stack.

**Parameters:**
- `ctx: DiscriminatorContext` - the discriminator context to enter
- `_: JsonNodePath` - the JSON node path (unused parameter)

### `leaveDiscriminatorContextImmediately(_: JsonNodePath): Unit`

Leaves the current discriminator context by popping it from the stack.

**Parameters:**
- `_: JsonNodePath` - the JSON node path (unused parameter)

## Implementation Details

### Lazy Initialization

ExecutionContext uses lazy initialization for several components:
- **CollectorContext**: Created when first accessed if not provided during construction
- **JsonNodeAnnotations**: Created when first accessed if not set
- **JsonNodeResults**: Created when first accessed if not set
- **FailFast Setting**: Determined from ExecutionConfig when first checked

### State Management

The execution context maintains various types of state during validation:
- **Configuration State**: ExecutionConfig settings that control validation behavior
- **Collection State**: CollectorContext for gathering validation information
- **Annotation State**: JsonNodeAnnotations for schema annotations
- **Result State**: JsonNodeResults for validation outcomes
- **Discriminator State**: Stack-based context management for OpenAPI discriminators

### Discriminator Context Stack

The discriminator context management uses a stack-based approach:
- **Stack Creation**: Discriminator stack is created on first use
- **Context Nesting**: Supports nested discriminator contexts
- **Automatic Cleanup**: Contexts are removed when leaving scope

### Thread Safety

ExecutionContext instances are not thread-safe and should not be shared between concurrent validation operations. Each validation run should use its own ExecutionContext instance.

### Performance Considerations

- **Lazy Initialization**: Reduces memory overhead when components are not needed
- **Optional Components**: Only creates contexts and collections when required
- **Stack Management**: Efficient stack operations for discriminator context nesting

## See Also

- [`JsonSchema`](JsonSchema.md) - for schema validation that uses execution context
- [`SchemaValidatorsConfig`](SchemaValidatorsConfig.md) - for broader validation configuration
- `CollectorContext` - for validation information collection
- `JsonNodeAnnotations` - for schema annotation handling
- `JsonNodeResults` - for validation result management
- `DiscriminatorContext` - for OpenAPI discriminator handling
