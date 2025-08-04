# Patch TOML Files Script

This utility helps resolve an issue with the Cangjie SDK where the debugger cannot start properly when `${CANGJIE_STDX_PATH}` placeholders are present in .toml files. The SDK does not support environment variable substitution, so this script replaces the placeholders with actual paths.

## Problem

The Cangjie SDK has a limitation where:
- The debugger cannot start properly if .toml files contain `${CANGJIE_STDX_PATH}` placeholders
- The SDK does not automatically substitute environment variables in configuration files

## Solution

This script automatically:
1. Finds all .toml files in the project recursively
2. Replaces `${CANGJIE_STDX_PATH}` placeholders with the actual value from the environment variable
3. Handles platform-specific path separators (escapes backslashes for Windows)

## Usage

### Windows
```cmd
scripts\patch-toml.cmd
```

### Linux/macOS
```bash
./scripts/patch-toml.sh
```

### Direct PowerShell (any platform)
```powershell
.\scripts\Patch-Toml.ps1
```

## Prerequisites

- `CANGJIE_STDX_PATH` environment variable must be set
- PowerShell must be available on the system

## What it does

1. **Checks environment**: Verifies that `CANGJIE_STDX_PATH` is set
2. **Platform detection**: Determines if running on Windows or Unix-like system
3. **Path escaping**: For Windows, doubles backslashes in paths (required for TOML format)
4. **File discovery**: Recursively finds all `.toml` files in the project
5. **Pattern replacement**: Replaces `${CANGJIE_STDX_PATH}` with the actual path
6. **Summary report**: Shows how many files were patched vs unchanged

## Example Output

```
Patching TOML files for json-schema-validator...
[INFO] CANGJIE_STDX_PATH = /home/w/cangjie/1.0.0/stdx
[INFO] Unix-like system detected - using path as-is: /home/w/cangjie/1.0.0/stdx
[INFO] Found 3 .toml files
[PROCESSING] examples/hello-json-schema/cjpm.toml
[PATCHED] examples/hello-json-schema/cjpm.toml
[PROCESSING] validator/cjpm.toml
[PATCHED] validator/cjpm.toml
[PROCESSING] benchmarks/bench-cangjie/cjpm.toml
[PATCHED] benchmarks/bench-cangjie/cjpm.toml

[STATUS] TOML patching completed
[SUMMARY] Patched: 3 files, Unchanged: 0 files
```

## Before and After Example

**Before (with placeholder):**
```toml
[target.x86_64-unknown-linux-gnu]
  [target.x86_64-unknown-linux-gnu.bin-dependencies]
    path-option = ["${CANGJIE_STDX_PATH}/linux_x86_64_llvm/dynamic/stdx"]
```

**After (Unix-like systems):**
```toml
[target.x86_64-unknown-linux-gnu]
  [target.x86_64-unknown-linux-gnu.bin-dependencies]
    path-option = ["/home/w/cangjie/1.0.0/stdx/linux_x86_64_llvm/dynamic/stdx"]
```

**After (Windows systems):**
```toml
[target.x86_64-w64-mingw32]
  [target.x86_64-w64-mingw32.bin-dependencies]
    path-option = ["C:\\Program Files\\Cangjie\\stdx\\windows_x86_64_llvm\\dynamic\\stdx"]
```

## Error Handling

- **Missing environment variable**: Script will warn and skip patching if `CANGJIE_STDX_PATH` is not set
- **No .toml files found**: Script will report if no files need processing
- **File access errors**: Script will stop with error message if files cannot be read/written

## Files Structure

```
scripts/
├── Patch-Toml.ps1      # Main PowerShell script with logic
├── patch-toml.cmd      # Windows batch wrapper
├── patch-toml.sh       # Linux/macOS shell wrapper
└── README-patch-toml.md # This documentation
```

## Integration with Build Process

You can run this script as part of your build process or development setup:

1. **After cloning repository**: Run once to set up paths for debugging
2. **Before debugging**: Ensure paths are resolved for IDE/debugger compatibility
3. **CI/CD pipelines**: Include in build scripts when different environments need different paths

## Notes

- The script preserves file encoding (UTF-8)
- Only files containing the placeholder are modified
- The script is idempotent - running it multiple times is safe
- Original placeholders are completely replaced, not appended to 