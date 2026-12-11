import { readFileSync } from 'node:fs'

export const title = 'Nelua shootouts · Project comparisons'
export const description = 'Explore verified head-to-head performance by Nelua project, workload, run and individual timing sample.'

const cases = JSON.parse(readFileSync('shootouts/catalog.json', 'utf8')).cases
const results = JSON.parse(readFileSync('src/content/shootout-results.json', 'utf8'))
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

export def body
	<div className="shootout-atlas">
		<header className="atlas-hero">
			<p className="eyebrow"> 'Nelua · measured against the outside world'
			<h1> 'The performance atlas'
			<p className="atlas-lead"> 'Explore the ecosystem one project at a time. Open a workload to see its contenders, measured rounds, conditions and evidence.'
			<div className="atlas-hero-meta">
				<span>
					<strong> results.length
					<small> " / {cases.length} verified"
				<span>
					<strong> groups.length
					<small> 'areas'
				<span>
					<strong> observationCount
					<small> 'timed observations'
				if cases.length > results.length
					<span>
						<strong> (cases.length - results.length)
						<small> 'awaiting matched runs'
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
					<p> 'Every comparison uses the same task and input for its contenders. The reported time is the median process wall time from 11 rounds after one warmup. Lower is faster. Small gaps are shown as near parity. Each result links to every timed observation and a manifest of the host, environment, input and tool hashes.'
					<p>
						'The earlier November results on the '
						<a href="/nelua/performance/"> 'Performance overview'
						' remain separate historical snapshots.'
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
								<details className=(entry.run ? 'atlas-project measured' : 'atlas-project') id=item.id open=(!!entry.run)>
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
																	<th scope="col"> 'Relative time'
															<tbody>
																for participant in item.participants
																	const value = entry.run.summary.medians_ms[participant.id]
																	<tr>
																		<th scope="row"> participant.label
																		<td> (participant.kind == 'nelua' ? 'Nelua' : 'Outside')
																		<td className="atlas-number"> "{value.toFixed(3)} ms"
																		<td className="atlas-number"> "{entry.run.min_ms[participant.id].toFixed(3)}–{entry.run.max_ms[participant.id].toFixed(3)}"
																		<td>
																			<meter className=(participant.kind == 'nelua' ? 'nelua' : 'outside') min=0 max=(Math.max(...Object.values(entry.run.summary.medians_ms)) * 1.08) value=value aria-label=(participant.label + ' median milliseconds')>
												<div className="atlas-level">
													<p className="eyebrow"> '03 / Evidence'
													<h3> 'Inspect the run'
													<p> "The {entry.manifest.host.cpu} host used one warmup and {entry.run.summary.rounds} alternating-order rounds with LC_ALL=C, TZ=UTC and ccache disabled. The public manifest contains tool and fixture SHA-256 hashes, with local paths removed."
													<div className="atlas-downloads">
														<a href=(entry.run.asset + 'samples.csv') download> 'Download all samples ↓'
														<a href=(entry.run.asset + 'summary.json') download> 'Summary JSON ↓'
														<a href=(entry.run.asset + 'manifest.json') download> 'Run manifest ↓'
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
						<li> 'Warm up once, rotate execution order, and measure each process in 11 rounds.'
						<li> 'Require matching output and expected exit status before calculating medians.'
						<li> 'Publish the samples, summary and path-free manifest alongside the visual result.'
					<p>
						<a href="https://github.com/Spaceghost/nelua-site/tree/main/shootouts"> 'Browse the case definitions, fixtures and runner ↗'
