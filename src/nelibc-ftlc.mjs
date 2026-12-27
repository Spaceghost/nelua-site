// Static inputs from the FTLC run on bak. Keep the other profiles' earlier
// source revision separate, even though both runs were on the same date.
import { createHash } from 'node:crypto'
import { readFileSync } from 'node:fs'

export const base = '/nelua/assets/ftlc-20261227/'
const read = name => readFileSync('public' + base + name, 'utf8')
const manifest = JSON.parse(read('manifest.json'))

function checked(name) {
  const data = read(name)
  if (createHash('sha256').update(data).digest('hex') !== manifest.files_sha256[name]) {
    throw new Error('FTLC result differs from manifest: ' + name)
  }
  return data
}

const run = manifest.build_comparison
const { inventory_total, exports: names, nelibc_exports } = JSON.parse(checked('coverage.json')).ftlc
for (const file of ['summary.csv', 'raw.csv', 'integers.csv']) checked(file)
if (new Set(names).size !== nelibc_exports || names.length !== nelibc_exports ||
    run.archive_sha256.ftlc !== manifest.archive_sha256.ftlc) {
  throw new Error('Inconsistent FTLC archive or inventory')
}
export const revision = manifest.source_base
export const date = manifest.date_utc.slice(0, 10)
export const coverage = { names, total: inventory_total, count: nelibc_exports }
export const rounds = run.rounds
export const pairs = manifest.pairs

const corpus = JSON.parse(checked('conformance.json'))
const baseline = corpus.tests['ftlc-baseline']
const linked = corpus.tests['ftlc-nelibc']
const { counts, planned } = corpus.profiles['ftlc-nelibc']
if (manifest.libc_test_commit !== corpus.libc_test_commit ||
    Object.keys(baseline).length !== planned || Object.keys(linked).length !== planned ||
    Object.keys(baseline).some(key => baseline[key] !== linked[key])) {
  throw new Error('The FTLC test comparison changed. Revisit the text and failure table.')
}
const labels = { build_failure: 'Build errors', link_failure: 'Link errors',
  runtime_failure: 'Runtime failures', timeout: 'Timeouts', not_run: 'Not run', pass: 'Passed' }
export const tests = { passed: counts.pass, total: planned, groups: [] }
for (const [status, label] of Object.entries(labels)) {
  const cases = Object.keys(linked).filter(key => linked[key] === status)
  if (cases.length !== counts[status]) throw new Error('Inconsistent FTLC test count for ' + status)
  if (status !== 'pass' && cases.length) tests.groups.push({ label, cases })
}

const timings = JSON.parse(checked('summary.json'))
const outcomes = { faster: 0, slower: 0, overlap: 0 }
for (const row of timings) {
  if (row.profile !== 'ftlc' || row.pairs !== pairs) throw new Error('Unexpected FTLC timing row')
  outcomes[row.ratio_min > 1 ? 'faster' : row.ratio_max < 1 ? 'slower' : 'overlap']++
}
export const results = { total: timings.length, ...outcomes }
export const calls = [
  ['strlen', 4096, '4 KiB string'],
  ['strtol-decimal', 0, 'Decimal integer'],
  ['strtod-decimal', 0, 'Decimal float'],
  ['memmove-overlap', 4096, '4 KiB overlap']
].map(([key, size, input]) => {
  const row = timings.find(r => r.case === key && r.bytes === size)
  const values = [row.baseline_ns, row.nelibc_ns]
  return { name: key.split('-')[0], input, values, max: Math.max(...values), ratio: row.speedup,
    outcome: row.ratio_min > 1 ? 'faster' : row.ratio_max < 1 ? 'slower' : 'overlap' }
})

// Numeric CSV from build_times.py, one compile and link per profile per round.
const raw = checked('builds.csv').trim().split(/\r?\n/)
if (raw.shift() !== 'profile,cpu,round,order,elapsed_ns,bytes,checks') throw new Error('Unexpected compiler CSV')
const measurements = raw.map(line => {
  const [id, cpu, round, order, ns, bytes, checks] = line.split(',')
  return { id, cpu: +cpu, round: +round, order: +order, ms: +ns / 1e6, bytes: +bytes, checks: +checks }
})
const checks = JSON.parse(checked('checks.json'))['ftlc-nelibc'].result.checks
const labelsByProfile = [
  ['gcc', 'GCC', 'glibc', 'shared'],
  ['zig', 'Zig cc', 'glibc', 'shared'],
  ['tcc', 'TinyCC + Zig', 'glibc', 'shared'],
  ['zig-musl', 'Zig cc', 'musl', 'static'],
  ['cosmo', 'CosmoCC', 'Cosmopolitan', 'static'],
  ['ftlc', 'FTLC', 'Built-in libc', 'static']
]
if (measurements.length !== rounds * labelsByProfile.length ||
    run.date_utc.slice(0, 10) !== date) throw new Error('Incomplete compiler run')
export const compilers = labelsByProfile.map(([id, name, runtime, linkage]) => {
  const rows = measurements.filter(sample => sample.id === id)
  if (rows.length !== rounds || new Set(rows.map(x => x.round)).size !== rounds ||
      rows.some(x => x.round < 1 || x.round > rounds || x.cpu !== manifest.cpu ||
        x.checks !== checks || !(x.ms > 0 && x.bytes > 0))) {
    throw new Error('Unmatched compiler samples for ' + id)
  }
  const ms = rows.map(x => x.ms).sort((a,b) => a - b)
  const sizes = rows.map(x => x.bytes).sort((a,b) => a - b)
  const median = a => (a[Math.floor((rounds - 1) / 2)] + a[Math.floor(rounds / 2)]) / 2
  return { id, name, runtime, linkage, version: run.versions[id], bytes: median(sizes),
    byteMin: sizes[0], byteMax: sizes.at(-1), time: median(ms), min: ms[0], max: ms.at(-1) }
})
export const metrics = [
  { label: 'Build time', unit: 'ms', key: 'time', max: Math.max(...compilers.map(x => x.time)) },
  { label: 'File size', unit: 'KiB', key: 'bytes', max: Math.max(...compilers.map(x => x.bytes)) }
]
export const checkCount = checks.toLocaleString('en-US')
