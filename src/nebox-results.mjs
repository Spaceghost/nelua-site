import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'
import { readFileSync } from 'node:fs'

const read = path => JSON.parse(readFileSync(path, 'utf8'))
const results = read('src/content/shootout-results.json')
const entry = id => results.find(row => row.id === id)
export const benchRoot = entry('nebox-wc').asset.replace(/nebox-wc\/$/, '')
export const multicallAsset = benchRoot + 'multicall.json'
export const multicall = read('public' + multicallAsset)
export const legacy = read('public' + benchRoot + 'legacy.json')
export const runDate = new Date(multicall.date + 'T00:00:00Z').toLocaleDateString('en-GB', {
  timeZone: 'UTC', day: 'numeric', month: 'long', year: 'numeric'
})
export const source = multicall.nebox_revision
export const revision = source.slice(0, 7)
export const previous = multicall.baseline_revision.slice(0, 7)
assert.equal(legacy.nebox_revision, source)
assert.equal(legacy.baseline_revision, multicall.baseline_revision)
assert.equal(legacy.binaries.nebox, multicall.binaries.nebox.sha256)
assert.equal(legacy.binaries.baseline, multicall.binaries.baseline.sha256)
const hash = file => createHash('sha256').update(readFileSync('public' + benchRoot + file)).digest('hex')
for (const [id, test] of Object.entries(legacy.tests)) {
  assert.equal(hash(id + '.csv'), test.csv_sha256)
}
export const wcRows = Object.entries(legacy.tests.wc.medians_ms).map(([flag, t]) => ({
  flag, before: t.before.toFixed(3), after: t.after.toFixed(3), gnu: t.GNU.toFixed(3)
}))
export const reader = legacy.tests.shell.medians_ms.catalog
export const launch = legacy.tests.shell.medians_ms.launch

function verified(id) {
  const run = entry(id)
  assert.equal(run.asset, benchRoot + id + '/')
  const manifest = read('public' + run.asset + 'manifest.json')
  assert.equal(manifest.source_revision, source)
  assert.equal(manifest.tools.NEBOX.sha256, multicall.binaries.nebox.sha256)
  assert.equal(hash(id + '/samples.csv'), manifest.samples_sha256)
  assert.equal(run.summary.status, 'verified')
  assert.deepEqual(run.summary, read('public' + run.asset + 'summary.json'))
  return run.summary.medians_ms
}
export const counter = verified('nsh-counter')
export const catalog = verified('nsh-catalog')
export const wc = verified('nebox-wc')

export const contenders = ['nebox', 'gnu', 'busybox', 'toybox', 'rustbox']
// A workload belongs to the earlier suite only if its command and input
// still match. Compare the cohorts on the current run, on the same CPU.
const original = read('public/nelua/assets/shootouts/20270102/bb70ab5/multicall.json')
const missing = {unavailable: '—', mismatch: 'Mismatch', timeout: 'Timeout'}
export const rows = Object.entries(multicall.cases).map(([name, test]) => {
  const cohort = name in original.cases ? 'core' : 'added'
  if (cohort === 'core') {
    assert.deepEqual(test.argv, original.cases[name].argv)
    assert.equal(test.stdin, original.cases[name].stdin)
    assert.equal(test.reference_sha256, original.cases[name].reference_sha256)
  }
  for (const id of [...contenders, 'baseline']) {
    const status = test.outcomes[id].state
    assert.equal(id in test.median_ms, status === 'matched')
    if (status !== 'matched') assert.ok(status in missing)
  }
  assert.equal(test.outcomes.nebox.state, 'matched')
  const times = test.median_ms
  for (const [id, ms] of Object.entries(times)) {
    assert.equal(test.outcomes[id].state, 'matched')
    const sorted = [...test.samples_ms[id]].sort((a, b) => a - b)
    assert.equal(sorted.length, multicall.rounds)
    const mid = Math.floor(sorted.length / 2)
    const median = sorted.length % 2 ? sorted[mid] : (sorted[mid - 1] + sorted[mid]) / 2
    assert.ok(Math.abs(ms - median) < 1e-8)
  }
  const ranked = contenders.filter(k => k in times).sort((a, b) => times[a] - times[b])
  assert.ok(ranked.length > 1, 'Missing a verified rival for ' + name)
  const best = ranked[0]
  const close = times[ranked[1]] < 1.02 * times[best]
  return { name, times, best, close, cohort, shell: test.argv[0] === 'sh', cells: [...contenders, 'baseline'].map(id => ({
    id, value: times[id]?.toFixed(3) ?? missing[test.outcomes[id].state], fastest: id === best
  })) }
})
export const led = rows.filter(r => r.best === 'nebox').length
const score = group => {
  const cohort = rows.filter(r => r.cohort === group)
  return cohort.filter(r => r.best === 'nebox').length + ' of ' + cohort.length
}
export const coreScore = score('core')
export const extraScore = score('added')
export const filters = [
  {id: 'all', label: 'All'}, {id: 'slower', label: 'Slowdowns'},
  {id: 'faster', label: 'Speedups'}, {id: 'shell', label: 'Shell'},
  {id: 'core', label: 'Original tests'}, {id: 'added', label: 'Added tests'}
]
export const closeCalls = rows.filter(r => r.close).map(r => r.name).join(', ')
export const pairs = contenders.slice(1).map((id, i) => {
  const matching = rows.filter(row => id in row.times)
  const ahead = matching.filter(row => row.times.nebox < row.times[id]).length
  return { name: ['GNU', 'BusyBox', 'Toybox', 'RustBox'][i], ahead, matched: matching.length }
})
export const ms = (name, tool = 'nebox') => multicall.cases[name].median_ms[tool].toFixed(3)

// All bars share a logarithmic scale within a panel. A doubling and a
// halving have equal lengths on opposite sides of the parity line.
const names = { gnu: 'GNU', busybox: 'BusyBox', toybox: 'Toybox', rustbox: 'RustBox', baseline: 'Previous Nebox' }
const otherTools = contenders.filter(id => id !== 'nebox')

function comparison(id, label) {
  const results = []
  const skipped = {unavailable: [], mismatch: [], timeout: []}
  for (const {name, times, cohort, shell} of rows) {
    const other = id === 'fastest'
      ? otherTools.filter(k => k in times).sort((a, b) => times[a] - times[b])[0]
      : id
    if (!(other in times)) {
      skipped[multicall.cases[name].outcomes[id].state].push(name)
      continue
    }
    const ratio = times[other] / times.nebox
    const saved = (1 - times.nebox / times[other]) * 100
    const direction = ratio > 1 ? 'faster' : ratio < 1 ? 'slower' : 'equal'
    const pct = Math.abs(saved) < 0.05 ? '<0.1' : Math.abs(saved).toFixed(1)
    const delta = ratio < 0.25 ? (1 / ratio).toFixed(1) + '× as long'
      : saved === 0 ? 'Same time' : pct + (saved > 0 ? '% less time' : '% more time')
    const value = (ratio < 0.1 ? Number(ratio.toPrecision(2)).toString()
      : ratio.toFixed(Math.abs(ratio - 1) < 0.01 ? 3 : 2)) + '×'
    const kind = 'ng-' + cohort + (shell ? ' ng-script' : ' ng-command-test')
    results.push({ name, other: names[other], ratio, value, direction, delta, kind,
      nebox: times.nebox.toFixed(3), reference: times[other].toFixed(3) })
  }
  results.sort((a, b) => a.ratio - b.ratio)
  // Keep the 1× grid line and use at most six intervals, even on narrow
  // screens. Step by whole powers of two so labels never collide.
  const min = Math.min(-1, ...results.map(row => Math.floor(Math.log2(row.ratio))))
  const max = Math.max(1, ...results.map(row => Math.ceil(Math.log2(row.ratio))))
  let step = 1
  while (Math.ceil(max / step) - Math.floor(min / step) > 6) step++
  const low = Math.floor(min / step) * step
  const high = Math.ceil(max / step) * step
  const x = power => (power - low) * 1000 / (high - low)
  const mid = x(0)
  const ticks = Array.from({length: (high - low) / step + 1}, (_, i) => {
    const p = low + step * i
    const label = p < -1 ? '1/' + 2 ** -p : 2 ** p
    return {label: label + '×', x: x(p), parity: p === 0}
  })
  for (const row of results) {
    row.end = x(Math.log2(row.ratio))
    row.left = Math.min(mid, row.end)
    row.width = Math.abs(row.end - mid)
  }
  const faster = results.filter(r => r.direction === 'faster').length
  const slower = results.filter(r => r.direction === 'slower').length
  const equal = results.length - faster - slower
  const notes = []
  if (skipped.mismatch.length) notes.push('Output or exit status differed for ' + skipped.mismatch.join(', ') + '.')
  if (skipped.timeout.length) notes.push('Timed out on ' + skipped.timeout.join(', ') + '.')
  if (skipped.unavailable.length) notes.push('Unavailable commands prevented a comparison for ' + skipped.unavailable.join(', ') + '.')
  return {id, label, ticks, step, mid, results, faster, slower, equal, notes}
}

export const comparisons = Object.entries({ fastest: 'Fastest rival', ...names })
  .map(([id, label]) => comparison(id, label))

const encoding = multicall.cases['gzip encode']
const encoded = contenders.filter(id => id in encoding.median_ms).map(id => {
  const tool = encoding.outcomes[id]
  assert.equal(tool.signature, multicall.fixtures.records.sha256)
  assert.ok(Number.isSafeInteger(tool.output_bytes) && tool.output_bytes > 0)
  return { id, label: id === 'nebox' ? 'Nebox' : names[id], bytes: tool.output_bytes, time: encoding.median_ms[id] }
})
const largest = Math.max(...encoded.map(row => row.bytes))
const slowest = Math.max(...encoded.map(row => row.time))
export const gzipInput = multicall.fixtures.records.bytes.toLocaleString('en-US')
export const gzipResults = encoded.sort((a, b) => a.time - b.time).map(row => ({
  ...row,
  timeLabel: row.time.toFixed(3) + ' ms',
  sizeLabel: row.bytes.toLocaleString('en-US') + ' B',
  timeWidth: row.time / slowest * 1000,
  sizeWidth: row.bytes / largest * 1000
}))
const lightest = encoded.reduce((a, b) => a.bytes <= b.bytes ? a : b)
const offset = 100 * (encoded.find(row => row.id === 'nebox').bytes / lightest.bytes - 1)
export const gzipSizeNote = offset === 0
  ? 'Nebox produced the smallest file.'
  : lightest.label + ' produced the smallest file. The Nebox file was ' + offset.toFixed(2) + '% larger.'

export const wcComparisons = wcRows.map(({flag, before, after, gnu}) => {
  const raw = legacy.tests.wc.medians_ms[flag]
  const peak = Math.max(...Object.values(raw))
  const bars = [
    {label: 'Nebox', value: after, width: raw.after / peak * 1000, kind: 'current'},
    {label: 'Previous', value: before, width: raw.before / peak * 1000, kind: 'old'},
    {label: 'GNU', value: gnu, width: raw.GNU / peak * 1000, kind: 'gnu'}
  ]
  const saved = 100 * (1 - raw.after / raw.GNU)
  const delta = Math.abs(saved).toFixed(1) + (saved >= 0 ? '% less time' : '% more time')
  return { flag, bars, delta }
})
