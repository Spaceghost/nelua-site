import * as run from '../nelibc-data.imba'
import * as compiler from '../nelibc-ftlc.imba'
import { count, fixed, outcome } from '../nelibc-data.imba'

const total = run.total
const coverageModes = [...run.profiles, {
	id: 'ftlc'
	label: 'FTLC'
	owned: compiler.coverage.count
	extra: 0
	missing: total - compiler.coverage.count
}]
const formats = [
	['Record parser', 'parse-record', 0, 'Read a short record, convert two numbers and search the text. This combines several library calls.']
	['Copy 128 B', 'memcpy', 128, 'Copy 128 bytes between two aligned, separate buffers with memcpy.']
	['Read an integer', 'strtol-decimal', 0, 'Read 123456789 as a signed integer with strtol.']
	['Read a decimal', 'strtod-decimal', 0, 'Read 3.141592653589793 as a floating-point number with strtod.']
]
const percent = do(n) (100 * n / total).toFixed(1)
const series = ['owned', 'runtime', 'missing']

def track value, limit, color
	<svg html:class="meter" aria-hidden="true" viewBox="0 0 {limit} 10" preserveAspectRatio="none">
		<rect html:class="fill-track" width=limit height="10">
		<rect html:class="fill-{color}" width=value height="10">

# Use three repeating fills, clipping the last row at the exact count.
# The small screen layout uses half as many columns at the same dot size.
def tiles item, columns
	let start = 0
	const bands = [item.owned, item.extra, item.missing].map(do(n, index)
		const color = series[index]
		const id = "tiles-{item.id}-{color}-{columns}"
		const end = start + n
		const pieces = []
		while start < end
			const column = start % columns
			const full = !column and end - start >= columns
			const rows = full ? Math.floor((end - start) / columns) : 1
			const cells = Math.min(columns - column, end - start)
			pieces.push({x: column * 8, y: Math.floor(start / columns) * 8, width: cells * 8, height: rows * 8})
			start += cells * rows
		{ id, color, pieces }).filter(do(band) band.pieces.length)
	<svg html:class="census-grid grid-{columns}" viewBox="0 0 {columns * 8} {Math.ceil(total / columns) * 8}" aria-hidden="true">
		<defs>
			for band in bands
				<pattern html:id=band.id width="8" height="8" patternUnits="userSpaceOnUse">
					<rect html:class="fill-{band.color}" x=".6" y=".6" width="6.8" height="6.8" rx="1.3">
		for band in bands
			for piece in band.pieces
				<rect x=piece.x y=piece.y width=piece.width height=piece.height fill="url(#{band.id})">

export def census
	<section className="census panel" id="completion" aria-labelledby="census-title">
		<div className="census-heading">
			<h2 id="census-title"> 'API coverage'
			<span className="micro"> run.when
		<fieldset className="switcher census-mode">
			<legend className="visually-hidden"> 'Choose a build for the coverage chart'
			for item, i in coverageModes
				<input type="radio" name="census-mode" className="switch-input" html:id="census-mode-{i}" aria-controls="census-mode-{i}-view" html:checked=(i == 0 ? '' : null)>
				<label html:for="census-mode-{i}"> item.label
			for item, i in coverageModes
				const archive = item.id == 'ftlc'
				<div className="switch-view" html:id="census-mode-{i}-view">
					<div className="census-body">
						<div className="census-score">
							<strong>
								percent(item.owned)
								<span> '%'
							<p>
								<b> count(item.owned)
								" of {count(total)} names supplied by Nelibc"
							<p>
								if archive
									'The FTLC runtime is outside this count.'
								elif item.id == 'standalone'
									<a href="#changes"> "{run.added.length} new functions since 27 Dec →"
								else
									if item.wrappers
										"Includes {item.wrappers} linker wrappers. "
									"{item.label} supplies {count(item.extra)} more names."
						<div className="census-graphic">
							tiles(item,94)
							tiles(item,47)
							<ul className="key">
								<li>
									<span className="swatch fill-owned">
									'Nelibc'
									<b> count(item.owned)
								if item.extra
									<li>
										<span className="swatch fill-runtime">
										'Runtime only'
										<b> count(item.extra)
								<li>
									<span className="swatch fill-missing">
									(archive ? 'Outside archive' : 'Missing')
									<b> count(item.missing)
					<div className="census-foot">
						<span> 'One square per function in the musl 1.2.5 headers · Linux x86-64'
						<a href="#coverage"> 'Compare builds'
						<a href=(archive ? '#ftlc-data' : '#coverage-data') data-inspect=item.id> 'Browse functions →'

export def availability
	<div className="availability">
		<div className="table-wrap" html:role="region" html:tabindex="0" aria-label="Availability by runtime">
			<table>
				<caption> "{count(total)} names in musl 1.2.5 · Linux x86-64 · {run.when}"
				<thead>
					<tr>
						for label in ['Build','Nelibc','Runtime only','Combined','Missing']
							<th scope="col"> label
				<tbody>
					for item in run.profiles
						<tr>
							<td>
								<a data-inspect=item.id href="#coverage-data"> item.label
								<svg html:class="meter" aria-hidden="true" viewBox="0 0 {total} 10" preserveAspectRatio="none">
									<rect html:class="fill-owned" width=item.owned height="10">
									<rect html:class="fill-runtime" x=item.owned width=item.extra height="10">
									<rect html:class="fill-missing" x=item.combined width=item.missing height="10">
							<td>
								<strong> count(item.owned)
								<span> " ({percent(item.owned)}%)"
							<td> count(item.extra)
							<td> count(item.combined)
							<td> count(item.missing)
		<p className="chart-note">
			<a href="#ftlc"> 'FTLC'
			" has {compiler.coverage.count} names in its archive. The runtime has no comparable export list, so there’s no combined count."
		<details>
			<summary> 'How do we count an API?'
			<p> 'GCC, Zig and TinyCC define the same names in the standalone archives. In a hybrid build, either library can supply a function. If both have it, it counts once in the combined total.'
			<p>
				'Direct exports have the function’s name. A linker wrapper redirects a call to a Nelibc implementation, for example '
				<code> '--wrap=fread'
				' sends calls to '
				<code> '__wrap_fread'
				'. We count a wrapper only if the consumer uses it.'
			<div className="table-wrap" html:role="region" html:tabindex="0" aria-label="Direct exports and wrappers">
				<table>
					<caption> 'Exports from the measured archives'
					<thead>
						<tr>
							for label in ['Profile','Direct exports','Wrappers','Runtime alone','Added by Nelibc']
								<th scope="col"> label
					<tbody>
						for item in run.profiles
							<tr>
								<td> item.label
								for n in [item.direct, item.wrappers, item.native, item.combined - item.native]
									<td> count(n)
			<p> 'The baseline libraries are glibc with libm, Zig’s musl with libzigc and compiler_rt, and Cosmopolitan’s libcosmo.'

export def standaloneTests
	const common = run.standalone[0]
	const tests = common.runtime
	const fedora = run.fedora[0].runtime
	const crashes = tests.issues.filter(do(item) item.status == 'crash').length
	<div id="standalone-tests">
		<p className="chart-label"> "Standalone Linux x86-64 · bak · {run.when}"
		<div className="test-rows panel">
			<article className="test-pair">
				<h3> 'Runtime tests'
				<p className="sa-count"> "{tests.passed} / {tests.total}"
				track(tests.passed,tests.total,'owned')
				<p> 'GCC and Zig passed the same tests. The remaining tests need a dynamic loader.'
			<article className="test-pair">
				<h3> 'Public headers'
				<p className="sa-count"> "{common.headers} / {common.headers}"
				track(common.headers,common.headers,'owned')
				<p> 'Both compilers accepted each header on its own.'
			<article className="test-pair">
				<h3> 'API probes'
				for compiler in run.standalone
					<div className="test-count sa-probe">
						<span> compiler.label
						track(compiler.api.passed,compiler.api.total,'owned')
						<b> "{compiler.api.passed} / {compiler.api.total}"
				<p> 'Can a C program use the types, constants and declarations it expects?'
		<p className="chart-note">
			"On Fedora 44 both compilers passed {fedora.passed} of {fedora.total} runtime tests. The extra failure, "
			<code> 'regression/statvfs'
			', expects a nonzero file count. On this Btrfs root, glibc and Nelibc both reported zero. The API and header results matched bak.'
		<details>
			<summary> 'Which standalone tests still fail?'
			<p> "Of the {tests.issues.length} dynamic loading tests, {crashes} crashed and {tests.issues.length - crashes} returned a failure in each build."
			<ul className="test-changes">
				for item in tests.issues
					<li>
						<code> item.name
						" · {item.status}"
			<h3> 'API files that did not compile'
			for compiler in run.standalone
				<p>
					<b> compiler.label
					for item in compiler.api.issues
						<span>
							' · '
							<code> item.name.replace('api/','')
			<p>
				'The two compilers test the same interfaces. Zig also rejects a switch on a Boolean in the '
				<code> 'iso646'
				' test.'
			<p className="upstream-links">
				<a href=(run.base + 'standalone.json')> 'bak outcomes (JSON)'
				<a href=(run.base + 'fedora.json')> 'Fedora outcomes (JSON)'
				<a href="https://github.com/Spaceghost/nelibc/commit/{run.meta.standalone_commit}"> "Runtime {run.meta.standalone_commit.slice(0,7)}"

export def conformance
	<section className="chapter" id="conformance">
		<p className="chapter-label"> 'Correctness'
		<h2> 'Do the functions work?'
		<p className="lead">
			"Each pair ran the same {run.planned} libc-test cases with the runtime’s own headers. The first build used that runtime alone. The second linked in Nelibc. "
			<a href="#standalone-tests"> 'See the tests with standalone headers.'
		<p className="chart-label"> "Passing tests out of {run.planned} · {run.when}"
		<div className="test-rows panel">
			for pair in run.tests
				<article className="test-pair">
					<h3> pair.name
					for stats, i in [pair.before, pair.after]
						<div className="test-count">
							<span> (i ? '+ Nelibc' : 'Alone')
							track(stats.pass,run.planned,i ? 'owned' : 'baseline')
							<b> stats.pass
					<p> "{pair.improvements.length} newly passing · {pair.regressions.length} newly failing"
		for pair in run.tests
			for issue in pair.regressions
				<p className="note">
					<code> issue
					" passed on {pair.name} alone and failed with Nelibc. "
					<a href=(run.base + 'conformance.json')> 'Recorded outcome'
		<p className="chart-note">
			'Compare the '
			<a href="#ftlc"> 'FTLC tests'
			' separately. FTLC uses its own compiler builtins.'
		<details>
			<summary> 'Failures, timeouts and changes by build'
			<div className="table-wrap" html:role="region" html:tabindex="0" aria-label="Full libc-test outcomes">
				<table>
					<caption> 'Test outcomes for each pair'
					<thead>
						<tr>
							<th scope="col"> 'Build'
							for label in Object.values(run.statuses)
								<th scope="col"> label
					<tbody>
						for pair in run.tests
							for stats, i in [pair.before, pair.after]
								<tr>
									<th scope="row"> pair.name + (i ? ' + Nelibc' : ' alone')
									for key in Object.keys(run.statuses)
										<td> stats[key]
			<p> 'The supervisor used a 100 KiB stack and a five-second timeout. The Cosmopolitan programs ran through the APE loader.'
			for pair in run.tests
				<details>
					<summary> "{pair.name} · {pair.improvements.length + pair.regressions.length} changes in pass status"
					for key in ['improvements','regressions']
						if pair[key].length
							<h4> (key == 'improvements' ? 'New passes' : 'New failures')
							<ul className="test-changes">
								for name in pair[key]
									<li><code> name
			<p className="upstream-links">
				<a href=(run.base + 'conformance.json')> 'All outcomes'
				<a href=(run.base + 'deltas.json')> 'Changed outcomes'

export def timingBars entries, labels, perInput = false
	const max = Math.max(...entries.map(do(row) Math.max(row.baseline_ns, row.nelibc_ns)))
	<div>
		<div className="timing-key">
			<ul className="key">
				<li>
					<span className="swatch fill-baseline">
					labels[0]
				<li>
					<span className="swatch fill-owned">
					labels[1]
			<span> 'Change in time'
		for row in entries
			<div className="timing-group">
				<h3> (row.label or run.labels[row.profile])
				<div className="bar-pair">
					for value, index in [row.baseline_ns, row.nelibc_ns]
						<div className="bar">
							track(value, perInput ? Math.max(row.baseline_ns, row.nelibc_ns) : max, index ? 'owned' : 'baseline')
							<span>
								<span className="visually-hidden"> labels[index] + ' '
								fixed(value)
				<div className="ratio {row.direction or outcome(row)}">
					"{Math.abs(100 / row.speedup - 100).toFixed(1)}%"
					<small> (row.speedup == 1 ? 'unchanged' : (row.speedup > 1 ? 'less time' : 'more time'))

def glibcExample
	const profile = run.groups.find(do(group) group.id == 'glibc')
	const rows = profile.rows.filter(do(row) row.case == 'strstr-tail').sort(do(a,b) a.bytes - b.bytes)
	const last = rows[rows.length - 1]
	<div className="panel" id="glibc-search">
		<p className="chapter-label"> 'Nelibc vs glibc · Substring search'
		<h3> 'What happens when the match is at the end?'
		<p className="chart-description">
			'We searched for '
			<code> 'aaaaz'
			' in a string of repeated '
			<code> 'a'
			' characters ending in '
			<code> 'z'
			". At {last.bytes / 1024} KiB the median time went from {fixed(last.baseline_ns / 1000)} μs to {fixed(last.nelibc_ns / 1000)} μs. "
			<strong> "{last.speedup.toFixed(1)}× speedup on this input."
		timingBars(rows.map(do(row) { ...row, label: row.bytes >= 1024 ? "{row.bytes / 1024} KiB" : "{row.bytes} B" }), ['glibc alone', 'With Nelibc'], true)
		<p className="reading"> 'Times are nanoseconds per search. Each input has its own scale. Gray means the paired results include a tie or a change of winner.'
		<p className="chart-note">
			"Across all {profile.rows.length} glibc workloads, linking Nelibc was faster in all {run.pairs} rounds for {profile.faster}, slower for {profile.slower} and mixed or tied for {profile.overlap}. "
			<a href="#benchmark-results"> 'See all inputs and ranges ↓'

def timingPanel spec
	const entries = run.groups.map(do(group) run.timing(group.id, spec[1], spec[2]))
	<div>
		<p className="chart-description"> spec[3]
		timingBars(entries, ['Runtime alone', 'With Nelibc'])
		<p className="reading"> 'Shorter bars mean less time per call. All four pairs use the same scale.'
		<p className="chart-note"> 'Bars show median nanoseconds. Percentages use the median change across pairs. A gray percentage means the range includes 1×.'

def allTimings
	<section className="explorer" id="benchmark-results" aria-labelledby="all-results">
		<h3 id="all-results"> "All {run.results.length} benchmark results"
		<p>
			'Speedup divides the original time by the time with Nelibc. A value above 1× means the program took less time. The range shows the smallest and largest ratio observed. '
			<a href=(run.ftlcBase + 'other-summary.csv')> 'Summary CSV'
			' · '
			<a href=(run.ftlcBase + 'other-raw.csv')> 'Raw pairs'
			' · '
			<a href="#ftlc-data"> 'FTLC files'
		<div className="controls" id="benchmark-filters" html:hidden="">
			<label>
				'Case'
				<input type="search" id="benchmark-query" placeholder="e.g. memcpy">
			<label>
				'Profile'
				<select id="benchmark-profile">
					<option value=""> 'All profiles'
					for group in run.groups
						<option value=group.id> group.label
			<label>
				'Outcome'
				<select id="benchmark-outcome">
					<option value=""> 'All outcomes'
					<option value="faster"> 'Faster in every round'
					<option value="slower"> 'Slower in every round'
					<option value="overlap"> 'Range includes 1×'
			<button className="button button-ghost" type="button" id="benchmark-clear"> 'Clear'
		<p id="benchmark-count" html:role="status" html:hidden="">
		for group in run.groups
			<details data-benchmark-profile=group.id>
				<summary>
					"{group.label} · "
					<span data-count=""> group.rows.length
					' results'
				<div className="table-wrap" html:tabindex="0" html:role="region" aria-label="{group.label} timings">
					<table>
						<caption> "{group.label} with and without Nelibc"
						<thead>
							<tr>
								for label in ['Case', 'Input bytes', 'Alone ns/op', '+ Nelibc ns/op', 'Speedup', 'Observed range', 'Implementation']
									<th scope="col"> label
						<tbody>
							for row in group.rows
								<tr data-case=row.case data-outcome=outcome(row)>
									<th scope="row"> row.case
									<td> (row.bytes ? count(row.bytes) : '—')
									<td> fixed(row.baseline_ns)
									<td> fixed(row.nelibc_ns)
									<td> "{row.speedup.toPrecision(3)}×"
									<td> "{row.ratio_min.toPrecision(3)}–{row.ratio_max.toPrecision(3)}×"
									<td> row.ownership

def outcomes
	<div className="outcomes">
		<h3> 'How often did the program get faster?'
		<p> "Each bar covers {run.groups[0].rows.length} inputs. A result counts as faster or slower only when all {run.pairs} rounds agree. Each case has the same weight."
		<div className="test-rows outcome-profiles">
			for item in run.groups
				<div className="test-pair">
					<h4> item.label
					<svg html:class="meter" viewBox="0 0 {item.rows.length} 10" preserveAspectRatio="none" aria-hidden="true">
						<rect html:class="fill-faster" width=item.faster height="10">
						<rect html:class="fill-overlap" x=item.faster width=item.overlap height="10">
						<rect html:class="fill-slower" x=(item.faster + item.overlap) width=item.slower height="10">
					<ul className="key">
						for key in ['faster','overlap','slower']
							<li>
								<span className="swatch fill-{key}">
								<b> item[key]
								key
		<p className="chart-note"> 'These results describe complete programs. Cases marked “delegated” still call the underlying runtime.'

export def performance
	<section className="chapter" id="performance">
		<p className="chapter-label"> 'Benchmarks'
		<h2> 'Where does Nelibc save time?'
		<p className="lead">
			'These pairs compare the same C program with and without Nelibc on one x86-64 machine. For memory tests by CPU, buffer size and alignment, open the '
			<a href="/nelua/nelibc/performance/"> 'libcBench dashboard'
			'.'
		<p className="chart-label"> "{run.machine} · {run.timingWhen} · Nelibc {run.paired.source_base.slice(0,7)} · FTLC {run.ftlcVersion} · {run.pairs} paired rounds"
		glibcExample()
		<h3> 'Compare the same task across four runtimes'
		<div className="panel">
			<fieldset className="switcher timing-mode">
				<legend className="visually-hidden"> 'Choose a workload'
				for spec, i in formats
					<input type="radio" name="timing-mode" className="switch-input" html:id="timing-mode-{i}" aria-controls="timing-mode-{i}-view" html:checked=(i == 0 ? '' : null)>
					<label html:for="timing-mode-{i}"> spec[0]
				for spec, i in formats
					<div className="switch-view" html:id="timing-mode-{i}-view">
						timingPanel(spec)
		outcomes()
		allTimings()
		<details>
			<summary> 'How the timings were collected'
			<p> "Each program passed {count(run.checks)} checks before timing. The driver alternated which executable started first and rotated the three reference profiles. FTLC ran separately with the same inputs. A calibration loop targeted 5 ms per case on a shared machine."
			<p>
				'The reference profiles used '
				<code> '-O2 -fno-builtin'
				'. FTLC used '
				<code> '-O3'
				' with builtins enabled. Wrappers and checksum costs are included. Buffers are hot and aligned. Sorting includes setup, and the allocation case writes the first and last byte.'
			<a href=(run.ftlcBase + 'reproduce.md')> 'Repeat these measurements'
		<details id="priorities">
			<summary> 'Which cases were slower every time?'
			<p> 'For each runtime, this list shows the largest consistent slowdown among calls Nelibc implements. The table above includes the other inputs.'
			<ul>
				for group in run.groups
					const row = group.rows.filter(do(entry) outcome(entry) == 'slower' and entry.ownership == 'Nelibc export').sort(do(a,b) a.speedup - b.speedup)[0]
					if row
						<li>
							<strong> group.label
							' · '
							<code> row.case
							if row.bytes
								" at {count(row.bytes)} bytes"
							" took {fixed(row.nelibc_ns)} ns with Nelibc and {fixed(row.baseline_ns)} ns alone."

const files = [
	['other-summary.csv', 'Benchmark medians', run.ftlcBase]
	['other-raw.csv', 'Raw paired runs', run.ftlcBase]
	['other-checks.json', 'Program checks', run.ftlcBase]
	['conformance.json', 'Hybrid libc-test cases']
	['standalone.json', 'Standalone · bak']
	['fedora.json', 'Standalone · Fedora']
	['deltas.json', 'Changes in pass status']
	['coverage.json', 'Export census']
	['manifest.json', 'Timing manifest', run.ftlcBase]
	['reproduce.md', 'Reproduce timings', run.ftlcBase]
	['manifest.json', 'Coverage manifest']
	['reproduce.md', 'Reproduce coverage tests']
	['manifest.json', 'Earlier message timings', run.formatBase]
]

export def evidence
	<div>
		<p className="chapter-label"> 'Evidence'
		<h2> 'Download the data'
		<p className="lead"> "Runtime pairs, compiler builds and FTLC use Nelibc {run.paired.source_base.slice(0,7)} from {run.timingWhen}. The {run.when} coverage scan and paired tests use {run.commit.slice(0,7)}. Standalone tests and price timings use {run.meta.standalone_commit.slice(0,7)} on Fedora and bak."
		<p className="upstream-links">
			<a href="https://github.com/Spaceghost/nelibc/tree/{run.commit}/benchmarks/comparison"> "Coverage {run.commit.slice(0,8)}"
			<a href="https://github.com/Spaceghost/nelibc/tree/{run.paired.source_base}/benchmarks/comparison"> "Timings {run.paired.source_base.slice(0,8)}"
			<a href="https://github.com/Spaceghost/nelua/commit/{run.meta.nelua_commit}"> "Nelua {run.meta.nelua_commit.slice(0,8)}"
			<a href="https://repo.or.cz/libc-test.git/tree/{run.corpus.libc_test_commit}"> 'libc-test source'
			<a href="#ftlc-data"> 'FTLC measurements'
		<div className="actions">
			for item in files
				<a className="button button-ghost" href=((item[2] || run.base) + item[0])> item[1]
		<details>
			<summary> 'Compiler versions and executable sizes'
			<div className="table-wrap" html:tabindex="0" html:role="region" aria-label="Compiler and file sizes">
				<table>
					<caption> 'Executable size in bytes, as built'
					<thead>
						<tr>
							for key in ['Profile','Compiler','Alone','With Nelibc','Link mode']
								<th scope="col"> key
					<tbody>
						for group in run.groups
							const info = group.id == 'ftlc' ? run.ftlc : run.paired
							const sizes = info.binary_bytes[group.id]
							<tr>
								<th scope="row"> group.label
								<td> info.compiler_versions[group.id]
								<td> count(sizes.baseline)
								<td> count(sizes.nelibc)
								<td> (group.id == 'glibc' ? 'Dynamic' : 'Static')
			<p> 'The dynamic glibc program loads its shared libraries separately. Debug information, archive layout and runtime code also affect these sizes.'

export def overview
	<div>
		<h2 className="section" id="libc-comparison"> 'Nelibc benchmarks'
		<p className="lead"> 'Each pair runs the same program with and without the Nelibc archive. Standalone builds have their own runtime and separate measurements.'
		<div className="grid grid-3">
			<article className="card card-core">
				<h3> 'API coverage'
				<p> "Names supplied by Nelibc out of {count(total)} in the musl 1.2.5 headers."
				<ul>
					for item in coverageModes
						<li>
							"{item.label} · "
							<strong> count(item.owned)
				<a href="/nelua/nelibc/#completion"> 'Compare the archives'
			<article className="card card-core">
				<h3> 'Passing tests'
				<p> "Alone → with Nelibc, out of {run.planned} per build."
				<ul>
					for pair in run.tests
						<li>
							"{pair.name} · "
							<strong> "{pair.before.pass} → {pair.after.pass}"
					<li>
						'FTLC · '
						<strong> "{compiler.tests.alone} → {compiler.tests.passed}"
				<a href="/nelua/nelibc/#conformance"> 'Failures and timeouts'
			<article className="card card-core">
				<h3> 'Record parser'
				<p> 'Median paired speedup. Above 1× is faster.'
				<ul>
					for group in run.groups
						<li>
							"{group.label} · "
							<strong> "{run.timing(group.id, 'parse-record', 0).speedup.toFixed(2)}×"
				<a href="/nelua/nelibc/#performance"> 'Timings and ranges'
		<p className="small muted"> "{run.timingWhen} · {run.machine} · {run.pairs} paired rounds per case"
		<div className="actions">
			<a className="button" href="/nelua/nelibc/#all-results"> "Browse {run.results.length} results"
			<a className="button button-ghost" href="/nelua/nelibc/#formatting"> 'Standalone timings'
			<a className="button button-ghost" href="/nelua/nelibc/performance/"> 'libcBench by CPU and release'
