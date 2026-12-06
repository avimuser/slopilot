## Build

```bat
cmake -B build -G Ninja -DBUILD_SHARED_LIBS=OFF -DGGML_VULKAN=ON ^
-DLLAMA_BUILD_MTMD=ON ^
-DLLAMA_BUILD_TESTS=OFF ^
-DLLAMA_BUILD_TOOLS=OFF ^
-DLLAMA_BUILD_EXAMPLES=OFF ^
-DLLAMA_BUILD_SERVER=OFF ^
-DLLAMA_BUILD_APP=OFF ^
-DLLAMA_BUILD_UI=OFF ^
-DLLAMA_USE_PREBUILT_UI=OFF ^
-DLLAMA_CONNECT=OFF

cmake --build build --config Release --parallel
cmake --install build --prefix install
```

## Generating bindings for llama.cpp using runic

```yml
version: 0
platforms:
  - Windows x86_64
from:
  language: c
  headers: [llama.h, mtmd.h, mtmd-helper.h]
to:
  language: odin
  package: llama
  trim_prefix:
    functions: llama_
    types: llama_
    constants: LLAMA_
  no_build_tag: yes
  use_when_else: yes
  ignore_arch: yes
  out: "llama.odin"
```
