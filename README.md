# Cangjie Environment Setup

This project uses
- Cangjie SDK 1.0.0
    - [Cangjie 1.0.0 Release Date 2025/07/01](https://cangjie-lang.cn/download/1.0.0)
- Cangjie VSCode Plugin 1.0.0
    - [Cangjie 1.0.0 Release Date 2025/07/01](https://cangjie-lang.cn/download/1.0.0)
- STDX library v1.0.0.1
    - [STDX library v1.0.0.1](https://gitcode.com/Cangjie/cangjie-stdx/releases/v1.0.0.1)

- For you OS download SDK, STDX and VSCode plugin.

- Install SDK
```
mkdir -p ~/cangjie/1.0.0/sdk
tar -xvzf cangjie-sdk-linux-x64-1.0.0.tar.gz -C ~/cangjie/1.0.0/sdk
```

- Install STDX
```
mkdir -p ~/cangjie/1.0.0/stdx
unzip cangjie-stdx-linux-x64-1.0.0.1.zip -d ~/cangjie/1.0.0/stdx
```

- Adjust permissions
```
chown -R root:root /usr/local/cangjie/
chmod -R o+rx /usr/local/cangjie/
```

- Append CANGJIE_STDX_PATH variable to the end of .bashrc file
```
export CANGJIE_STDX_PATH=~/cangjie/1.0.0/stdx
. ~/cangjie/1.0.0/sdk/cangjie/envsetup.sh
```

- Configure VSCode plugin
    - Set Cangjie Sdk Path: CJ Native Backend to
```
/home/<your_user>/cangjie/1.0.0/sdk/cangjie
```

# Configure cjpm.toml file

```
[target]
  [target.x86_64-unknown-linux-gnu]
    [target.x86_64-unknown-linux-gnu.bin-dependencies]
      path-option = [ "${CANGJIE_STDX_PATH}/linux_x86_64_llvm/dynamic/stdx" ]
  [target.aarch64-apple-darwin]
    [target.aarch64-apple-darwin.bin-dependencies]
      path-option = [ "${CANGJIE_STDX_PATH}/darwin_aarch64_llvm/dynamic/stdx" ]
```

# launch.json patch

- Click on "debug" near any test
- In case of any error displayed in the VSCode terminal, please adust cjpm.toml file with the absolute path to STDX library
- VSCode generates launch.json in the .vscode directory and displays error message
- Navigate to launch.json and patch the programm string - type "mock" after "target"

```
"program": "/mnt/data/projects/json-schema-validator/json-schema-validator-cj/validator/target/mock/debug/unittest_bin/jsonschemavalidator",
```
