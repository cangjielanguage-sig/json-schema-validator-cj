package jsonschemavalidator

import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet
import std.collection.ArrayList
import std.collection.HashMap
import std.collection.any
import std.overflow.WrappingOp

public class UniqueItemsValidator <: BaseJsonValidator {
    private let unique: Bool

    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => UniqueItemsValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.UNIQUE_ITEMS),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.UNIQUE_ITEMS,
        NEW_INSTANCE
    )

    public init(
        errorMessageType: ErrorMessageType,
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: ?JsonSchema,
        validationContext: ValidationContext
    ) {
        super(schemaLocation, evaluationPath, schemaNode, parentSchema, errorMessageType, VALIDATOR_KEYWORD,
            validationContext)

        unique = schemaNode.tryAsBool() ?? false
    }

    public override func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        logDebug(executionContext, node, rootNode, instanceLocation)

        if (unique && node.isJsArray()) {
            let nodeArray = node.asArray()
            // An unbounded array makes the bucketed uniqueness scan quadratic
            // in the worst case; refuse oversized inputs (converting a hang
            // into an exception) like the instance nesting depth cap does.
            let maxElements = getValidationContext().getConfig().getUniqueItemsMaxElements()
            if (nodeArray.size() > maxElements) {
                throw JsonSchemaException(
                    "The maximum uniqueItems array size of ${maxElements} has been exceeded during validation")
            }
            if (nodeArray.size() == 0) {
                return
            }

            // Elements are bucketed by a canonical hash that is equal for
            // every value the deep == below considers equal. Only elements
            // within the same bucket need the quadratic deep comparison,
            // which turns the previous full O(n^2) scan into near O(n) for
            // typical inputs while preserving the exact == semantics
            // (order-insensitive objects, kind-strict numbers, 0.0 == -0.0).
            let buckets = HashMap<Int64, ArrayList<JsonValue>>() //cjlint-ignore !G.VAR.02 // Prefer variable to follow the principle of minimizing scope.
            for (i in 0..nodeArray.size()) {
                if (let Some(element) <- nodeArray.get(i)) {
                    let bucketKey = canonicalHash(element)
                    var duplicate = false
                    if (let Some(bucket) <- buckets.get(bucketKey)) {
                        for (j in 0..bucket.size) {
                            if (bucket[j] == element) {
                                duplicate = true
                                break
                            }
                        }
                        if (!duplicate) {
                            bucket.add(element)
                        }
                    } else {
                        let bucket = ArrayList<JsonValue>() //cjlint-ignore !G.VAR.02 // Prefer variable to follow the principle of minimizing scope.
                        bucket.add(element)
                        buckets.add(bucketKey, bucket)
                    }
                    if (duplicate) {
                        // Element already exists, add validation error
                        executionContext
                            .getValidationErrors()
                            .add(
                                message()
                                    .setInstanceNode(node)
                                    .setInstanceLocation(instanceLocation)
                                    .setFailFast(executionContext.isFailFast())
                                    .build())
                        return
                    }
                }
            }
        }
    }

    // JsonValue 相等性的确定性规范哈希：深度 ==（json_extensions.cj）判定
    // 相等的值必产生相同哈希；不相等的值可能碰撞（无害：桶内深度比较会
    // 拒绝它们）。混合使用位运算与 std.overflow 回绕算术（wrappingAdd/
    // wrappingMul），溢出回绕而非抛异常。
    private static func canonicalHash(value: JsonValue): Int64 {
        match (value.kind()) {
            case JsonKind.JsNull => return 0x6E6F77616C
            case JsonKind.JsBool =>
                let b = value.tryAsBool() ?? false
                return mixHash(0x626F6F6C, if (b) {
                    1231
                } else {
                    1237
                })
            case JsonKind.JsInt =>
                let i = value.tryAsInt() ?? 0
                return mixHash(0x696E7436, i)
            case JsonKind.JsFloat =>
                var f = value.tryAsFloat() ?? 0.0
                if (f == 0.0) {
                    // 0.0 and -0.0 are == but hash differently otherwise
                    f = 0.0
                }
                return mixHash(0x666C6F61, f.hashCode())
            case JsonKind.JsString =>
                return mixHash(0x7374726E, (value.tryAsString() ?? "").hashCode())
            case JsonKind.JsArray =>
                var h = 0x61727261
                let arr = value.asArray()
                for (i in 0..arr.size()) {
                    if (let Some(item) <- arr.get(i)) {
                        h = mixHash(h, canonicalHash(item))
                    }
                }
                return h
            case JsonKind.JsObject =>
                // 与字段顺序无关：相等对象的字段插入顺序可能不同，因此各字段
                // 贡献用可交换的 std.overflow wrappingAdd 聚合。每个贡献将
                // key 与 value 不可分地混合，避免构造出的置换值族全部落入
                // 同一桶、把扫描退化回平方级（SEC-M5 / #105）。
                var h: Int64 = 0
                for ((key, field) in value.asObject().getFields()) {
                    h = h.wrappingAdd(mixEntry(key.hashCode(), canonicalHash(field)))
                }
                return h
            case _ => return 0x756E6B6E
        }
    }

    private static func mixHash(seed: Int64, value: Int64): Int64 {
        return seed ^ value ^ (value >> 31)
    }

    // 不可分的 key/value 组合器：对象聚合必须依赖真实的键值配对，而不是
    // key 哈希与 value 哈希各自的多重集。采用乘积型 (k+1)*(v+1)-1（回绕
    // 算术），配对敏感、无零吸收、满 64 位扩散；相等对象（相同字段对）
    // 贡献恒等，保持与深度 == 的哈希一致性。残留 caveat：若键集所有成员
    // 共享同一 hashCode，聚合仍与配对无关，但这需要额外构造 n 路字符串
    // 哈希碰撞；配置的元素上限约束了该剩余面。
    private static func mixEntry(keyHash: Int64, valueHash: Int64): Int64 {
        return keyHash.wrappingMul(valueHash).wrappingAdd(keyHash).wrappingAdd(valueHash)
    }
}
