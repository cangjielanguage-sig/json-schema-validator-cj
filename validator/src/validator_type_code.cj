package jsonschemavalidator

import std.collection.ArrayList
import std.collection.HashMap
import std.collection.List
import stdx.encoding.json.JsonValue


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
        /**
         * !!! STUB
         * TODO: Implement CONSTANTS
         */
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
        return ArrayList<ValidatorTypeCode>()

        /**
         * !!! STUB
         * TODO: Implement this
         */
    }

    static public func fromValue(value: String): Option<ValidatorTypeCode> {
        return Option<ValidatorTypeCode>.None

        /**
         * !!! STUB
         * TODO: Implement this
         */
    }

    public func newValidator(schemaLocation: SchemaLocation, evaluationPath: JsonNodePath, schemaNode: JsonValue,
            parentSchema: JsonSchema, validationContext: ValidationContext): JsonValidator {
        
        match (this.validatorFactory) {
            case Option<ValidatorFactory>.None => throw IllegalStateException("No suitable validator for " + getValue())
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