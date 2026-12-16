# MoonBit and Tree-sitter WebAssembly components

The [MoonBit component](cli/gen/world/imports/describe.mbt) calls a
[C component](lib/impl.c) through [WIT](wit/interface.wit). Its `describe`
function returns a Tree-sitter JSON syntax tree or `parse failed`. This is a
parser demo, not a strict JSON validator.

## Build and run

Use MoonBit, wit-bindgen 0.64.1, Zig 0.15.2, wasm-tools, wac-cli, Wasmtime 49.0.3,
just and diff. From the repository root, fetch the sources and reactor adapter:

```sh
git submodule update --init tree-sitter tree-sitter-json
mkdir -p build
curl -fL https://github.com/bytecodealliance/wasmtime/releases/download/v49.0.3/wasi_snapshot_preview1.reactor.wasm -o build/adapter.wasm
shasum -a 256 build/adapter.wasm
# 79fa20ff8d49f1aba13d25af4fd616a1431028fff954b2927e55fcac4fefd6e3
```

Check that the checksum matches, then run:

```sh
just test  # build, compose, validate and check six examples
just run   # describe("[true,null]") → "(document (array (true) (null)))"
```

To use existing source checkouts, set `TREE_SITTER_ROOT` to their common
parent. After changing WIT, run `just regenerate` and update the C and MoonBit
implementations.
