import { copyFileSync, existsSync, readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { gzipSync } from 'node:zlib';

const [root, stage, revision] = process.argv.slice(2);
const out = join(stage, 'assets');
const compiler = join(stage, 'source');
const clangRoot = join(root, 'node_modules/@yowasp/clang');
const clang = join(clangRoot, 'gen');
const compilerFiles = {};
function pack(relative) {
  for (const item of readdirSync(join(compiler, relative), { withFileTypes: true })) {
    const path = relative + '/' + item.name;
    if (item.isDirectory()) pack(path);
    else if (item.isFile()) compilerFiles['/tool/' + path] = readFileSync(join(compiler, path), 'utf8');
  }
}
pack('lib');
pack('lualib');
compilerFiles['/tool/ccinfo.lua'] = readFileSync(join(stage, 'ccinfo.lua'), 'utf8');
compilerFiles['/tool/bootstrap.lua'] = readFileSync(join(root, 'examples/studio/bootstrap.lua'), 'utf8');
writeFileSync(join(out, 'nelua-files.json.gz'), gzipSync(JSON.stringify(compilerFiles), { level: 9 }));

let bundle = readFileSync(join(clang, 'bundle.js'), 'utf8');
const gzipAssets = ['llvm.core.wasm', 'llvm-resources.tar'];
const inflate = `async function studioInflate(fetchAsset, url, type) {
  const result = await fetchAsset(url);
  if (!result.ok) throw new Error('Could not load ' + url.pathname + ' (' + result.status + ')');
  return new Response(result.body.pipeThrough(new DecompressionStream('gzip')), { headers: {'Content-Type': type} });
}\n`;
for (const file of gzipAssets) {
  const raw = readFileSync(join(clang, file));
  const compressed = gzipSync(raw, { level: 9 });
  if (compressed.length >= 25 * 1024 * 1024) throw new Error(file + ' exceeds the static asset size limit');
  writeFileSync(join(out, file + '.gz'), compressed);
  const original = `fetch3(new URL("./${file}", import.meta.url))`;
  if (bundle.split(original).length !== 2) throw new Error('Unexpected YoWASP loader for ' + file);
  bundle = bundle.replace(original, `studioInflate(fetch3, new URL("./${file}.gz", import.meta.url), "${file.endsWith('.wasm') ? 'application/wasm' : 'application/octet-stream'}")`);
}
for (const file of ['llvm.core2.wasm', 'llvm.core3.wasm', 'llvm.core4.wasm']) copyFileSync(join(clang, file), join(out, file));
writeFileSync(join(out, 'clang.mjs'), inflate + bundle);
const version = JSON.parse(readFileSync(join(clangRoot, 'package.json'), 'utf8')).version;
writeFileSync(join(out, 'versions.json'), JSON.stringify({ nelua: revision, clang: version }) + '\n');
const wasiLicense = join(root, 'node_modules/@bjorn3/browser_wasi_shim/LICENSE-MIT');
if (existsSync(wasiLicense)) copyFileSync(wasiLicense, join(out, 'wasi-shim-LICENSE.txt'));
