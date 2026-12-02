package jsonschemavalidator

/*
 * Compile-time-closed dispatch entries for the built-in validators.
 *
 * JsonSchema.validate walks its validators array through the JsonValidator
 * interface, which on the Cangjie runtime means an MTable lookup per call
 * (flame-graph cluster GetMTable+GetMethodOuterTI, ~42-46% CPU; see
 * benchmarks-scale report ch.5). Packing the concrete type into an enum
 * payload and matching over it turns the hot loop into a static jump table
 * with direct calls (measured 15 -> 3 ns/call in
 * benchmarks-scale/dispatch-minimal, on par with Java itable dispatch).
 *
 * Built-in validators get a dedicated enum member; anything else (user
 * validators registered through Keyword/JsonMetaSchemaBuilder) falls back
 * to the kCustom member and keeps the original interface dispatch --
 * the public extension mechanism stays fully functional, custom paths
 * simply do not get the fast path.
 *
 * Member names use a k prefix so they never collide with identifiers in
 * other files of this package (enum constructors are unqualified in the
 * package scope).
 *
 * Keep this list in sync with the validator classes: adding a built-in
 * validator requires a matching member here plus a branch in
 * toValidatorEntry below (compile-time exhaustiveness of match in
 * JsonSchema.validate will flag missing branches).
 */

enum ValidatorEntry {
    | kType(TypeValidator)
    | kUnionType(UnionTypeValidator)
    | kProperties(PropertiesValidator)
    | kPatternProperties(PatternPropertiesValidator)
    | kAdditionalProperties(AdditionalPropertiesValidator)
    | kUnevaluatedProperties(UnevaluatedPropertiesValidator)
    | kAllOf(AllOfValidator)
    | kAnyOf(AnyOfValidator)
    | kOneOf(OneOfValidator)
    | kNot(NotValidator)
    | kIf(IfValidator)
    | kRef(RefValidator)
    | kDynamicRef(DynamicRefValidator)
    | kRecursiveRef(RecursiveRefValidator)
    | kEnum(EnumValidator)
    | kConst(ConstValidator)
    | kMinimum(MinimumValidator)
    | kMaximum(MaximumValidator)
    | kExclusiveMinimum(ExclusiveMinimumValidator)
    | kExclusiveMaximum(ExclusiveMaximumValidator)
    | kMultipleOf(MultipleOfValidator)
    | kItems(ItemsValidator)
    | kItems202012(ItemsValidator202012)
    | kPrefixItems(PrefixItemsValidator)
    | kUnevaluatedItems(UnevaluatedItemsValidator)
    | kContains(ContainsValidator)
    | kMinContains(MinContainsValidator)
    | kMinItems(MinItemsValidator)
    | kMaxItems(MaxItemsValidator)
    | kUniqueItems(UniqueItemsValidator)
    | kMinLength(MinLengthValidator)
    | kMaxLength(MaxLengthValidator)
    | kPattern(PatternValidator)
    | kRequired(RequiredValidator)
    | kDependentRequired(DependentRequired)
    | kDependentSchemas(DependentSchemas)
    | kDependencies(DependenciesValidator)
    | kPropertyNames(PropertyNamesValidator)
    | kMinProperties(MinPropertiesValidator)
    | kMaxProperties(MaxPropertiesValidator)
    | kFormat(FormatValidator)
    | kReadOnly(ReadOnlyValidator)
    | kWriteOnly(WriteOnlyValidator)
    | kNotAllowed(NotAllowedValidator)
    | kDiscriminator(DiscriminatorValidator)
    | kContentMediaType(ContentMediaTypeValidator)
    | kContentEncoding(ContentEncodingValidator)
    | kTrue(TrueValidator)
    | kFalse(FalseValidator)
    | kNonValidationKeyword(NonValidationKeywordValidator)
    | kAnnotationKeyword(AnnotationKeywordValidator)
    | kCustom(JsonValidator)
}

/*
 * Wraps a validator into its dispatch entry. Called once per validator at
 * schema-parse time (not on the hot path), so the branch order does not
 * matter for performance.
 */
func toValidatorEntry(v: JsonValidator): ValidatorEntry {
    let optkType = v as TypeValidator
    if (let Some(tv) <- optkType) {
        return ValidatorEntry.kType(tv)
    }
    let optkUnionType = v as UnionTypeValidator
    if (let Some(tv) <- optkUnionType) {
        return ValidatorEntry.kUnionType(tv)
    }
    let optkProperties = v as PropertiesValidator
    if (let Some(tv) <- optkProperties) {
        return ValidatorEntry.kProperties(tv)
    }
    let optkPatternProperties = v as PatternPropertiesValidator
    if (let Some(tv) <- optkPatternProperties) {
        return ValidatorEntry.kPatternProperties(tv)
    }
    let optkAdditionalProperties = v as AdditionalPropertiesValidator
    if (let Some(tv) <- optkAdditionalProperties) {
        return ValidatorEntry.kAdditionalProperties(tv)
    }
    let optkUnevaluatedProperties = v as UnevaluatedPropertiesValidator
    if (let Some(tv) <- optkUnevaluatedProperties) {
        return ValidatorEntry.kUnevaluatedProperties(tv)
    }
    let optkAllOf = v as AllOfValidator
    if (let Some(tv) <- optkAllOf) {
        return ValidatorEntry.kAllOf(tv)
    }
    let optkAnyOf = v as AnyOfValidator
    if (let Some(tv) <- optkAnyOf) {
        return ValidatorEntry.kAnyOf(tv)
    }
    let optkOneOf = v as OneOfValidator
    if (let Some(tv) <- optkOneOf) {
        return ValidatorEntry.kOneOf(tv)
    }
    let optkNot = v as NotValidator
    if (let Some(tv) <- optkNot) {
        return ValidatorEntry.kNot(tv)
    }
    let optkIf = v as IfValidator
    if (let Some(tv) <- optkIf) {
        return ValidatorEntry.kIf(tv)
    }
    let optkRef = v as RefValidator
    if (let Some(tv) <- optkRef) {
        return ValidatorEntry.kRef(tv)
    }
    let optkDynamicRef = v as DynamicRefValidator
    if (let Some(tv) <- optkDynamicRef) {
        return ValidatorEntry.kDynamicRef(tv)
    }
    let optkRecursiveRef = v as RecursiveRefValidator
    if (let Some(tv) <- optkRecursiveRef) {
        return ValidatorEntry.kRecursiveRef(tv)
    }
    let optkEnum = v as EnumValidator
    if (let Some(tv) <- optkEnum) {
        return ValidatorEntry.kEnum(tv)
    }
    let optkConst = v as ConstValidator
    if (let Some(tv) <- optkConst) {
        return ValidatorEntry.kConst(tv)
    }
    let optkMinimum = v as MinimumValidator
    if (let Some(tv) <- optkMinimum) {
        return ValidatorEntry.kMinimum(tv)
    }
    let optkMaximum = v as MaximumValidator
    if (let Some(tv) <- optkMaximum) {
        return ValidatorEntry.kMaximum(tv)
    }
    let optkExclusiveMinimum = v as ExclusiveMinimumValidator
    if (let Some(tv) <- optkExclusiveMinimum) {
        return ValidatorEntry.kExclusiveMinimum(tv)
    }
    let optkExclusiveMaximum = v as ExclusiveMaximumValidator
    if (let Some(tv) <- optkExclusiveMaximum) {
        return ValidatorEntry.kExclusiveMaximum(tv)
    }
    let optkMultipleOf = v as MultipleOfValidator
    if (let Some(tv) <- optkMultipleOf) {
        return ValidatorEntry.kMultipleOf(tv)
    }
    let optkItems = v as ItemsValidator
    if (let Some(tv) <- optkItems) {
        return ValidatorEntry.kItems(tv)
    }
    let optkItems202012 = v as ItemsValidator202012
    if (let Some(tv) <- optkItems202012) {
        return ValidatorEntry.kItems202012(tv)
    }
    let optkPrefixItems = v as PrefixItemsValidator
    if (let Some(tv) <- optkPrefixItems) {
        return ValidatorEntry.kPrefixItems(tv)
    }
    let optkUnevaluatedItems = v as UnevaluatedItemsValidator
    if (let Some(tv) <- optkUnevaluatedItems) {
        return ValidatorEntry.kUnevaluatedItems(tv)
    }
    let optkContains = v as ContainsValidator
    if (let Some(tv) <- optkContains) {
        return ValidatorEntry.kContains(tv)
    }
    let optkMinContains = v as MinContainsValidator
    if (let Some(tv) <- optkMinContains) {
        return ValidatorEntry.kMinContains(tv)
    }
    let optkMinItems = v as MinItemsValidator
    if (let Some(tv) <- optkMinItems) {
        return ValidatorEntry.kMinItems(tv)
    }
    let optkMaxItems = v as MaxItemsValidator
    if (let Some(tv) <- optkMaxItems) {
        return ValidatorEntry.kMaxItems(tv)
    }
    let optkUniqueItems = v as UniqueItemsValidator
    if (let Some(tv) <- optkUniqueItems) {
        return ValidatorEntry.kUniqueItems(tv)
    }
    let optkMinLength = v as MinLengthValidator
    if (let Some(tv) <- optkMinLength) {
        return ValidatorEntry.kMinLength(tv)
    }
    let optkMaxLength = v as MaxLengthValidator
    if (let Some(tv) <- optkMaxLength) {
        return ValidatorEntry.kMaxLength(tv)
    }
    let optkPattern = v as PatternValidator
    if (let Some(tv) <- optkPattern) {
        return ValidatorEntry.kPattern(tv)
    }
    let optkRequired = v as RequiredValidator
    if (let Some(tv) <- optkRequired) {
        return ValidatorEntry.kRequired(tv)
    }
    let optkDependentRequired = v as DependentRequired
    if (let Some(tv) <- optkDependentRequired) {
        return ValidatorEntry.kDependentRequired(tv)
    }
    let optkDependentSchemas = v as DependentSchemas
    if (let Some(tv) <- optkDependentSchemas) {
        return ValidatorEntry.kDependentSchemas(tv)
    }
    let optkDependencies = v as DependenciesValidator
    if (let Some(tv) <- optkDependencies) {
        return ValidatorEntry.kDependencies(tv)
    }
    let optkPropertyNames = v as PropertyNamesValidator
    if (let Some(tv) <- optkPropertyNames) {
        return ValidatorEntry.kPropertyNames(tv)
    }
    let optkMinProperties = v as MinPropertiesValidator
    if (let Some(tv) <- optkMinProperties) {
        return ValidatorEntry.kMinProperties(tv)
    }
    let optkMaxProperties = v as MaxPropertiesValidator
    if (let Some(tv) <- optkMaxProperties) {
        return ValidatorEntry.kMaxProperties(tv)
    }
    let optkFormat = v as FormatValidator
    if (let Some(tv) <- optkFormat) {
        return ValidatorEntry.kFormat(tv)
    }
    let optkReadOnly = v as ReadOnlyValidator
    if (let Some(tv) <- optkReadOnly) {
        return ValidatorEntry.kReadOnly(tv)
    }
    let optkWriteOnly = v as WriteOnlyValidator
    if (let Some(tv) <- optkWriteOnly) {
        return ValidatorEntry.kWriteOnly(tv)
    }
    let optkNotAllowed = v as NotAllowedValidator
    if (let Some(tv) <- optkNotAllowed) {
        return ValidatorEntry.kNotAllowed(tv)
    }
    let optkDiscriminator = v as DiscriminatorValidator
    if (let Some(tv) <- optkDiscriminator) {
        return ValidatorEntry.kDiscriminator(tv)
    }
    let optkContentMediaType = v as ContentMediaTypeValidator
    if (let Some(tv) <- optkContentMediaType) {
        return ValidatorEntry.kContentMediaType(tv)
    }
    let optkContentEncoding = v as ContentEncodingValidator
    if (let Some(tv) <- optkContentEncoding) {
        return ValidatorEntry.kContentEncoding(tv)
    }
    let optkTrue = v as TrueValidator
    if (let Some(tv) <- optkTrue) {
        return ValidatorEntry.kTrue(tv)
    }
    let optkFalse = v as FalseValidator
    if (let Some(tv) <- optkFalse) {
        return ValidatorEntry.kFalse(tv)
    }
    let optkNonValidationKeyword = v as NonValidationKeywordValidator
    if (let Some(tv) <- optkNonValidationKeyword) {
        return ValidatorEntry.kNonValidationKeyword(tv)
    }
    let optkAnnotationKeyword = v as AnnotationKeywordValidator
    if (let Some(tv) <- optkAnnotationKeyword) {
        return ValidatorEntry.kAnnotationKeyword(tv)
    }
    return ValidatorEntry.kCustom(v)
}
