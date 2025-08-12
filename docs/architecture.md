# Architecture Overview

## Table of Contents

- [Introduction](#introduction)
- [Scope and Goals](#scope-and-goals)
- [High-Level Architecture](#high-level-architecture)
- [Core Abstractions](#core-abstractions)
  - [Versioning and Meta-Schema](#versioning-and-meta-schema)
  - [Schema Factory](#schema-factory)
  - [Schema Loading and Mapping](#schema-loading-and-mapping)
  - [Schema Model](#schema-model)
  - [Validation Pipeline and Keyword Evaluators](#validation-pipeline-and-keyword-evaluators)
  - [Reference Resolution](#reference-resolution)
  - [Diagnostics and Output](#diagnostics-and-output)
- [Caching and Performance](#caching-and-performance)
- [Extensibility](#extensibility)
- [Error Handling and Robustness](#error-handling-and-robustness)
- [Recommended Usage Patterns](#recommended-usage-patterns)

# Introduction

This document provides a concise, high-level description of the architecture of the JSON Schema Validator library. It focuses on core components, execution flow, reference resolution, configuration, and extensibility. The guide is written to assist engineers integrating or extending the validator.

## Scope and Goals

The validator implements standards-driven validation of JSON documents against JSON Schema specifications.
The current implementation supports the following drafts:

- Draft 4
- Draft 6
- Draft 7
- Draft 2019-09
- Draft 2020-12

The design emphasizes:

- Correctness and draft conformance
- Clear diagnostics via structured messages and configurable output
- Predictable performance through schema caching, lazy/eager initialization, and fail-fast execution
- Extensibility for custom keywords, vocabularies, formats, loaders, and mappers

## High-Level Architecture

At a high level, the validator comprises:

- Schema creation and configuration (factory, meta-schema, versioning)
- Schema retrieval and mapping (loaders and mappers)
- Schema model (JsonSchema) and keyword validators
- Validation execution (contexts, walkers, result collection)
- Diagnostics and output formatting

The components interact in a pipeline: schemas are created by the factory using loaders/mappers and meta-schemas; validation executes keyword validators against input, producing messages formatted by the selected output format.

## Core Abstractions

### Versioning and Meta-Schema

- VersionFlag enumerates supported drafts. Selecting a VersionFlag configures a default dialect for schema creation when a schema does not explicitly declare $schema.
- JsonMetaSchema encodes the meta-schema: its IRI, id keyword (e.g., \$id), the supported keyword set, vocabularies, and optional specification (VersionFlag). It is responsible for creating keyword validators and reading dialect-specific fields (e.g., id, \$anchor, \$dynamicAnchor).
- JsonMetaSchemaBuilder builds meta-schema instances, supporting:
  - Vocabulary composition (e.g., core, applicator, validation, unevaluated, format)
  - Custom keyword and format factories
  - Unknown keyword handling via factories

### Schema Factory

- JsonSchemaFactory is the primary entry point to create JsonSchema instances from:
  - SchemaLocation (recommended)
  - Strings or input streams (discouraged if no base IRI is available)
  - Parsed JsonValue
- Responsibilities include:
  - Maintaining a meta-schema registry and default dialect
  - Building the SchemaLoader from SchemaLoaders and SchemaMappers
  - Reading/parsing schema content
  - Creating ValidationContext per schema
  - Caching JsonSchema instances by SchemaLocation (configurable)
  - Optional preloading of validators to eagerly resolve $ref

### Schema Loading and Mapping

- SchemaLoaders is a composite of SchemaLoader instances. It determines how raw schema bytes are obtained (e.g., via in-memory maps, custom sources). SchemaLoadersBuilder provides fluent configuration, including:
  - Map-based lookup by IRI
  - Function-based mapping (IRI → object → schema data)
  - Custom loader insertion
- SchemaMappers composes SchemaMapper implementations that influence how absolute IRIs resolve to retrieval IRIs. SchemaMappersBuilder configures mapping rules. Together, loaders and mappers allow decoupling schema identity ($id) from retrieval location.

### Schema Model

- JsonSchema represents a schema node and encapsulates:
  - The resolved SchemaLocation (absolute IRI + JSON Pointer or anchor)
  - The evaluation path (JsonNodePath) used to order validators and report locations
  - A ValidationContext that holds meta-schema, factory, configuration, and shared reference/state maps
  - Lazily constructed keyword validators (sorted deterministically)
  - Resource indexing: ids, anchors, dynamic anchors
- JsonSchema supports creating schema variants for sub-schemas and references while preserving lexical context (important for base IRI resolution and id scoping).

### Validation Pipeline and Keyword Evaluators

- Keyword validators are created via the meta-schema and ValidationContext. The set of validators depends on the active dialect and configured vocabularies.
- Execution proceeds by iterating validators, collecting validation messages, and recording annotations and results via the ExecutionContext.
- For older drafts, \$ref may inhibit sibling keyword evaluation (spec behavior). The implementation accounts for that by pruning the validator list in those dialects.
- The library supports both “validate” (assertions only) and “walk” (schema traversal with listeners and optional validation), with pluggable OutputFormat for results.

### Reference Resolution

- $ref uses RefValidator, which resolves to:
  - Local JSON Pointer fragments within the current schema resource
  - Anchors (including fragments in earlier drafts where anchor-like semantics were overloaded)
  - External resources via loader/mapper resolution
- $dynamicRef uses DynamicRefValidator, which resolves using dynamic anchor stacks across evaluation parents, per 2020-12 semantics.
- Resolution uses SchemaLocation utilities to compose absolute IRIs and fragments, and caches schema resources and sub-schema references in the ValidationContext.
- Cycles are handled conservatively; preload performs bounded traversal (depth-limited) and checks for circular dependencies.
Note: Cangjie currently provides no standard mechanism to reference resources embedded in the binary (analogy to the Java classpath resources). The validator does not support classpath-like resource loading.

### Diagnostics and Output

- ValidationMessage conveys structured diagnostics (code, type, instance location, schema location, evaluation path, arguments).
- OutputFormat abstracts result rendering; the model can produce default message sets or custom formats by injecting an OutputFormat implementation.

## Caching and Performance

Schema caching: JsonSchemaFactory optionally caches schemas by SchemaLocation. Cached instances may be reused with different configurations via JsonSchema.withConfig, which creates a view with a new ValidationContext while reusing underlying state.
Fail-fast: ExecutionContext supports early termination on first error, reducing worst-case cost.

## Extensibility

- Keywords and vocabularies:
  - Custom keywords and formats can be registered via JsonMetaSchemaBuilder (keywords, formats, factories).
  - Unknown keyword handling can be delegated to custom factories; required vocabularies can abort processing if unknown.
- Loaders and mappers: custom SchemaLoader and SchemaMapper implementations can be added via respective builders to accommodate non-standard retrieval or mapping needs (e.g., in-memory registries, protocol adapters).
- Output: implement custom OutputFormat to tailor result rendering and reporting.

## Error Handling and Robustness

- Invalid schemas and unresolved references are reported via structured exceptions (e.g., InvalidSchemaException, InvalidSchemaRefException) with ValidationMessage payloads for precise location and cause.
- Meta-schema normalization ensures common $schema URIs map to known dialects even when provided in legacy forms.

## Recommended Usage Patterns

- Prefer loading by SchemaLocation with appropriately configured SchemaMappers and SchemaLoaders to ensure correct base IRI resolution and robust $ref handling.
- Cache JsonSchema instances for reuse. For deterministic startup checks, call initializeValidators to eagerly resolve references.
- Configure ExecutionConfig according to environment (e.g., enable format assertions in development, fail-fast in performance-sensitive pipelines).
