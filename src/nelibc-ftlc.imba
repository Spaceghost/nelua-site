import assert from 'node:assert/strict'
import * as report from './nelibc-data.imba'

export const base = report.ftlcBase
export const date = report.timingDate
export const machine = report.machine
export const version = report.ftlcVersion
export const revision = report.ftlc.source_base
export const pairs = report.pairs
export const checkCount = report.count(report.checks)
const run = report.ftlc.build_comparison
export const rounds = run.rounds
assert.ok(report.ftlc.files_sha256['builds.csv'])
assert.equal(run.archive_sha256.ftlc, report.ftlc.archive_sha256.ftlc)
assert.equal(run.archive_sha256.gcc, report.paired.archive_sha256.glibc)
assert.equal(run.archive_sha256['zig-musl'], report.paired.archive_sha256.musl)
assert.equal(run.archive_sha256.cosmo, report.paired.archive_sha256.cosmopolitan)
assert.equal(run.source_sha256, report.ftlc.benchmark_sha256)
export const buildDate = run.date_utc.slice(0,10)
assert.ok(Math.abs(Date.parse(run.date_utc) - Date.parse(report.ftlc.date_utc)) < 3600000)
const records = report.read(base + 'checks.json')
report.checkConsumer(records['ftlc-baseline'])
report.checkConsumer(records['ftlc-nelibc'])

# FTLC records definitions per member. Only the archive has been inventoried.
const inventory = report.read(base + 'coverage.json').ftlc
export const coverage = {names: inventory.exports, count: inventory.nelibc_exports, total: inventory.inventory_total}
const reference = new Set(report.inventory.indices.map(do(index) report.explorer.rows[index][0]))
assert.equal(coverage.total, reference.size)
assert.equal(new Set(coverage.names).size, coverage.count)
assert.equal(coverage.names.length, coverage.count)
assert.ok(coverage.names.every(do(name) reference.has(name)))

const corpus = report.read(base + 'conformance.json')
const native = corpus.tests['ftlc-baseline']
const linked = corpus.tests['ftlc-nelibc']
const counts = report.validateCorpus(corpus, 'ftlc-nelibc', linked)
const before = report.validateCorpus(corpus, 'ftlc-baseline', native)
assert.deepEqual(Object.keys(native).sort(), Object.keys(linked).sort())
const changed = Object.keys(native).filter(do(key) native[key] != linked[key])
export const tests = { passed: counts.pass, alone: before.pass, total: report.planned, groups: [], changed }
for status in Object.keys(report.statuses)
	continue if status == 'pass' or counts[status] == 0
	const cases = Object.keys(linked).filter(do(key) linked[key] == status)
	tests.groups.push({label: report.statuses[status], cases})

const group = report.groups.find(do(item) item.id == 'ftlc')
export const results = {total: group.rows.length, faster: group.faster, slower: group.slower, overlap: group.overlap}
const examples = [
	['strlen', 4096, '4 KiB string']
	['strtol-decimal', 0, 'Decimal integer']
	['strtod-decimal', 0, 'Decimal float']
	['memmove-overlap', 4096, '4 KiB overlap']
]
export const calls = examples.map(do(item)
	const [key, bytes, input] = item
	const row = report.timing('ftlc', key, bytes)
	const values = [row.baseline_ns, row.nelibc_ns]
	{name: key.split('-')[0], input, values, max: Math.max(...values), ratio: row.speedup, outcome: report.outcome(row)})

# Each round compiles one consumer per profile. Count a measurement only
# when it has actually produced and run the checked program.
const rows = report.file(base + 'builds.csv').trim().split(/\r?\n/)
assert.equal(rows.shift(), 'profile,cpu,round,order,elapsed_ns,bytes,checks')
const measurements = rows.map(do(line)
	const [id, cpu, round, order, ns, bytes, checks] = line.split(',')
	{ id, cpu: Number(cpu), round: Number(round), order: Number(order), ms: Number(ns) / 1e6, bytes: Number(bytes), checks: Number(checks) })
const profiles = [
	['gcc', 'GCC', 'glibc', 'shared']
	['zig', 'Zig cc', 'glibc', 'shared']
	['tcc', 'TinyCC + Zig', 'glibc', 'shared']
	['zig-musl', 'Zig cc', 'musl', 'static']
	['cosmo', 'CosmoCC', 'Cosmopolitan', 'static']
	['ftlc', 'FTLC', 'Built-in libc', 'static']
]
assert.equal(measurements.length, rounds * profiles.length)
assert.equal(new Set(measurements.map(do(row) [row.round,row.order].join('/'))).size, measurements.length)
export const compilers = profiles.map(do(profile)
	const [id, name, runtime, linkage] = profile
	const samples = measurements.filter(do(row) row.id == id)
	assert.equal(samples.length, rounds)
	assert.equal(new Set(samples.map(do(row) row.round)).size, rounds)
	for row in samples
		assert.ok(Number.isInteger(row.round) and row.round >= 1 and row.round <= rounds and row.cpu == report.ftlc.cpu)
		assert.ok(Number.isInteger(row.order) and row.order >= 1 and row.order <= profiles.length)
		assert.ok(row.ms > 0 and row.bytes > 0 and row.checks == report.checks)
	const ms = samples.map(do(row) row.ms)
	const bytes = samples.map(do(row) row.bytes)
	{ id, name, runtime, linkage, version: run.versions[id], bytes: report.median(bytes), byteMin: Math.min(...bytes), byteMax: Math.max(...bytes), time: report.median(ms), min: Math.min(...ms), max: Math.max(...ms) })
export const metrics = [
	{ label: 'Build time', unit: 'ms', key: 'time', max: Math.max(...compilers.map(do(row) row.time)) }
	{ label: 'File size', unit: 'KiB', key: 'bytes', max: Math.max(...compilers.map(do(row) row.bytes)) }
]
