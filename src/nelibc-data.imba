# Coverage and timing snapshots have independent dates and source revisions.
# Check the published inputs before turning them into charts.
import { readFileSync } from 'node:fs'
import { createHash } from 'node:crypto'
import assert from 'node:assert/strict'

const stamp = '20270102'
export const base = "/nelua/assets/comparison-{stamp}-locales/"
# The before/after formatting experiment keeps its own source pair and date.
export const formatBase = '/nelua/assets/comparison-20270102/'
const current = JSON.parse(readFileSync('public/nelua/assets/nelibc-current.json', 'utf8'))
assert.match(current.directory, /^nelibc-[a-f0-9]{7,40}$/)
export const ftlcBase = "/nelua/assets/{current.directory}/"

export def file path
	readFileSync('public' + path, 'utf8')

export def read path
	JSON.parse(file(path))

export def median values
	const sorted = values.slice().sort(do(a, b) a - b)
	const mid = sorted.length / 2
	(sorted[Math.floor(mid)] + sorted[Math.ceil(mid) - 1]) / 2

export def fixed n
	n.toLocaleString('en-US', {minimumFractionDigits: 2, maximumFractionDigits: 2})

export def count n
	n.toLocaleString('en-US')

export def outcome row
	return 'faster' if row.ratio_min > 1
	return 'slower' if row.ratio_max < 1
	'overlap'

def manifest path, census = false
	const data = read(path + 'manifest.json')
	assert.ok(Number.isFinite(Date.parse(data.date_utc)))
	assert.match(data.source_base, /^[a-f0-9]{40}$/)
	# Incus can assign a different CPU set to a new paired run.
	# The other profiles and every build row must agree with this CPU.
	if path == ftlcBase
		assert.ok(Number.isSafeInteger(data.cpu) and data.cpu >= 0)
	else
		assert.equal(data.cpu, 0)
	const required = ['checks.json', 'coverage.json', 'conformance.json', 'deltas.json']
	if census
		required.push('standalone.json', 'fedora.json', 'monetary-bak.csv', 'monetary-fedora.csv')
	else
		required.push('summary.json', 'summary.csv', 'raw.csv')
	for name in required
		assert.ok(data.files_sha256[name], "No digest for {path}{name}")
	for name in Object.keys(data.files_sha256)
		assert.match(name, /^[a-z0-9-]+[.](json|csv)$/)
		const digest = createHash('sha256').update(file(path + name)).digest('hex')
		assert.equal(digest, data.files_sha256[name], "Data changed in {path}{name}")
	data

export const meta = manifest(base, true)
export const formatMeta = manifest(formatBase)
export const ftlc = manifest(ftlcBase)
export const date = meta.date_utc.slice(0,10)
assert.equal(date.replaceAll('-', ''), stamp)
assert.equal(formatBase, "/nelua/assets/comparison-{formatMeta.date_utc.slice(0,10).replaceAll('-', '')}/")
export const timingDate = ftlc.date_utc.slice(0,10)
assert.ok(ftlc.source_base.startsWith(current.directory.slice(7)))
const formatDate = do(value) new Date(value).toLocaleDateString('en-GB', { day: 'numeric', month: 'short', year: 'numeric', timeZone: 'UTC' })
export const when = formatDate(meta.date_utc)
export const formatWhen = formatDate(formatMeta.date_utc)
export const timingWhen = formatDate(ftlc.date_utc)
export const commit = meta.source_commit
export const machine = (ftlc.host_label || 'bak') + ' · ' + ftlc.cpu_model.replaceAll('(R)', '').replaceAll('(TM)', '').split(' CPU @')[0] + ' · CPU ' + ftlc.cpu
export const pairs = ftlc.pairs
export const coverage = read(base + 'coverage.json')
export const corpus = read(base + 'conformance.json')
export const changes = read(base + 'deltas.json')
export const explorer = read('/nelua/assets/nelibc-coverage-profiles.json')
export const inventory = explorer.inventories.find(do(item) item.id == 'musl-1.2.5')
export const total = inventory.indices.length
export const programs = read(base + 'checks.json')
const timingChecks = read(ftlcBase + 'other-checks.json')
export const checks = timingChecks['glibc-nelibc'].result.checks
export const planned = corpus.profiles['glibc-nelibc'].planned
export const labels = {standalone: 'Standalone', glibc: 'glibc', musl: 'musl / Zig', cosmopolitan: 'Cosmopolitan', ftlc: 'FTLC'}
export const hybrids = ['glibc', 'musl', 'cosmopolitan']
export const statuses = {pass: 'Pass', build_failure: 'Build error', link_failure: 'Link error', runtime_failure: 'Runtime failure', timeout: 'Timeout', not_run: 'Not run'}

assert.equal(commit, meta.source_base)
assert.equal(commit, explorer.source_commit)
assert.equal(date, explorer.generated)
assert.equal(explorer.comparison, base + 'coverage.json')
assert.ok(Number.isInteger(pairs) and pairs > 0)
assert.match(ftlc.benchmark_sha256, /^[a-f0-9]{64}$/)
export const paired = ftlc.other
const version = /^ftlc ([0-9.]+) /.exec(ftlc.compiler_versions.ftlc)
assert.ok(version)
export const ftlcVersion = version[1]
assert.ok(Math.abs(Date.parse(paired.date_utc) - Date.parse(ftlc.date_utc)) < 3600000)
for key in ['source_base', 'benchmark_sha256', 'pairs', 'cpu', 'cpu_model']
	assert.equal(paired[key], ftlc[key])
for name in ['other-summary.json', 'other-summary.csv', 'other-raw.csv', 'other-checks.json']
	assert.ok(ftlc.files_sha256[name])
assert.equal(ftlc.nelua_commit, meta.nelua_commit)
# The timing pointer can advance independently of the static census.
for snapshot in [ftlc, meta]
	assert.match(snapshot.reference_sha256, /^[a-f0-9]{64}$/)
if ftlc.source_base == commit
	assert.equal(ftlc.reference_sha256, meta.reference_sha256)
assert.equal(meta.explorer_sha256, createHash('sha256').update(file('/nelua/assets/nelibc-coverage-profiles.json')).digest('hex'))
assert.ok(formatMeta.files_sha256['format-15.csv'])
assert.equal(formatMeta.format_comparison.after, formatMeta.source_commit)
assert.equal(formatMeta.format_comparison.cpu, formatMeta.cpu)
assert.equal(formatMeta.explorer_sha256, createHash('sha256').update(file(formatBase + 'explorer.json')).digest('hex'))
assert.match(meta.standalone_commit, /^[a-f0-9]{40}$/)
assert.equal(meta.monetary.source_commit, meta.standalone_commit)
assert.ok(Number.isInteger(meta.monetary.samples) and meta.monetary.samples > 0)
assert.deepEqual(meta.monetary.hosts.map(do(host) host.id), ['fedora','bak'])
assert.equal(meta.libc_test_commit, corpus.libc_test_commit)
assert.equal(ftlc.libc_test_commit, corpus.libc_test_commit)
assert.ok(checks > 0 and planned > 0)

# Verify counts against both the export lists and the explorer's index.
export const profiles = ['standalone', ...hybrids].map(do(id)
	const item = coverage[id]
	const selected = explorer.profiles.find(do(profile) profile.id == id)
	const name = do(i) explorer.rows[i][0]
	const direct = new Set(item.exports)
	const wrapped = new Set(item.wrappers)
	const all = new Set([...direct, ...wrapped])
	const names = do(indices) new Set(indices.filter(do(i) inventory.indices.includes(i)).map(name))
	assert.equal(item.inventory_total, total)
	assert.equal(direct.size, item.nelibc_exports)
	assert.equal(all.size, direct.size + wrapped.size)
	assert.deepEqual(names(selected.owned), direct)
	assert.deepEqual(names(selected.wrapped or []), wrapped)
	const runtime = names(selected.runtime)
	const combined = new Set([...all, ...runtime]).size
	assert.equal(runtime.size, item.baseline_runtime_exports)
	assert.equal(combined, item.combined_runtime_exports)
	assert.deepEqual(new Set([...all].filter(do(name) !runtime.has(name))), new Set(item.added_runtime_exports))
	{ id, label: labels[id], direct: direct.size, wrappers: wrapped.size, owned: all.size, native: runtime.size, extra: combined - all.size, combined, missing: total - combined })

export def validateCorpus data, id, outcomes
	const totals = data.profiles[id]
	const names = Object.keys(outcomes)
	assert.equal(data.libc_test_commit, corpus.libc_test_commit)
	assert.equal(totals.planned, planned)
	assert.equal(names.length, planned)
	for status in Object.keys(statuses)
		assert.equal(names.filter(do(test) outcomes[test] == status).length, totals.counts[status], "{id} · {status}")
	assert.equal(Object.values(totals.counts).reduce((do(a,b) a + b), 0), planned)
	totals.counts

export def checkConsumer record, expected = checks
	assert.equal(record.exit, 0)
	assert.equal(record.result.failures, 0)
	assert.equal(record.result.checks, expected)

for id in hybrids
	checkConsumer(timingChecks[id + '-baseline'])
	checkConsumer(timingChecks[id + '-nelibc'])

export const tests = hybrids.map(do(id)
	const builds = ['baseline', 'nelibc'].map(do(kind)
		const key = id + '-' + kind
		const results = corpus.tests[key]
		const outcomes = {}
		for name in Object.keys(results)
			outcomes[name] = results[name].status
		checkConsumer(programs[key], programs['glibc-nelibc'].result.checks)
		{ outcomes, counts: validateCorpus(corpus, key, outcomes) })
	const [before, after] = builds
	const cases = Object.keys(before.outcomes)
	assert.deepEqual(cases.slice().sort(), Object.keys(after.outcomes).sort())
	const changed = do(a, b) cases.filter(do(name) a.outcomes[name] == 'pass' and b.outcomes[name] != 'pass').sort()
	assert.deepEqual(changed(before, after), changes[id].regressions.slice().sort())
	assert.deepEqual(changed(after, before), changes[id].improvements.slice().sort())
	{ id, name: labels[id], before: before.counts, after: after.counts, ...changes[id] })

# Recompute each published median and the range of its paired ratios.
# This CSV contains only compiler identifiers, case names and numbers.
def checkedTimings path, ids
	const rows = read(path + 'summary.json')
	const lines = file(path + 'raw.csv').trim().split(/\r?\n/)
	assert.equal(lines.shift(), 'profile,implementation,pair,order,case,family,bytes,ns_per_op,iterations')
	const raw = new Map
	for line in lines
		const [id, kind, index, order, key, family, bytes, ns, calls] = line.split(',')
		const token = [id, kind, index, key, bytes].join('/')
		assert.equal(order, Number(index) % 2 ? 'baseline/nelibc' : 'nelibc/baseline')
		assert.ok(ids.includes(id) and !raw.has(token) and Number(ns) > 0 and Number(calls) > 0, token)
		raw.set(token, Number(ns))
	for row in rows
		const token = [row.profile, row.case, row.bytes].join('/')
		assert.equal(row.pairs, pairs)
		const samples = do(kind)
			Array.from({length: pairs}, do(_, i)
				const name = [row.profile, kind, i + 1, row.case, row.bytes].join('/')
				const value = raw.get(name)
				assert.ok(raw.delete(name), "Missing {name}")
				value)
		const before = samples('baseline')
		const after = samples('nelibc')
		const ratios = before.map(do(value, index) value / after[index])
		const verify = do(actual, expected)
			assert.ok(Math.abs(actual - expected) <= expected * 1e-12, "Mismatched timing for {token}")
		verify(row.baseline_ns, median(before))
		verify(row.nelibc_ns, median(after))
		verify(row.speedup, median(ratios))
		verify(row.ratio_min, Math.min(...ratios))
		verify(row.ratio_max, Math.max(...ratios))
	assert.equal(raw.size, 0)
	rows

export const results = [...checkedTimings(ftlcBase + "other-", hybrids), ...checkedTimings(ftlcBase, ['ftlc'])]
export const groups = [...hybrids, 'ftlc'].map(do(id)
	const rows = results.filter(do(row) row.profile == id)
	const key = do(row) [row.case, row.bytes].join('/')
	assert.deepEqual(rows.map(key).sort(), results.filter(do(row) row.profile == 'glibc').map(key).sort())
	const number = do(kind) rows.filter(do(row) outcome(row) == kind).length
	{ id, label: labels[id], rows, faster: number('faster'), slower: number('slower'), overlap: number('overlap') })

export def timing id, name, size
	const found = results.find(do(row) row.profile == id and row.case == name and row.bytes == size)
	assert.ok(found, "Missing {name} {size} for {id}")
	found

const prior = read('/nelua/assets/comparison-20261227/coverage.json').standalone
const oldNames = new Set(prior.exports)
export const added = coverage.standalone.exports.filter(do(name) !oldNames.has(name))
assert.equal(prior.inventory_total, total)
assert.equal(oldNames.size + added.length, profiles[0].owned)
export const previousMissing = total - oldNames.size

# Only plain identifiers and integers occur in the profile shootout CSV.
export def sampleMedians path, samples, expectedCpu = meta.cpu
	const lines = file(path).trim().split(/\r?\n/)
	assert.equal(lines.shift(), 'case,profile,cpu,sample,calls,elapsed_ns,checksum')
	const timings = new Map
	const checks = new Map
	for line in lines
		const fields = line.split(',')
		assert.equal(fields.length, 7)
		const [name, id, cpu, sample, calls, elapsed, checksum] = fields
		const key = name + '/' + id
		const value = Number(elapsed) / Number(calls)
		const index = Number(sample)
		assert.ok(cpu == String(expectedCpu) and Number.isFinite(value) and value > 0 and Number(calls) > 0)
		assert.ok(Number.isInteger(index) and index >= 1 and index <= samples and checksum)
		const expected = calls + '/' + checksum
		checks.set(name, expected) unless checks.has(name)
		assert.equal(checks.get(name), expected)
		timings.set(key, new Map) unless timings.has(key)
		const group = timings.get(key)
		assert.ok(!group.has(index), "Duplicate sample for {key}")
		group.set(index, value)
	for key in Array.from(timings.keys())
		assert.equal(timings.get(key).size, samples, "Missing samples for {key}")
	do(name, id)
		const group = timings.get(name + '/' + id)
		assert.ok(group, "No timings for {name} / {id}")
		median(Array.from(group.values()))

# These test programs use only the standalone headers and archive. Keep
# their pass counts separate from the matched hybrid runtime pairs.
def standaloneResult result, id
	const score = do(suite)
		const names = Object.keys(suite)
		const issues = names.filter(do(name) suite[name] != 'pass').map(do(name) {name, status: suite[name]})
		{passed: names.length - issues.length, total:names.length, issues}
	const runtime = score(result.standalone)
	const api = score(result.api)
	assert.equal(runtime.total, planned)
	assert.equal(api.total, 78)
	assert.ok(Number.isInteger(result.headers) and result.headers > 0)
	{ id, label: id == 'gcc' ? 'GCC' : 'Zig', headers: result.headers, runtime, api }

def standaloneHost host, filename
	const data = read(base + filename)
	assert.equal(data.host, host)
	assert.equal(data.source_commit, meta.standalone_commit)
	assert.equal(data.date, date)
	assert.equal(data.libc_test_commit, corpus.libc_test_commit)
	const results = ['gcc','zig'].map(do(id) standaloneResult(data.profiles[id], id))
	assert.deepEqual(results[0].runtime, results[1].runtime)
	assert.equal(results[0].headers, results[1].headers)
	results

export const standalone = standaloneHost('bak', 'standalone.json')
export const fedora = standaloneHost('fedora', 'fedora.json')
for compiler, i in standalone
	assert.equal(fedora[i].headers, compiler.headers)
	assert.deepEqual(fedora[i].api, compiler.api)
	const failing = do(result) result.runtime.issues.map(do(issue) issue.name)
	assert.deepEqual(failing(fedora[i]).sort(), [...failing(compiler), 'regression/statvfs'].sort())
