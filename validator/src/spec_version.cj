package jsonschemavalidator


public enum VersionFlag {
        | V4
        | V6
        | V7
        | V201909
        | V202012


        public func getId(): String {
            return match (this) {
                case V4 => SchemaId.V4
                case V6 => SchemaId.V6
                case V7 => SchemaId.V7
                case V201909 => SchemaId.V201909
                case V202012 => SchemaId.V202012
            }
        }

        public func getVersionFlagValue(): Int64 {
            return match (this) {
                case V4 => 1 << 0
                case V6 => 1 << 1
                case V7 => 1 << 2
                case V201909 => 1 << 3
                case V202012 => 1 << 4
            }
        }

        public static func fromId(id: String): Option<VersionFlag> {
            return match {
                case id == SchemaId.V4 => Option<VersionFlag>.Some(VersionFlag.V4)
                case id == SchemaId.V6 => Option<VersionFlag>.Some(VersionFlag.V6)
                case id == SchemaId.V7 => Option<VersionFlag>.Some(VersionFlag.V4)
                case id == SchemaId.V201909 => Option<VersionFlag>.Some(VersionFlag.V201909)
                case id == SchemaId.V202012 => Option<VersionFlag>.Some(VersionFlag.V202012)
                case _ => Option.None
            }
        }

        public operator func ==(other: VersionFlag): Bool {
            this == other
        }

        public operator func !=(other: VersionFlag): Bool {
            this != other
        }
    }

class SpecVersion {
    static public let V4: VersionFlag = VersionFlag.V4
    static public let V6: VersionFlag = VersionFlag.V6
    static public let V7: VersionFlag = VersionFlag.V7
    static public let V201909: VersionFlag = VersionFlag.V201909
    static public let V202012: VersionFlag = VersionFlag.V202012
}