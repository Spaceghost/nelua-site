// Check both static layouts against the measurements, including panels
// whose radio button is initially off. SVG positions encode log2(speed).
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { comparisons, filters, multicall, revision, runDate, wcComparisons } from '../src/nebox-results.mjs'

for (const prefix of ['', 'nelua/']) {
  const file = 'build/site/' + prefix + 'nebox/index.html'
  const html = readFileSync(file, 'utf8')
  assert.ok(html.includes('Nebox ' + revision + ' · ' + runDate), file)
  const inputs = Array.from(html.matchAll(/<input [^>]*name="nb-reference"[^>]*>/g), m => m[0])
  assert.equal(inputs.length, comparisons.length)
  assert.equal(inputs.filter(tag => tag.includes(' checked=')).length, 1)
  assert.ok(inputs[0].includes('id="nb-fastest"') && inputs[0].includes(' checked='))
  for (const filter of filters) {
    assert.ok(html.includes('id="nb-show-' + filter.id + '"'))
    assert.ok(html.includes('for="nb-show-' + filter.id + '"'))
  }
  const mismatches = Object.values(multicall.cases).flatMap(test => Object.values(test.outcomes))
    .filter(outcome => outcome.state === 'mismatch')
  assert.equal((html.match(/>Mismatch<\/td>/g) ?? []).length, mismatches.length)
  let bars = 0
  for (const chart of comparisons) {
    const id = 'nb-chart-' + chart.id
    assert.ok(inputs.some(tag => tag.includes('aria-controls="' + id + '"')))
    const panel = html.split('<section id="' + id + '"')[1].split('</section>')[0]
    const entries = panel.split('<li class="ng-comparison ').slice(1)
    const workloads = Object.values(multicall.cases)
    const expected = workloads.filter(c => chart.id === 'fastest' || chart.id in c.median_ms)
    assert.equal(entries.length, expected.length, id)
    assert.ok(chart.ticks.length <= 7 && chart.ticks.some(tick => tick.label === '1×'))
    const step = 1000 / ((chart.ticks.length - 1) * chart.step)
    for (const note of chart.notes) assert.ok(panel.includes(note), note)
    let last = 0
    for (const entry of entries) {
      const name = entry.match(/<strong>([^<]+)<\/strong>/)[1]
      const times = multicall.cases[name].median_ms
      assert.equal(entry.split('"')[0].includes('ng-script'), multicall.cases[name].argv[0] === 'sh')
      const rival = chart.id === 'fastest'
        ? Math.min(...Object.entries(times).filter(([k]) => !['baseline', 'nebox'].includes(k)).map(([, t]) => t))
        : times[chart.id]
      const speed = rival / times.nebox
      assert.ok(speed >= last)
      last = speed
      const start = Number(entry.match(/class="ng-origin" x1="([^"]+)"/)[1])
      const end = Number(entry.match(/class="ng-tip" x1="([^"]+)"/)[1])
      const width = Number(entry.match(/<rect [^>]*width="([^"]+)"/)[1])
      assert.ok(Math.abs((end - start) / step - Math.log2(speed)) < 1e-8, id + ' ' + name)
      assert.ok(Math.abs(width - Math.abs(end - start)) < 1e-8)
      assert.ok(entry.startsWith(speed === 1 ? 'ng-equal' : speed > 1 ? 'ng-faster' : 'ng-slower'))
      bars++
    }
  }
  assert.equal((html.match(/class="ng-count-bar /g) || []).length, wcComparisons.length * 3)
  const measures = html.split('<svg class="ng-encode-bar"').slice(1)
  const test = multicall.cases['gzip encode']
  const order = Object.keys(test.median_ms).filter(id => id !== 'baseline')
    .sort((a, b) => test.median_ms[a] - test.median_ms[b])
  assert.equal(measures.length, order.length * 2)
  for (const [i, id] of order.entries()) {
    const time = test.median_ms[id]
    const bytes = test.outcomes[id].output_bytes
    const timeWidth = Number(measures[i * 2].match(/<rect [^>]*width="([^"]+)"/)[1])
    const sizeWidth = Number(measures[i * 2 + 1].match(/<rect [^>]*width="([^"]+)"/)[1])
    assert.ok(Math.abs(timeWidth - time / test.median_ms[order.at(-1)] * 1000) < 1e-8)
    assert.ok(Math.abs(sizeWidth - bytes / Math.max(...order.map(k => test.outcomes[k].output_bytes)) * 1000) < 1e-8)
    assert.ok(measures[i * 2].includes(time.toFixed(3) + ' ms'))
    assert.ok(measures[i * 2 + 1].includes(bytes.toLocaleString('en-US') + ' B'))
  }
  console.log('Checked', file, bars, 'speed ratios and', wcComparisons.length, 'wc comparisons and', measures.length, 'gzip bars')
}
