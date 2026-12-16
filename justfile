deps := env('TREE_SITTER_ROOT', '.')
export ZIG_GLOBAL_CACHE_DIR := justfile_directory() / 'build/cache'
export ZIG_LOCAL_CACHE_DIR := justfile_directory() / 'build/local'

build: regenerate
    zig cc -target wasm32-wasi -mexec-model=reactor -Oz -D__EMSCRIPTEN__ -DNDEBUG \
      -Ibuild/gen -I"{{deps}}/tree-sitter/lib/include" -I"{{deps}}/tree-sitter/lib/src" \
      lib/impl.c "{{deps}}/tree-sitter/lib/src/lib.c" "{{deps}}/tree-sitter-json/src/parser.c" \
      build/gen/exports.c build/gen/exports_component_type.o -o build/parser.core.wasm
    wasm-tools component new build/parser.core.wasm --adapt wasi_snapshot_preview1=build/adapter.wasm -o build/parser.wasm
    moon -C cli check --deny-warn
    moon -C cli build --release
    wasm-tools component embed --encoding utf16 -w imports wit cli/_build/wasm/release/build/gen/gen.wasm -o build/guest.core.wasm
    wasm-tools component new build/guest.core.wasm -o build/guest.wasm
    wac plug build/guest.wasm --plug build/parser.wasm -o build/example.wasm
    wasm-tools validate build/example.wasm

regenerate:
    wit-bindgen c wit -w exports --out-dir build/gen
    wit-bindgen moonbit wit -w imports --project-name moonbit-community/tree_sitter_demo --ignore-stub --out-dir cli

test: build
    wasmtime run --invoke 'describe("{\"abc\": [1, true]}")' build/example.wasm > build/results.txt
    wasmtime run --invoke 'describe("\"🚀\"")' build/example.wasm >> build/results.txt
    wasmtime run --invoke 'describe("null")' build/example.wasm >> build/results.txt
    wasmtime run --invoke 'describe("{")' build/example.wasm >> build/results.txt
    wasmtime run --invoke 'describe("")' build/example.wasm >> build/results.txt
    wasmtime run --invoke 'describe("1 2")' build/example.wasm >> build/results.txt
    diff -u tests/expected.txt build/results.txt

run: build
    wasmtime run --invoke 'describe("[true,null]")' build/example.wasm
