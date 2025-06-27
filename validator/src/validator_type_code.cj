package jsonschemavalidator

import std.collection.ArrayList
import std.collection.HashMap
import std.collection.List
import std.collection.filter
import std.collection.collectArrayList
import stdx.encoding.json.JsonValue
import std.core.IllegalStateException


/**
 * !!! STUB
 * TODO: Gotta implement this !
 *
 */
public class ValidatorTypeCode <: Keyword & ErrorMessageType & ToString {
    
        /**
         * !!! STUB
         * TODO: Implement PROPERTIES
         */

    static private let CONSTANTS: HashMap<String, ValidatorTypeCode> = HashMap<String, ValidatorTypeCode>()

    static init() {
        // TODO ValidatorFactory is not ready yet. Set it to map and remove Option
        CONSTANTS.add("const", ValidatorTypeCode("const", "const", Option<ValidatorFactory>.None, VersionCode.None))
    }

    private let value: String
    private let errorCode: String
    private let validatorFactory: Option<ValidatorFactory>
    private let versionCode: VersionCode

    public init(value: String, errorCode: String, validatorFactory: Option<ValidatorFactory>, versionCode: VersionCode) {
        this.value = value
        this.errorCode = errorCode
        this.validatorFactory = validatorFactory
        this.versionCode = versionCode
    }

    // cjlint-ignore -start !G.ITF.04
    // cjlint-ignore -start !G.FUN.02
    static public func getKeywords(versionFlag: VersionFlag): List<ValidatorTypeCode> {
        return CONSTANTS.values() |> 
            filter { validatorTypeCode: ValidatorTypeCode => validatorTypeCode.getVersionCode().getVersions().contains(versionFlag) } |> 
            collectArrayList
    }

    static public func fromValue(value: String): ValidatorTypeCode {
        if (let Some(constant) <- CONSTANTS.get(value)) {
            return constant
        }
        throw Exception("No suitable validator for ${value}" )
    }

    public func newValidator(schemaLocation: SchemaLocation, evaluationPath: JsonNodePath, schemaNode: JsonValue,
            parentSchema: JsonSchema, validationContext: ValidationContext): JsonValidator {
        
        match (this.validatorFactory) {
            case Option<ValidatorFactory>.None => throw IllegalStateException("No suitable validator for ${getValue()}")
            case Option<ValidatorFactory>.Some(vf: ValidatorFactory) => return vf.newInstance(schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext)
        }
    }
    // cjlint-ignore -end !G.FUN.02
    // cjlint-ignore -end !G.ITF.04

    public func toString(): String {
        return this.value
    }

    public func getValue(): String {
        return this.value
    }

    public func getErrorCode(): String {
        return this.errorCode
    }

    public func getVersionCode(): VersionCode {
        return this.versionCode
    }

    public func getErrorCodeValue(): String {
        return getValue()
    }
}