import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {join} from 'node:path';
import {pathToFileURL} from 'node:url';

const dir = process.argv[2];
const {default: rules} = await import(pathToFileURL(join(dir, 'rule.mjs')));
const {instance, module} = await WebAssembly.instantiate(readFileSync(join(dir, 'life.wasm')), {env: {decide: (rule, alive, neighbors) => rules.decide(rule >>> 0, alive >>> 0, neighbors >>> 0)}});
assert.deepEqual(WebAssembly.Module.imports(module), [{module: 'env', name: 'decide', kind: 'function'}]);
for (const [pattern, live] of [[0, 5], [1, 3], [2, 8], [3, 4]]) {
  const cells = Array.from({length: 16}, (_, y) => rules.seed_row(pattern, y));
  assert.equal(cells.reduce((n, row) => n + row.toString(2).replaceAll('0', '').length, 0), live);
}
// Independent birth/survival specifications for every selectable rule.
const masks = [['3', '23'], ['36', '23'], ['2', ''], ['3678', '34678']];
for (let rule = 0; rule < masks.length; rule++) {
const reference = (alive, count) => Number(masks[rule][alive].includes(String(count)));
  for (let alive = 0; alive <= 1; alive++) {
    for (let neighbors = 0; neighbors <= 8; neighbors++) {
      assert.equal(rules.decide(rule, alive, neighbors), reference(alive, neighbors));
    }
  }
  // Exercise the sliding window in all 16 positions, including both wrap edges.
  for (let x = 0; x < 16; x++) {
    for (let mask = 0; mask < 512; mask++) {
      const rows = [0, 0, 0];
      let neighbors = 0;
      for (let i = 0; i < 9; i++) {
        const bit = (mask >> i) & 1;
        rows[Math.floor(i / 3)] |= bit << ((x + 15 + i % 3) % 16);
        if (i !== 4) neighbors += bit;
      }
      const expected = reference((mask >> 4) & 1, neighbors);
      assert.equal((instance.exports.next_row(...rows, rule) >>> x) & 1, Number(expected));
    }
  }
}
