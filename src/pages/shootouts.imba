import { when as libcDate } from '../nelibc-data.imba'
import { readFileSync } from 'node:fs'

export const title = 'Nelua performance map · Shootouts'
export const description = 'See every Nelua project ranked by slowdown, near parity or lead against outside tools, then inspect the full run.'

const cases = JSON.parse(readFileSync('shootouts/catalog.json', 'utf8')).cases
const results = JSON.parse(readFileSync('src/content/shootout-results.json', 'utf8'))
const nelibcBaseline = JSON.parse(readFileSync('public/nelua/assets/shootouts/20261211/baseline/nelibc-memmem/summary.json', 'utf8'))
const ptySamples = readFileSync('public/nelua/assets/nelibc-pty-helper-20261211.csv', 'utf8').trim().split(/\r?\n/).slice(1).map(do(line)
	const [profile, name, sample, ns] = line.split(',')
	{ profile, name, ns: Number(ns) })
const ptyFunctions = ['posix_openpt', 'grantpt', 'unlockpt', 'ptsname_r', 'ptsname']
const ptyBridgeSamples = readFileSync('public/nelua/assets/nelibc-pty-bridge-20261211.csv', 'utf8').trim().split(/\r?\n/).slice(1).map(do(line)
	const [profile, name, sample, ns] = line.split(',')
	{ profile, name, ns: Number(ns) })
def ptyMedian profile, name
	const values = ptySamples.filter(do(row) row.profile == profile && row.name == name).map(do(row) row.ns).sort(do(a,b) a - b)
	if values.length != 5 || values.some(do(value) !Number.isFinite(value))
		throw new Error("Incomplete pseudo-terminal shootout: {profile}/{name}")
	values[2]
def ptyBridgeMedian profile, name
	const values = ptyBridgeSamples.filter(do(row) row.profile == profile && row.name == name).map(do(row) row.ns).sort(do(a,b) a - b)
	if values.length != 5 || values.some(do(value) !Number.isFinite(value))
		throw new Error("Incomplete pseudo-terminal bridge shootout: {profile}/{name}")
	values[2]
let observationCount = 0
for run in results
	const item = cases.find(do(candidate) candidate.id == run.id)
	observationCount += run.summary.rounds * item.participants.length
const groups = [
	{ id: 'core', title: 'Core', note: 'Compiler, runtime and command-line tools', items: cases.filter(do(item) !item.scope) }
	{ id: 'workshop', title: 'Workshop', note: 'Complete guest workflows built on Core', items: cases.filter(do(item) item.scope == 'workshop') }
	{ id: 'browser', title: 'Browser', note: 'The compiler as an interactive web tool', items: cases.filter(do(item) item.scope == 'browser') }
]

const projects = cases.map(do(item)
	const run = results.find(do(result) result.id == item.id)
	const manifest = run ? JSON.parse(readFileSync('public' + run.asset + 'manifest.json', 'utf8')) : null
	const csv = run ? readFileSync('public' + run.asset + 'samples.csv', 'utf8').trim().split(/\r?\n/).slice(1) : []
	const samples = csv.map(do(line)
		const row = line.split(',')
		{ round: Number(row[0]) + 1, order: Number(row[1]) + 1, id: row[2], ms: Number(row[4]) })
	{ item, run, manifest, samples })

def name item, id
	item.participants.find(do(participant) participant.id == id).label

def inputLabel item
	if item.fixture == '{BOOT_FIXTURE}'
		return 'Shared boot fixture (see run manifest)'
	if item.fixture == '{GUEST_FIXTURE}'
		return 'Shared developer image (see run manifest)'
	item.fixture.replace('{CASE_DIR}/', 'shootouts/').replace('{WORK}/', 'generated/')

def project item
	projects.find(do(entry) entry.item.id == item.id)

def outcome entry
	const own = entry.run.summary.medians_ms[entry.run.nelua_id]
	const other = entry.run.summary.medians_ms[entry.run.outside_id]
	const gap = Math.abs(own - other) / Math.min(own, other)
	if gap < .05
		return "Near parity · {(gap * 100).toFixed(1)}% median gap"
	const winner = own < other ? name(entry.item, entry.run.nelua_id) : name(entry.item, entry.run.outside_id)
	"{winner} · {(Math.max(own, other) / Math.min(own, other)).toFixed(2)}× faster"

def overview entry
	if !entry.run
		return 'Awaiting run'
	const own = entry.run.summary.medians_ms[entry.run.nelua_id]
	const other = entry.run.summary.medians_ms[entry.run.outside_id]
	const ratio = Math.max(own, other) / Math.min(own, other)
	if ratio < 1.05
		return 'Near parity'
	const side = own < other ? 'Nelua' : 'Outside'
	"{side} {ratio.toFixed(2)}× faster"

def overviewClass entry
	if !entry.run
		return 'atlas-state'
	const own = entry.run.summary.medians_ms[entry.run.nelua_id]
	const other = entry.run.summary.medians_ms[entry.run.outside_id]
	if Math.max(own, other) / Math.min(own, other) < 1.05
		return 'atlas-state parity'
	own < other ? 'atlas-state nelua-win' : 'atlas-state outside-win'

def relative entry
	entry.run.summary.medians_ms[entry.run.nelua_id] / entry.run.summary.medians_ms[entry.run.outside_id]

def category entry
	const factor = relative(entry)
	if factor > 1.05
		return 'slow'
	if factor < 1 / 1.05
		return 'fast'
	'equal'

def mapOutcome entry
	const factor = relative(entry)
	if category(entry) == 'equal'
		return 'Within 5%'
	if factor > 1
		return "{factor.toFixed(2)}× slower"
	"{(1 / factor).toFixed(2)}× faster"

def formattedMs value
	value.toLocaleString('en-US', { maximumFractionDigits: value >= 100 ? 1 : 3 })

def versusOwn entry, participant
	if participant.kind == 'nelua'
		return 'Baseline'
	const own = entry.run.summary.medians_ms[entry.run.nelua_id]
	const other = entry.run.summary.medians_ms[participant.id]
	const factor = Math.max(own, other) / Math.min(own, other)
	if factor < 1.05
		return 'Near parity'
	"{factor.toFixed(2)}× {own < other ? 'faster' : 'slower'}"

def versusClass entry, participant
	if participant.kind == 'nelua'
		return 'atlas-state parity'
	const own = entry.run.summary.medians_ms[entry.run.nelua_id]
	const other = entry.run.summary.medians_ms[participant.id]
	if Math.max(own, other) / Math.min(own, other) < 1.05
		return 'atlas-state parity'
	own < other ? 'atlas-state nelua-win' : 'atlas-state outside-win'

const ranked = projects.filter(do(entry) entry.run).sort(do(a,b) relative(b) - relative(a))
const slowerCount = ranked.filter(do(entry) category(entry) == 'slow').length
const equalCount = ranked.filter(do(entry) category(entry) == 'equal').length
const fasterCount = ranked.filter(do(entry) category(entry) == 'fast').length

export def body
	<div className="shootout-atlas">
		<header className="atlas-hero">
			<p className="eyebrow"> 'Nelua · measured against the outside world'
			<h1> 'Nelua vs the outside world'
			<p className="atlas-lead"> 'Slow spots, near ties and wins across every measured project. Select a workload to see every contender, timing and run record.'
			<p><a href="/nelua/performance/#historical-performance"> 'See earlier performance runs ↓'
			<div className="atlas-hero-meta">
				<span>
					<strong> results.length
					<small> 'verified comparisons'
				<span>
					<strong> observationCount
					<small> 'timed observations'
				if cases.length > results.length
					<span>
						<strong> (cases.length - results.length)
						<small> 'awaiting matched runs'
		<section className="atlas-map" aria-labelledby="map-title">
			<div className="atlas-map-head">
				<div>
					<p className="eyebrow"> 'Performance map'
					<h2 id="map-title"> 'Slow spots → near ties → wins'
					<p> 'Each bar compares Nelua’s median with the fastest outside contender on the same workload. Bar length shows the factor on a log scale. The center marks parity; within 5% is treated as near parity.'
				<div className="atlas-map-tally" aria-label="Comparison counts">
					<span className="slow"> "{slowerCount} slower"
					<span className="equal"> "{equalCount} near parity"
					<span className="fast"> "{fasterCount} faster"
			<div className="atlas-map-controls" role="group" aria-label="Filter performance map">
				<button type="button" data-map-filter="all" aria-pressed="true"> 'All'
				<button type="button" data-map-filter="slow" aria-pressed="false"> 'Slower'
				<button type="button" data-map-filter="equal" aria-pressed="false"> 'Near parity'
				<button type="button" data-map-filter="fast" aria-pressed="false"> 'Faster'
			<div className="atlas-map-axis" aria-hidden="true">
				<span> '← Nelua slower'
				<span> 'Same speed'
				<span> 'Nelua faster →'
			<div className="atlas-map-rows">
				for entry in ranked
					const factor = relative(entry)
					const own = entry.run.summary.medians_ms[entry.run.nelua_id]
					const other = entry.run.summary.medians_ms[entry.run.outside_id]
					const state = category(entry)
					<a className=("atlas-map-row " + state) data-map-category=state href=('#' + entry.item.id) aria-label=(entry.item.project + ': ' + mapOutcome(entry) + '. Open full comparison.')>
						<span className="atlas-map-project"> entry.item.project
						<span className="atlas-map-task"> "{entry.item.title} · vs {name(entry.item, entry.run.outside_id)}"
						<span className="atlas-map-plot" aria-hidden="true">
							<progress className="slow" min=0 max=3.585 value=(state == 'slow' ? Math.log2(factor) : 0)>
							<span className="atlas-map-zero">
							<progress className="fast" min=0 max=3.585 value=(state == 'fast' ? Math.log2(1 / factor) : 0)>
						<span className="atlas-map-factor"> mapOutcome(entry)
						<span className="atlas-map-times"> "{formattedMs(own)} / {formattedMs(other)} ms"
			<p className="atlas-map-key"> 'Times at right are Nelua / outside medians in milliseconds. A ratio ranks a specific workload; absolute times across different workloads are not interchangeable. Select a row to inspect its contract, contenders and samples.'
		<div className="atlas-layout">
			<nav className="atlas-index" aria-label="Shootout projects">
				<p className="atlas-index-title"> 'Explore by project'
				for group in groups
					<div className="atlas-index-group">
						<a className="atlas-index-group-link" href=('#' + group.id)> group.title
						for item in group.items
							const entry = project(item)
							<a href=('#' + item.id)>
								<span> item.project
								<span className=(entry.run ? 'atlas-dot measured' : 'atlas-dot') aria-label=(entry.run ? 'measured' : 'awaiting run')>
				<p className="atlas-index-note"> 'The dots mark verified measurements. Open the project for its full record.'
			<div className="atlas-content">
				<section className="atlas-reading" aria-labelledby="read-heading">
					<p className="eyebrow"> 'Start here'
					<h2 id="read-heading"> 'A result in context'
					<p> 'Each contender runs the same task and input. Times are median process wall times. Lower is faster. The round count, individual timings and run manifest are available with each result.'
					<p> 'Earlier November measurements appear below the current shootouts on the combined performance page. Their dates, hosts and workloads remain attached to each result.'
				for group in groups
					<section className="atlas-group" id=group.id aria-label=group.title>
						<header className="atlas-group-head">
							<div>
								<p className="eyebrow"> 'Ecosystem area'
								<h2> group.title
							<p> group.note
							<span> "{group.items.filter(do(item) project(item).run).length} / {group.items.length} measured"
						<div className="atlas-projects">
							for item in group.items
								const entry = project(item)
								const outside = item.participants.filter(do(p) p.kind == 'outside').map(do(p) p.label).join(', ')
								<details className=(entry.run ? 'atlas-project measured' : 'atlas-project') id=item.id>
									<summary>
										<span className="atlas-project-name"> item.project
										<span className="atlas-project-task"> item.title
										<span className=(overviewClass(entry))> overview(entry)
									<div className="atlas-project-body">
										<div className="atlas-level">
											<p className="eyebrow"> '01 / Workload'
											<h3> item.title
											<p> "Matched against {outside}. Both sides must produce the expected output and exit with the verified status."
											<dl className="atlas-contract">
												<div>
													<dt> 'Input'
													<dd><code> inputLabel(item)
												<div>
													<dt> 'Expected output'
													<dd><code> (item.expected_stdout || '(empty output)')
												<div>
													<dt> 'Time limit'
													<dd> "{item.timeout_s} seconds"
											if entry.run
												<div className="atlas-level">
													<p className="eyebrow"> '02 / Comparison'
													<h3> outcome(entry)
													<p className="atlas-subnote"> "Run {entry.run.date} · {entry.run.summary.rounds} measured rounds · milliseconds per process · shorter is faster"
													<div className="atlas-table-wrap" html:role="region" aria-label=(item.project + ' comparison') html:tabindex="0">
														<table className="atlas-comparison">
															<thead>
																<tr>
																	<th scope="col"> 'Contender'
																	<th scope="col"> 'Role'
																	<th scope="col"> 'Median'
																	<th scope="col"> 'Range'
																	<th scope="col"> 'Nelua vs contender'
																	<th scope="col"> 'Relative time'
															<tbody>
																for participant in item.participants
																	const value = entry.run.summary.medians_ms[participant.id]
																	<tr>
																		<th scope="row"> participant.label
																		<td> (participant.kind == 'nelua' ? 'Nelua' : 'Outside')
																		<td className="atlas-number"> "{value.toFixed(3)} ms"
																		<td className="atlas-number"> "{entry.run.min_ms[participant.id].toFixed(3)}–{entry.run.max_ms[participant.id].toFixed(3)}"
																		<td className=(versusClass(entry, participant))> versusOwn(entry, participant)
																		<td>
																			<meter className=(participant.kind == 'nelua' ? 'nelua' : 'outside') min=0 max=(Math.max(...Object.values(entry.run.summary.medians_ms)) * 1.08) value=value aria-label=(participant.label + ' median milliseconds')>
												<div className="atlas-level">
													<p className="eyebrow"> '03 / Evidence'
													<h3> 'Inspect the run'
													<p> "The {entry.manifest.host.cpu} host used {entry.manifest.warmups} warmup {entry.manifest.warmups == 1 ? 'round' : 'rounds'} and {entry.run.summary.rounds} alternating-order rounds with LC_ALL=C, TZ=UTC and ccache disabled. The public manifest contains tool and fixture SHA-256 hashes, with local paths removed."
													<div className="atlas-downloads">
														<a href=(entry.run.asset + 'samples.csv') download> 'Download all samples ↓'
														<a href=(entry.run.asset + 'summary.json') download> 'Summary JSON ↓'
														<a href=(entry.run.asset + 'manifest.json') download> 'Run manifest ↓'
														<a href="https://github.com/Spaceghost/nelua-site/blob/main/shootouts/README.md"> 'Methods & tool versions ↗'
														if item.id == 'nelibc-memmem'
															<a href="/nelua/assets/shootouts/20261211/baseline/nelibc-memmem/samples.csv" download> 'Before AVX2 samples ↓'
												if item.id == 'nelibc-memmem'
													<p className="atlas-subnote"> "Before AVX2, the same Nelibc workload took {nelibcBaseline.medians_ms.nelibc.toFixed(3)} ms. This run took {entry.run.summary.medians_ms.nelibc.toFixed(3)} ms, a {(nelibcBaseline.medians_ms.nelibc / entry.run.summary.medians_ms.nelibc).toFixed(2)}× speedup."
													<p className="atlas-subnote">
														"{libcDate} · "
														<a href="/nelua/performance/#libc-comparison"> 'Hybrid libc comparisons'
														' · '
														<a href="/nelua/nelibc/#formatting"> 'Standalone timings'
													<details className="atlas-samples" id="nelibc-pty-helpers">
														<summary> 'Pseudo-terminal helpers · five functions vs glibc and musl'
														<p> 'Separate 11 December 2026 function timings on Bak, pinned to CPU 0. Each of five samples makes 50,000 calls per function. These nanoseconds per call use a different method from the process wall times above; posix_openpt also includes closing each descriptor. Relative time is Nelibc ÷ host libc, so below 1× is faster.'
														<div className="atlas-table-wrap" html:role="region" aria-label="Nelibc pseudo-terminal function timings" html:tabindex="0">
															<table className="atlas-comparison">
																<thead>
																	<tr>
																			<th scope="col"> 'Function'
																			<th scope="col"> 'Libc'
																			<th scope="col"> 'Host ns'
																			<th scope="col"> 'Nelibc ns'
																			<th scope="col"> 'Relative time'
																<tbody>
																	for fn in ptyFunctions
																		for pair in [['glibc', 'host-gcc', 'nelibc-gcc'], ['musl', 'host-musl', 'nelibc-musl']]
																			const host = ptyMedian(pair[1], fn)
																			const own = ptyMedian(pair[2], fn)
																			<tr>
																				<th scope="row"><code> fn
																				<td> pair[0]
																				<td className="atlas-number"> host.toFixed(2)
																				<td className="atlas-number"> own.toFixed(2)
																				<td className="atlas-number"> "{(own / host).toFixed(2)}×"
														<div className="atlas-downloads">
															<a href="/nelua/assets/nelibc-pty-helper-20261211.csv" download> 'All six profiles and raw samples ↓'
															<a href="/nelua/assets/nelibc-pty-helper-20261211.md" download> 'Method and summary ↓'
															<a href="https://github.com/Spaceghost/nelibc/commit/8752e751828e5d05263a28191626fc5a3bd8502b"> 'Source and probe ↗'
													<details className="atlas-samples" id="nelibc-pty-bridge">
														<summary> 'Pseudo-terminal bridge · openpty and ttyname_r'
														<p> 'Separate 11 December 2026 timings on Bak, pinned to CPU 0. Each of five samples calls ttyname_r 20,000 times on a live slave, or calls openpty and closes both returned descriptors 3,000 times. Relative time is Nelibc ÷ host libc; below 1× is faster. These timings cannot be compared with the process wall times above or with the helper table because the workloads differ.'
														<div className="atlas-table-wrap" html:role="region" aria-label="Nelibc pseudo-terminal bridge timings" html:tabindex="0">
															<table className="atlas-comparison">
																<thead>
																	<tr>
																			<th scope="col"> 'Function'
																			<th scope="col"> 'Libc'
																			<th scope="col"> 'Host ns'
																			<th scope="col"> 'Nelibc ns'
																			<th scope="col"> 'Relative time'
																<tbody>
																	for fn in ['ttyname_r', 'openpty']
																		for pair in [['glibc', 'host-gcc', 'nelibc-gcc'], ['musl', 'host-musl', 'nelibc-musl']]
																			const host = ptyBridgeMedian(pair[1], fn)
																			const own = ptyBridgeMedian(pair[2], fn)
																			<tr>
																				<th scope="row"><code> fn
																				<td> pair[0]
																				<td className="atlas-number"> host.toFixed(2)
																				<td className="atlas-number"> own.toFixed(2)
																				<td className="atlas-number"> "{(own / host).toFixed(2)}×"
														<div className="atlas-downloads">
															<a href="/nelua/assets/nelibc-pty-bridge-20261211.csv" download> 'All six profiles and raw samples ↓'
															<a href="/nelua/assets/nelibc-pty-bridge-20261211.md" download> 'Method and summary ↓'
															<a href="https://github.com/Spaceghost/nelibc/commit/5acca781fd922c831c82d1d3e66fca882a0ad912"> 'Source and probe ↗'
													<details className="atlas-samples">
														<summary> "See all {entry.samples.length} observations"
														<div className="atlas-table-wrap" html:role="region" aria-label=(item.project + ' individual timings') html:tabindex="0">
															<table>
																<thead>
																	<tr>
																		<th scope="col"> 'Round'
																		<th scope="col"> 'Order'
																		<th scope="col"> 'Contender'
																		<th scope="col"> 'Wall time'
																<tbody>
																	for sample in entry.samples
																		<tr>
																			<td> sample.round
																			<td> sample.order
																			<td> name(item, sample.id)
																			<td className="atlas-number"> "{sample.ms.toFixed(6)} ms"
											else
												<div className="atlas-level atlas-pending">
													<p className="eyebrow"> '02 / Run readiness'
													<h3> 'Measurement pending'
													<p> 'This case will appear here after its binaries or launchers, matched input, output checks and individual rounds are verified.'
													<p>
														<strong> 'Required executable bindings: '
														<code> item.bindings.join(', ')
				<section className="atlas-method" aria-labelledby="method-heading">
					<p className="eyebrow"> 'Protocol'
					<h2 id="method-heading"> 'How the atlas stays honest'
					<ol>
						<li> 'Pin the same fixture and host for both contenders, and record executable hashes.'
						<li> 'Warm up each contender, then rotate execution order across the measured rounds.'
						<li> 'Require matching output and expected exit status before calculating medians.'
						<li> 'Publish the samples, summary and path-free manifest alongside the visual result.'
					<p>
						<a href="https://github.com/Spaceghost/nelua-site/tree/main/shootouts"> 'Browse the case definitions, fixtures and runner ↗'
