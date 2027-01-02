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
export const rows = Object.entries(multicall.cases).map(([name, test]) => {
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
  const best = ranked[0]
  const close = times[ranked[1]] < 1.02 * times[best]
  return { name, times, best, close, cells: [...contenders, 'baseline'].map(id => ({
    id, value: times[id]?.toFixed(3) ?? '—', fastest: id === best
  })) }
})
export const led = rows.filter(r => r.best === 'nebox').length
export const closeCalls = rows.filter(r => r.close).map(r => r.name).join(', ')
export const pairs = contenders.slice(1).map((id, i) => {
  const matching = rows.filter(row => id in row.times)
  const ahead = matching.filter(row => row.times.nebox < row.times[id]).length
  return { name: ['GNU', 'BusyBox', 'Toybox', 'RustBox'][i], ahead, matched: matching.length }
})
export const ms = (name, tool = 'nebox') => multicall.cases[name].median_ms[tool].toFixed(3)
