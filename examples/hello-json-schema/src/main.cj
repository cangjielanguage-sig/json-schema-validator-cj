package hellojsonschema

import jsonschemavalidator.DomainValidator

main(): Unit {
    let isValid = DomainValidator.getInstance(false).isValid("www.apache.org" /* cjlint-ignore !G.OTH.03 */) // cjlint-ignore !G.VAR.02
    println("Domain validation result: ${isValid}")
}
