# General Project Information

**json-schema-validator-cj** uses Cangjie SDK 1.0.0 and STDX Library v1.0.0.1.

# Cangjie Environment Setup

## Download SDK, VSCode plugin and STDX Library

As of July 2025 **json-schema-validator-cj** works under
- Debian 12.11 bookworm
- MacOS

Download SDK, STDX and VSCode plugin for your OS using the links below.

- Cangjie SDK 1.0.0
    - [Cangjie 1.0.0 Release Date 2025/07/01](https://cangjie-lang.cn/download/1.0.0)
- Cangjie VSCode Plugin 1.0.0
    - [Cangjie 1.0.0 Release Date 2025/07/01](https://cangjie-lang.cn/download/1.0.0)
- STDX Library v1.0.0.1
    - [STDX library v1.0.0.1](https://gitcode.com/Cangjie/cangjie-stdx/releases/v1.0.0.1)

## Install SDK

```
mkdir -p ~/cangjie/1.0.0/sdk
tar -xvzf cangjie-sdk-linux-x64-1.0.0.tar.gz -C ~/cangjie/1.0.0/sdk
```

## Install STDX

```
mkdir -p ~/cangjie/1.0.0/stdx
unzip cangjie-stdx-linux-x64-1.0.0.1.zip -d ~/cangjie/1.0.0/stdx
```

## Install and Configure VSCode plugin

Open plugin settings ad set
Cangjie Sdk Path: CJ Native Backend to
```
/home/<your-user-name>/cangjie/1.0.0/sdk/cangjie
```
Use absolute path, "~" is not acceptable.

## Setup environment variables

The sole purpose of Cangjie SDK's *envsetup.sh* script is to initialize environment variables.
To avoid executing *envsetup.sh* after every login, you can simply incorporate these variable initializations directly into your *.bashrc* file, thereby eliminating the need to run the script repeatedly. By implementing this approach, you can also add the OpenSSL and STDX path to LD_LIBRARY_PATH, ensuring the necessary libraries are accessible by Cangjie tool and VSCode plugin.

```
export CANGJIE_HOME=~/cangjie/1.0.0/sdk/cangjie
export CANGJIE_STDX_PATH=~/cangjie/1.0.0/stdx
export PATH=${CANGJIE_HOME}/bin:${CANGJIE_HOME}/tools/bin:$PATH:${HOME}/.cjpm/bin
export LD_LIBRARY_PATH=/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
export LD_LIBRARY_PATH=${CANGJIE_HOME}/tools/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
export LD_LIBRARY_PATH=${CANGJIE_HOME}/runtime/lib/linux_x86_64_llvm${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
export LD_LIBRARY_PATH=${CANGJIE_STDX_PATH}/linux_x86_64_llvm/dynamic/stdx${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
export LD_LIBRARY_PATH=${CANGJIE_STDX_PATH}/linux_x86_64_llvm/static/stdx${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
```
# Build, test, collect test coverage

Execute *pre-commit.sh* from the root of the repository.
Coverage files are created into *reports/coverage*.

# How to debug test in the project

VSCode plugin is buggy and can't start tests properly.
The main reason of the issue is the wrong path in the "program" field of the *launch.json* file:

``` launch.json
{
    "version": "0.2.0",
    "configurations": [
        {
            ...
            "program": "/mnt/data/projects/json-schema-validator/json-schema-validator-cj/validator/target/debug/unittest_bin/jsonschemavalidator",
            ...
        }
    ]
}
```
Notice the ".../target/debug/unittest_bin..." fragment. This path is wrong! It should be replaced with ".../target/mock/debug/unittest_bin...".

Thus the proper steps to debug the test
- Click on "debug" link on the top of any test.
- In case of any error displayed in the VSCode terminal, please adust cjpm.toml file with the absolute path to STDX library (see the exact instruction below)
- VSCode generates *launch.json* in the *.vscode* directory and displays error message "LaunchRequest failed to create target".
- Click on "Open 'launch.json'" button.
- Navigate to launch.json and patch the programm string - type "mock" after "target"

```
"program": "/mnt/data/projects/json-schema-validator/json-schema-validator-cj/validator/target/mock/debug/unittest_bin/jsonschemavalidator",
```

# Troubleshooting VSCode debugger issues

## Error: can not find path '/linux_x86_64_llvm/dynamic/stdx'

Usually VSCode plugin can't start the debugger and fails with the following error message:
```
Error: can not find path '/linux_x86_64_llvm/dynamic/stdx' which is listed in 'target.x86_64-unknown-linux-gnu.bin-dependencies' field at ./cjpm.toml
Error: cjpm test failed
```

VSCode plugin is a bit buggy and it can't inject the value of the CANGJIE_STDX_PATH environment variable into "path-option" in the *cjpm.toml* project file.

``` cjpm.toml
[target]
  [target.x86_64-unknown-linux-gnu]
    [target.x86_64-unknown-linux-gnu.bin-dependencies]
      path-option = [ "${CANGJIE_STDX_PATH}/linux_x86_64_llvm/dynamic/stdx" ]
  [target.aarch64-apple-darwin]
    [target.aarch64-apple-darwin.bin-dependencies]
      path-option = [ "${CANGJIE_STDX_PATH}/darwin_aarch64_llvm/dynamic/stdx" ]
```
To fix the isse:
- Replace "${CANGJIE_STDX_PATH}" with the actual value "/home/<you-user-name>/cangjie/1.0.0/stdx" to get the absolute path in the "path-option".
- Close VSCode
- Execute "clean.sh" scrip from the repository root
- Open VSCode

## Error: target program exited with code 127

Plugin can also fail with "target program exited with code 127".
In this case, change output-type from "dynamic" to "static" in the *cjpm.toml* file.
``` cjpm.toml
[package]
  output-type = "static"
```

## Other VSCode plugin issues

Remove *validator/.vscode* directory completely and try one more time.

# Known Cangjie SDK issues

- [stdx.net.http.Client.send method throws TlsException - sslv3 alert handshake failure (1040)](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/48)
  - HTTP client fails with TlsException accessing https://json-schema.org
