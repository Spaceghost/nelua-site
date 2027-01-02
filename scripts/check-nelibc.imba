# Check the actual Cloudflare assets at both /nelibc/ and /nelua/nelibc/.
# The data module validates the raw samples and totals during the same run.
import assert from 'node:assert/strict'
import { existsSync, readFileSync } from 'node:fs'
import { definitionIndex } from '../src/nelibc-definitions.imba'
import * as report from '../src/nelibc-data.imba'
import * as ftlc from '../src/nelibc-ftlc.imba'

def read path
	readFileSync('build/site' + path, 'utf8')

for prefix in ['/','/nelua/']
	const path = prefix + 'nelibc/'
	const html = read(path + 'index.html')
	const coverage = JSON.parse(read(prefix + 'assets/nelibc-coverage-profiles.json'))
	const ids = Array.from(html.matchAll(/\sid="([^"]+)"/g), do(m) m[1])
	assert.equal(ids.length, new Set(ids).size, 'Duplicate id in ' + path)
	assert.ok(!html.match(/<(script(?! [^>]*src=)|style)\b| style="/), 'Inline content in ' + path)
	assert.ok(!html.match(/NaN|Infinity|>undefined</), 'Invalid data in ' + path)
	assert.ok(html.includes(report.when) and html.includes(report.commit), 'Missing evidence in ' + path)
	assert.ok(html.includes('data-added="' + report.added.join(' ') + '"'), 'Missing addition filter')
	assert.ok(html.includes('data-names="' + ftlc.coverage.names.join(' ') + '"'), 'Missing FTLC names')
	for name in ['strfmon','strfmon_l']
		assert.ok(report.added.includes(name), name)
	for text in ['Total 1234.50', 'Summe 1.234,50 €', 'Summe 1234.50', 'examples/receipt.nelua', 'make build/receipt', 'make build/report', 'LC_MONETARY=C', report.meta.standalone_commit]
		assert.ok(html.includes(text), text)
	for name in ['receipt','report','incremental','ftlc_dlopen']
		assert.ok(html.includes('/examples/' + name + '.nelua'), name)
		assert.ok(!html.includes('/examples/' + name + '.c'), name)
	assert.ok(html.includes('/benchmarks/comparison/consumer.nelua'))
	assert.equal(html.split('class="money-stats"').length - 1, report.meta.monetary.hosts.length)
	for host in report.meta.monetary.hosts
		assert.ok(html.includes('monetary-' + host.id + '.csv'))
	const audit = JSON.parse(read(prefix + 'assets/nelibc-sources.json'))
	const index = JSON.parse(read(prefix + 'assets/nelibc-definitions.json'))
	const sources = definitionIndex(index, audit.current.revision)
	assert.ok(ids.includes('source-data') and html.includes('data-revision="' + index.revision + '"'))
	assert.ok(html.includes(prefix + 'assets/nelibc-definitions.json?v='))
	assert.ok(html.includes('Source index · ' + report.count(sources.size)))
	assert.match(sources.get('strtol')[0], /^src\/stdlib_int\.nelua#L\d+$/)
	assert.ok(html.includes('/blob/' + index.revision + '/' + sources.get('strtol')[0]))
	assert.ok(sources.get('memcpy').some(do(path) path.includes('.S#L')))
	assert.ok(sources.get('memcpy').some(do(path) path.includes('.nelua#L')))
	assert.deepEqual(sources.get('cabs'), ['src/complex_abi.nelua'])
	assert.deepEqual(sources.get('setgid'), ['src/credential_adapter.nelua'])
	assert.ok(!sources.has('alloca'))
	assert.throws(do() definitionIndex(index, '0'.repeat(40)))
	for paths in [[], ['src/a.nelua','src/a.nelua'], ['src/../file.nelua'], ['src/a.c'], ['src/a.S#L0'], ['https://example.org/a.nelua']]
		const invalid = {revision: index.revision, files: {test: paths}}
		assert.throws(do() definitionIndex(invalid, index.revision))
	assert.equal(audit.current.totals.C.files, 0)
	assert.equal(audit.current.totals['Private header'].files, 0)
	for file in ['include/stdlib.h', 'src/stdlib_int.nelua']
		assert.ok(html.includes('/blob/' + audit.current.revision + '/' + file), "Missing {file} in {path}")
	const inventory = JSON.parse(read(prefix + 'assets/nelibc-inventory.json'))
	const current = inventory.current
	assert.ok(html.includes('id="tracked-callers" data-revision="' + current.revision + '"'))
	assert.ok(html.includes('/blob/' + current.revision + '/tools/integer_checks.nelua'))
	assert.ok(!html.includes('/tools/integer_checks.h'))
	assert.ok(html.includes('/assets/nelibc-inventory.json'))
	for area in ['src','tools','examples','benchmarks']
		assert.ok(html.includes('/tree/' + current.revision + '/' + area), area)
	for point in [inventory.before,current]
		let total = 0
		for row in Object.values(point.files)
			total += row.c
		assert.ok(html.includes('width="' + total + '" height="1"'), point.revision)
	for anchor in ['implementation', 'tracked-callers', 'source-breakdown', 'source-walk', 'memchr']
		assert.ok(ids.includes(anchor), "Missing #{anchor} in {path}")
	for data in [audit.before, audit.current]
		assert.ok(html.includes(data.revision), "Missing source revision in {path}")
		const lines = data.totals.Nelua.lines + data.totals.Assembly.lines + data.totals.C.lines
		assert.ok(html.includes('viewBox="0 0 ' + lines + ' 1"'), 'Source chart scale in ' + path)
	for host in ['fedora', 'bak']
		assert.ok(html.includes('memchr-20270102/' + host + '.csv'))
	assert.equal(coverage.source_commit, report.commit)
	assert.equal(coverage.comparison, report.base.replace('/nelua/', prefix) + 'coverage.json')
	for item in Array.from(html.matchAll(/\s(?:href|src)="([^"]+)"/g), do(m) m[1])
		continue if item.startsWith('https://') or item.startsWith('mailto:')
		const target = new URL(item, 'https://nelua.tech' + path)
		assert.equal(target.pathname.startsWith('/nelua/'), prefix == '/nelua/', item)
		const file = target.pathname + (target.pathname.endsWith('/') ? 'index.html' : '')
		assert.ok(existsSync('build/site' + file), "Missing file for {item}")
		if target.hash
			assert.ok(read(file).includes(' id="' + target.hash.slice(1) + '"'), "Missing destination {item}")
	for attr in ['data-select','aria-controls','for']
		for match in Array.from(html.matchAll(new RegExp(' ' + attr + '="([^"]+)"','g')))
			assert.ok(ids.includes(match[1]), "Missing {attr} target {match[1]}")
	const radios = Array.from(html.matchAll(/<input [^>]*type="radio"[^>]*>/g), do(m) m[0])
	for group in ['build-mode','census-mode','timing-mode','format-mode','compiler-mode','receipt-mode','money-mode']
		const inputs = radios.filter(do(tag) tag.includes('name="' + group + '"'))
		assert.ok(inputs.length >= 2, group)
		assert.equal(inputs.filter(do(tag) tag.includes(' checked=')).length, 1, group)
		for input in inputs
			const id = input.match(/\sid="([^"]+)"/)[1]
			assert.ok(html.includes('for="' + id + '"') and input.includes('aria-controls="' + id + '-view"'), id)
	assert.equal(html.split(' data-case="').length - 1, report.results.length)
	# The compact layout places each pair of bars below its label and ratio.
	const runtimeViews = radios.filter(do(input) input.includes('name="timing-mode"')).length
	const formatViews = radios.filter(do(input) input.includes('name="format-mode"')).length
	const searches = report.results.filter(do(row) row.profile == 'glibc' and row.case == 'strstr-tail')
	assert.ok(searches.length and ids.includes('glibc-search'))
	assert.equal(html.split('class="bar-pair"').length - 1, runtimeViews * report.groups.length + formatViews * 3 + searches.length)
	const lab = read(path + 'performance/index.html')
	for id in ['sizes','map-highlights','size-maps','map-score','map-machine','map-excluded']
		assert.ok(lab.includes('id="' + id + '"'), id)
	for profile in report.groups
		const table = html.split('data-benchmark-profile="' + profile.id + '"')[1].split('</details>')[0]
		for result in ['faster','slower','overlap']
			assert.equal(table.split('data-outcome="' + result + '"').length - 1, profile[result], profile.id)
	const overview = read(prefix + 'performance/index.html')
	assert.ok(overview.includes(report.timingWhen) and overview.includes("Browse {report.results.length} results"))
	console.log("Checked {path} · {report.count(report.total)} names, {radios.length} views, {report.results.length} timing rows")
