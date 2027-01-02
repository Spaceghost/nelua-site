import assert from 'node:assert/strict'
import { definitionIndex } from '../nelibc-definitions.imba'
import { examples } from './nelibc-update.imba'
import { count, fixed, median, read, file } from '../nelibc-data.imba'

const inventory = '/nelua/assets/nelibc-sources.json'
const audit = read(inventory)
export const revision = audit.current.revision
const definitions = definitionIndex(read('/nelua/assets/nelibc-definitions.json'), revision)
export const mapped = definitions.size
const before = audit.before.totals
const now = audit.current.totals
const repo = 'https://github.com/Spaceghost/nelibc'
export const source = repo + '/blob/' + audit.current.revision
const when = new Date(audit.date).toLocaleDateString('en-GB', {day: 'numeric', month: 'short', year: 'numeric', timeZone: 'UTC'})
const programs = [
	['receipt', 'Format a price with a translated label.', 'make build/receipt && LC_ALL=C ./build/receipt']
	['report', 'Look up a diagnostic or use its English fallback.', 'make build/report && ./build/report']
	['incremental', 'Read the number 42, then check which functions were linked.', 'make dogfood-gcc']
	['ftlc_dlopen', 'Load a shared parser and read its result.', 'make smoke-ftlc-dlopen']
]
const languages = ['Nelua', 'Assembly', 'C']
const rowsByLanguage = ['Nelua', 'Assembly', 'C', 'Private header', 'Public header']
const searchDate = '2 Jan 2027'
for snapshot in [audit.before, audit.current]
	assert.match(snapshot.revision, /^[0-9a-f]{40}$/)
	for name in rowsByLanguage
		const values = snapshot.totals[name]
		for n in [values.files, values.lines]
			assert.ok(Number.isSafeInteger(n) and n >= 0)
		assert.equal(values.lines == 0, values.files == 0)

const tallyPath = '/nelua/assets/nelibc-inventory.json'
const tally = read(tallyPath)
const areas = ['src','examples','benchmarks','tools']
const snapshot = tally.current
const caller = repo + '/blob/' + snapshot.revision
for point in [tally.before, snapshot]
	assert.match(point.revision, /^[0-9a-f]{40}$/)
	assert.match(point.date, /^\d{4}-\d{2}-\d{2}$/)
	assert.deepEqual(Object.keys(point.files).sort(), areas.concat(['include']).sort())
	for area in areas.concat(['include'])
		for key in ['nelua','c','S','h']
			const n = point.files[area][key]
			assert.ok(Number.isSafeInteger(n) and n >= 0)
	assert.equal(point.files.include.c + point.files.include.nelua, 0)
assert.equal(tally.before.revision, audit.before.revision)
assert.equal(snapshot.files.src.nelua, now.Nelua.files)
assert.equal(snapshot.files.src.c, now.C.files)
assert.equal(snapshot.files.src.S, now.Assembly.files)
assert.equal(snapshot.files.include.h, now['Public header'].files)

def cFiles point
	let total = 0
	for area in areas
		total += point.files[area].c
	total

const oldC = cFiles(tally.before)
const newC = cFiles(snapshot)
assert.equal(newC, snapshot.files.tools.c)

def callers
	<details id="tracked-callers" data-revision=snapshot.revision>
		<summary> "Tracked .c files · {oldC} → {newC}"
		<p>
			if newC
				"All {newC} remaining .c files live in "
				<code> 'tools/'
				'. These include test programs, benchmarks and a sample Linux host for the library.'
			else
				'Tests, probes and performance tools now call the library from Nelua too.'
		<div className="caller-counts">
			<div>
				<h3> 'Handwritten C across the project'
				for point, i in [tally.before, snapshot]
					const total = cFiles(point)
					<div className="mix-line">
						<a href="{repo}/tree/{point.revision}"> (i == 0 ? 'Earlier' : 'Current') + ' · ' + point.revision.slice(0,7)
						<b> total
					<svg html:class="caller-bar" aria-hidden="true" viewBox="0 0 {Math.max(oldC,newC)} 1" preserveAspectRatio="none">
						<rect x="0" y="0" width=total height="1">
				<a href=tallyPath> 'Download file counts (JSON) ↓'
			<table>
				<caption> 'Source files by directory'
				<thead>
					<tr>
						<th scope="col"> 'Folder'
						<th scope="col"> 'C then'
						<th scope="col"> 'C now'
						<th scope="col"> 'Nelua now'
				<tbody>
					for area in areas
						<tr>
							<th scope="row"><a href="{repo}/tree/{snapshot.revision}/{area}"> area + '/'
							<td> tally.before.files[area].c
							<td> snapshot.files[area].c
							<td> snapshot.files[area].nelua
		<p className="chart-note">
			"{new Date(snapshot.date).toLocaleDateString('en-GB', {day:'numeric',month:'short',year:'numeric',timeZone:'UTC'})} · Counts cover .c and .nelua files in Git. Several programs can share one helper. To see which functions you can use, check "
			<a href="#coverage"> 'API coverage'
			'.'

def lines data
	data.Nelua.lines + data.Assembly.lines + data.C.lines

def composition data, label, revision
	<div className="mix-row">
		<div className="mix-line">
			<a href="{repo}/tree/{revision}/src"> "{label} · {revision.slice(0,7)}"
			<span> "{count(lines(data))} lines"
		<svg html:class="mix-bar" viewBox="0 0 {lines(data)} 1" preserveAspectRatio="none" aria-hidden="true">
			let offset = 0
			for name, i in languages
				const width = data[name].lines
				<rect html:class="mix-{i}" x=offset y="0" height="1" width=width>
				offset += width

# Each file records nine rotations over all three implementations, six
# buffer sizes and four match positions. Reject partial or duplicated runs.
def results host, label
	const path = "/nelua/assets/memchr-20270102/{host}.csv"
	const rows = file(path).trim().split('\n')
	assert.equal(rows.shift(), 'round,compiler,libc,implementation,function,size_bytes,case,iterations,median_ns_per_call')
	assert.equal(rows.length, 9 * 3 * 6 * 4)
	const series = new Map
	for row in rows
		const [round, cc, libc, variant, fn, bytes, pos, iterations, ns] = row.trim().split(',')
		assert.equal(cc, 'GCC')
		assert.equal(libc, 'glibc')
		assert.equal(fn, 'memchr')
		assert.ok(Number(ns) > 0 and Number.isFinite(Number(ns)) and Number(iterations) > 0)
		assert.match(round, /^[1-9]$/)
		const key = "{variant}-{bytes}-{pos}"
		unless series.has(key)
			series.set(key, new Map)
		const bucket = series.get(key)
		assert.ok(!bucket.has(round))
		bucket.set(round, Number(ns))
	const timings = []
	for size in [64, 1024, 2048, 4096, 8192, 65536]
		for position in ['first', 'middle', 'last', 'absent']
			const cells = ['before', 'current', 'host'].map(do(kind)
				const bucket = series.get("{kind}-{size}-{position}")
				assert.equal(bucket.size, 9)
				median(Array.from(bucket.values()))
			)
			if size == 1024 and (position == 'first' or position == 'absent')
				timings.push({label: position == 'first' ? 'First byte' : 'No match', values: cells})
	{label, path, timings}

const machines = [
	results('fedora', 'Fedora · Core i7-9700K · GCC 16.2 · CPU 2')
	results('bak', 'bak · Core i5-10400 · GCC 12.2 · CPU 0')
]

def search
	<details id="memchr">
		<summary> 'What changed in a real function?'
		<p>
			<code> 'memchr'
			' looks for a byte in memory. If the first byte matches, the search can stop there. An earlier version could read into the next page and crash even after finding the answer. We checked the fix with a match right before a protected page.'
		<p>
			'For a 1 KiB buffer the first match got faster on both machines. Searching the whole buffer for a missing byte took a little longer.'
		<div className="mix-bench">
			for host in machines
				<div>
					<table>
						<caption> host.label
						<thead>
							<tr>
								<th scope="col"> 'Match'
								<th scope="col"> 'Before'
								<th scope="col"> 'After'
								<th scope="col"> 'glibc'
						<tbody>
							for row in host.timings
								<tr>
									<th scope="row"> row.label
									for value in row.values
										<td> fixed(value)
					<a href=host.path> 'All 648 measurements (CSV) ↓'
		<p className="chart-note">
			"{searchDate} · GCC/glibc · median nanoseconds per call over nine rounds. Lower is faster. The memory implementation changed from "
			<a href="{repo}/tree/{audit.before.revision}"> audit.before.revision.slice(0,7)
			' to '
			<a href="{repo}/commit/{audit.search}"> audit.search.slice(0,7)
			'.'

export def sources
	<section className="chapter" id="implementation" aria-labelledby="mix-heading">
		<p className="chapter-label"> 'Inside the runtime'
		<h2 id="mix-heading"> 'How much is written in Nelua?'
		<p className="lead">
			"Your C program can still call the same functions. Inside "
			<code> 'src/'
			", {now.Nelua.files} Nelua modules handle work such as parsing numbers, looking up names and managing threads. The other {now.Assembly.files} files are assembly."
		<figure className="panel mix-figure">
			<div className="mix-summary">
				<strong> "{(100 * now.Nelua.lines / lines(now)).toFixed(1)}%"
				<span> 'of runtime source lines are Nelua'
				<p> "{count(now.Nelua.lines)} of {count(lines(now))} lines · {when}"
			<div className="mix-charts">
				composition(before, 'Earlier', audit.before.revision)
				composition(now, 'Current', audit.current.revision)
				<ul className="key">
					for name, i in languages
						<li>
							<span html:class="swatch mix-{i}">
							name
							<b> count(now[name].lines)
			<figcaption>
				<strong> "Handwritten C in src/ · {before.C.files} files → {now.C.files}"
				' · '
				'Assembly switches stacks, places system call arguments in registers and speeds up memory operations.'
		callers()
		<details id="source-walk">
			<summary> 'Where does C still come in?'
			<p>
				"The {now['Public header'].files} public headers describe types, function signatures and macros. Even small operations like counting CPUs in a set now call "
				<a href=(source + '/src/bitsets.nelua')> 'Nelua helpers'
				'. Link the standalone archive that matches your headers.'
			<p>
				'The four examples and the comparison program are written in Nelua. The compiler generates C under '
				<code> 'build/'
				'. GCC, Zig and other compilers use that output to check the same public interface your program uses.'
			<p>
				'Follow '
				<code> 'strtol("42 requests", &end, 10)'
				' from a C program into Nelua. The result is 42 and the pointer stops at the space, so the caller can read what comes next.'
			<div className="resource-links">
				<a href=(source + '/include/stdlib.h')> '1. C declaration'
				<a href=(source + '/' + definitions.get('strtol')[0])> '2. Nelua implementation'
				<a href=(caller + '/tools/integer_checks.nelua')> '3. Caller checks'
		<details id="nelua-examples">
			<summary> 'Try the library from Nelua'
			<p>
				'Pick a program and run its command from the repository root. Each example calls the public functions through '
				<code> 'cimport'
				'.'
			<div className="table-wrap" html:role="region" html:tabindex="0" aria-label="Example source files and commands">
				<table>
					<caption> 'Four Nelua programs and the calls they exercise'
					<thead>
						<tr>
							<th scope="col"> 'Example'
							<th scope="col"> 'What to look for'
							<th scope="col"> 'Build and run'
					<tbody>
						for row in programs
							<tr>
								<th scope="row"><a href=(examples + '/examples/' + row[0] + '.nelua')> row[0] + '.nelua'
								<td> row[1]
								<td><code> row[2]
			<p>
				'Use Nelua and GCC on Linux x86-64. The loader example also needs FTLC 0.6.2. '
				<a href="#receipt"> 'See the translated receipt →'
		<details id="source-breakdown">
			<summary> 'File counts, headers and the source check'
			<div className="mix-counts">
				<table>
					<caption> 'Source files by language and role'
					<thead>
						<tr>
							<th scope="col"> 'Source'
							<th scope="col"> 'Earlier'
							<th scope="col"> 'Current'
							<th scope="col"> 'Lines now'
					<tbody>
						for name in rowsByLanguage
							<tr>
								<th scope="row"> name
								<td> count(before[name].files)
								<td> count(now[name].files)
								<td> count(now[name].lines)
			<p>
				'We count physical lines in the Nelua, assembly and C files under '
				<code> 'src/'
				', including generated constants, comments and blank lines. Headers, tests, examples and C generated during compilation are outside the percentage. For function availability, see '
				<a href="#coverage"> 'API coverage'
				'.'
			<p>
				'Run '
				<code> 'make source-check'
				' to check for embedded C, unreviewed assembly, C function bodies in headers and build artifacts in Git. Run '
				<code> 'make standalone-headers-check'
				' to parse each header on its own in C11 and C++17.'
			<div className="resource-links">
				<a href=inventory> 'Source counts (JSON)'
				<a href=(source + '/docs/source-languages.md')> 'Counting rules'
				<a href=(source + '/tools/native-sources.tsv')> 'Reviewed files'
		search()
