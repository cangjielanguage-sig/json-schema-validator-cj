package json_schema_validator_quick_start

import std.env.getVariable

/**
 * Enum for operating system types
 */
public enum OperatingSystem <: Equatable<OperatingSystem> {
    | UNKNOWN
    | WINDOWS
    | MACOS
    | LINUX

    public operator func ==(other: OperatingSystem): Bool {
        match ((this, other)) {
            case (UNKNOWN, UNKNOWN) => true
            case (WINDOWS, WINDOWS) => true
            case (MACOS, MACOS) => true
            case (LINUX, LINUX) => true
            case _ => false
        }
    }
}

/**
 * Function to detect operating system
 */
func detectOs(): OperatingSystem {
    // Check Windows
    if (let Some(os) <- getVariable("OS")) {
        if (os == "Windows_NT") {
            return OperatingSystem.WINDOWS
        }
    }

    if (let Some(userProfile) <- getVariable("USERPROFILE")) {
        if (userProfile.contains("\\")) {
            return OperatingSystem.WINDOWS
        }
    }

    if (let Some(_) <- getVariable("WINDIR")) {
        return OperatingSystem.WINDOWS
    }

    // Check macOS
    if (let Some(home) <- getVariable("HOME")) {
        if (home.startsWith("/Users/")) {
            return OperatingSystem.MACOS
        }
    }

    // Check Linux
    if (let Some(home) <- getVariable("HOME")) {
        if (home.startsWith("/home/")) {
            return OperatingSystem.LINUX
        }
    }

    return OperatingSystem.UNKNOWN
}
