package hellojsonschema

import std.reflect.{TypeInfo, ClassTypeInfo}
import jsonschemavalidator.DomainValidator
import std.time.{MonoTime}

// Helper method to dump class information.
//
// class A {
//     public var a: Int64
//     public init() {
//         this.a = 42
//     }
//     public mut prop b: Int64 {
//         get() {
//             println("get")
//             a
//         }
//         set(value) {
//             println("set")
//             a = value
//         }
//     }
//     public func c(): Unit {
//     }
// }
// let a = A()
// dumpTypeInfo(TypeInfo.of(a))
//
func dumpTypeInfo(typeInfo: ClassTypeInfo): Unit {
    println(typeInfo.name)
    println(typeInfo.qualifiedName)
    println("instanceVariables: ${typeInfo.instanceVariables.toArray()}")
    println("instanceFunctions: ${typeInfo.instanceFunctions.toArray()}")
    println("staticVariables: ${typeInfo.staticVariables.toArray()}")
    println("staticProperties: ${typeInfo.staticProperties.toArray()}")
}

main(): Unit {
    let isValid = DomainValidator.getInstance(false).isValid("www.apache.org" /* cjlint-ignore !G.OTH.03 */) // cjlint-ignore !G.VAR.02
    println("Domain validation result: ${isValid}")
}    
