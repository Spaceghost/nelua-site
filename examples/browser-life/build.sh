#!/bin/sh
# Run from any directory. NELUA selects the Spaceghost fork executable.
set -eu
root=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd)
src="$root/examples/browser-life"
dest="$root/public/nelua/examples/life"
stage=$(mktemp -d "${TMPDIR:-/tmp}/browser-life.XXXXXXXX")
trap 'rm -rf "$stage"' EXIT
cd "$stage"
"$src/compile-web.sh" "$src/life.nelua" "$stage" next_row
node "$src/check.mjs" "$stage"
# Share the same rule bodies with the native Bend2 example.
sed -n '1s/syntax.bendjs/syntax.bend2/p; /^bendjs /,/^end$/ { s/^bendjs /bend2 nelua /; p; }' "$src/life.nelua" > native.nelua
cat >>native.nelua <<'NELUA'
assert(decide(0, 0, 6) == 0)
assert(decide(1, 0, 6) == 1)
assert(decide(2, 0, 2) == 1)
assert(decide(3, 1, 4) == 1)
assert(seed_row(0, 6) == 224)
print('Four rules passed')
NELUA
(cd "$root" && node_modules/.bin/imba build examples/browser-life/board.imba --web --production --bundle --minify --no-sourcemap --outdir "$stage/ui")
entry=$(node -p "require('./ui/manifest.json').main")
mkdir -p "$dest"
cp native.nelua "$src/life.wgsl" life.wasm life.c rule.bend rule.mjs "$dest/"
cp "ui/$entry" "$dest/board.js"
if [ ! -f "$root/src/site.imba" ]; then cp "$src/standalone.html" "$dest/index.html"; fi
# Bundle just the standalone browser files. No compiler is needed to play.
mkdir -p "$stage/browser-life"
cp "$src/standalone.html" "$stage/browser-life/index.html"
cp "$dest/board.js" "$dest/rule.mjs" "$dest/life.wasm" "$dest/life.wgsl" "$stage/browser-life/"
tar -C "$stage" --sort=name --mtime=@0 --owner=0 --group=0 -czf "$dest/demo.tar.gz" browser-life
tar -C "$root" --sort=name --mtime=@0 --owner=0 --group=0 -czf "$dest/starter.tar.gz" examples/browser-life
