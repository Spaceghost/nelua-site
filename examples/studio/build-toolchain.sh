#!/bin/sh
set -eu
if [ "$#" -ne 2 ]; then
  echo "Usage: EMCC=emcc $0 /path/to/nelua compiler-revision" >&2
  exit 2
fi
root=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd)
stage=$(mktemp -d "${TMPDIR:-/tmp}/nelua-studio.XXXXXXXX")
trap 'rm -rf "$stage"' EXIT
mkdir "$stage/source" "$stage/assets"
git -C "$1" archive "$2" src lib lualib LICENSE Makefile nelua > "$stage/compiler.tar"
tar xf "$stage/compiler.tar" -C "$stage/source"
cd "$stage/source"
make -s -j2
./nelua-lua -e '
  require("nelua.configer").parse({"--cc","zig cc","--target","wasm32-wasi","--config"})
  print("return "..require("nelua.thirdparty.inspect")(require("nelua.ccompiler").get_cc_info()))
' > "$stage/ccinfo.lua"
"${EMCC:-emcc}" -O2 -DNDEBUG -DMAXRECLEVEL=400 -Isrc/lua -Isrc \
  src/hasher.c src/lfs.c src/luainit.c src/onelua.c src/sys.c src/lpeglabel/*.c \
  -sMODULARIZE=1 -sEXPORT_ES6=1 -sENVIRONMENT=web,worker,node -sINVOKE_RUN=0 \
  -sDYNAMIC_EXECUTION=0 -sFORCE_FILESYSTEM=1 -sALLOW_MEMORY_GROWTH=1 \
  -sMAXIMUM_MEMORY=134217728 -sSTACK_SIZE=8388608 -sEXPORTED_RUNTIME_METHODS=FS,callMain \
  -o "$stage/assets/nelua-web.mjs"
cp LICENSE "$stage/assets/nelua-LICENSE.txt"
node "$root/examples/studio/pack.mjs" "$root" "$stage" "$(git -C "$1" rev-parse "$2")"
chmod 644 "$stage/assets/"*.wasm
cp "$stage/assets/"* "$root/public/nelua/studio/toolchain/"
